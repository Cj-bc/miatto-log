// miatto-timeline: イベントのタイムライン
//
//   #import "packages/timeline/lib.typ": event, timeline
//   #timeline((
//     event(datetime(year: 2019, month: 6, day: 1), "はじめての配信", desc: [...]),
//     event(datetime(year: 2019, month: 9, day: 23), "VTuberLand 2019",
//       end: datetime(year: 2019, month: 10, day: 3), kind: "real", ref: <event-vtuberland2019>),
//   ))

#import "src/palette.typ": default-palette, default-kinds, mono-palette, mia-palette, mia-colors
#import "src/theme.typ" as theme

#let _truncate(d) = datetime(year: d.year(), month: d.month(), day: d.day())

/// イベントを1件つくる。
/// - date: 開始日（datetime。時刻は無視される）
/// - title: タイトル
/// - desc: 簡単な説明（content）
/// - end: 終了日。あれば期間イベントとして扱う。開始日と同じ日なら単発扱い
/// - kind: 種類（kinds のキー）
/// - ref: 参照先。ラベルならページ番号を自動表示、それ以外はそのまま表示
/// - major: false なら枠なしの短い行にする（期間イベントは常にチケット）
/// - marks: タイトルの後ろに添えるもの（出典の番号など）
#let event(date, title, desc: none, end: none, kind: "milestone", ref: none, major: true, marks: none) = {
  let d = _truncate(date)
  let e = (date: d, title: title, desc: desc, kind: kind, ref: ref, major: major, marks: marks)
  if end != none {
    let t = _truncate(end)
    assert(t >= d, message: "timeline: 終了日が開始日より前です: " + repr(title))
    if t != d { e.insert("end", t) }
  }
  e
}

/// タイムラインを描く。
/// - events: event() の配列（順不同）
/// - palette: 色の上書き（default-palette の一部キーだけでよい）
/// - kinds: 種類の定義の上書き・追加（default-kinds とマージ）
/// - pass-label: 期間チケットに添える文字（none で非表示）
/// - legend: 最初に種類（アイコン）の凡例を出すか
#let timeline(events, palette: (:), kinds: (:), pass-label: "MAGIC PASS", legend: false) = {
  let p = default-palette + palette
  let ks = default-kinds + kinds

  // 行の組み立て：開始日順に並べ、年が変わったところだけ年見出しを挟む
  let starts = events.enumerate().map(((i, e)) => (date: e.date, kind: "start", e: e, id: i)).sorted(key: r => r.date)
  let rows = ()
  let prev = none
  for r in starts {
    if r.date.year() != prev { rows.push((kind: "year", year: r.date.year())); prev = r.date.year() }
    rows.push(r)
  }
  let start-row(id) = rows.position(r => r.kind == "start" and r.id == id)
  // 期間の帯は「終了日までに始まった最後のイベント」の行まで伸ばす
  let end-row(id, e) = {
    let last = start-row(id)
    for (j, r) in rows.enumerate() { if r.kind == "start" and r.date <= e.end and j > last { last = j } }
    last
  }

  // 期間の帯をレーンに割り当てる（重なったら隣のレーンへ）
  let lanes = ()
  let bars = ()
  for (i, e) in events.enumerate() {
    if "end" not in e { continue }
    let (s, t) = (start-row(i), end-row(i, e))
    let l = lanes.position(x => x < s)
    if l == none { lanes.push(t); l = lanes.len() - 1 } else { lanes.at(l) = t }
    bars.push((lane: l, s: s, t: t, e: e))
  }
  let row-gap = 5pt // 行と行（年見出しとグリッド）の間隔
  let nl = calc.max(lanes.len(), 1)
  let rail = 1 + nl

  // 列: 日付 | 帯レーン… | レール | カード
  let (date-w, date-gap, lane-w, lane-gap, rail-w, rail-gap) = (36pt, 9pt, 7pt, 2pt, 16pt, 8pt)
  let lane-x(l) = date-w + date-gap + l * (lane-w + lane-gap)
  let rail-x = lane-x(nl) + rail-w  // vline は列の境界線上（線の中心）に引かれる
  let rail-stroke = (paint: p.ink, thickness: 1.5pt, dash: (2pt, 3pt))

  // 行の上端から文字の1行目までの距離（日付とアイコンをそろえる）
  let first-line(e) = if e.major or "end" in e { 8pt } else { 3pt }
  let event-cells(e) = (
    pad(top: first-line(e), align(right, text(size: 12pt, weight: "bold", theme.date-label(e.date)))),
    ..range(nl).map(_ => []),
    place(center + top, dx: rail-w / 2, dy: first-line(e) - 2.5pt, box(fill: p.paper, inset: 1.5pt, theme.icon(p, ks, e.kind, 5.5pt))),
    if "end" in e { theme.ticket(p, ks, e, pass-label) } else if not e.major { theme.compact(p, ks, e) } else { theme.card(p, ks, e) },
  )

  // 年見出し。次のブロックにくっつけて、ページ末に取り残されないようにする
  let year-block(y, row, first) = {
    let h = 50pt
    block(sticky: true, width: 100%, height: h, above: 0pt, below: row-gap, {
      // 年をまたいで続く帯
      for b in bars.filter(b => b.s < row and row < b.t) {
        place(dx: lane-x(b.lane) - lane-w / 2, rect(width: lane-w, height: h + row-gap, fill: theme.band-paint(p, ks, b.e.kind)))
      }
      // 先頭の年はレールを魔法陣から始める
      let top = if first { h / 2 } else { 0pt }
      place(dx: rail-x, dy: top, line(length: h + row-gap - top, angle: 90deg, stroke: rail-stroke))
      place(horizon, dx: rail-x - 14pt, dy: 5pt, theme.year-mark(p))
      place(bottom, dx: rail-x + rail-gap + 10pt, box(width: 100% - rail-x - rail-gap - 10pt, theme.year-heading(p, y)))
    })
  }

  // 年ごとのグリッド。帯は全体の行番号で計算済みなので、各グリッドの範囲に切り詰めて描く
  let segment(from, to) = {
    let cells = ()
    for j in range(from, to) { cells += event-cells(rows.at(j).e) }
    block(above: 0pt, below: 0pt, grid(
      columns: (date-w, ..range(nl).map(_ => lane-w), rail-w, 1fr),
      column-gutter: (date-gap, ..range(nl).map(_ => lane-gap), rail-gap),
      row-gutter: row-gap,
      grid.vline(x: rail, stroke: rail-stroke, position: end),
      ..bars.filter(b => b.s < to and b.t >= from).map(b => grid.vline(x: 1 + b.lane,
        start: calc.max(b.s, from) - from, end: calc.min(b.t, to - 1) - from + 1,
        stroke: (paint: theme.band-paint(p, ks, b.e.kind), thickness: lane-w, cap: "butt"), position: start)),
      ..cells,
    ))
  }

  set text(fill: p.ink)
  set par(first-line-indent: 0pt, justify: false, leading: 0.6em)
  if legend { theme.legend(p, ks) }
  let years = rows.enumerate().filter(((j, r)) => r.kind == "year").map(((j, r)) => j)
  for (n, j) in years.enumerate() {
    let to = if n + 1 < years.len() { years.at(n + 1) } else { rows.len() }
    year-block(rows.at(j).year, j, n == 0)
    segment(j + 1, to)
  }
}
