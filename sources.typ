// 出典（配信アーカイブ）の目印と、巻末の出典一覧。
//
// 本文では配信日を目印にする:
//   #quote(attribution: [夜桜みあ ― #src("w_DPLjQYHbo", t: "1:18:17")])[...]
// 1つ目の引数は YouTube の動画 ID（または URL）。data/streams.typ の配信から引く。
// 本文で使った配信だけが、巻末の #source-list() に日付順で載る（配信ごとに QR 1つ）。
#import "@preview/tiaoma:0.3.0"
#import "theme.typ": p, sparkle
#import "data/streams.typ": stream-key, streams-by-key, youtube-id

// ---------- URL ----------

// URL から共有元の追跡用パラメータ（si=）を除く
#let _strip-si(url) = url.replace(regex("([?&])si=[^&#]*&?"), m => m.captures.at(0)).trim(regex("[?&]"), at: end)

// 秒 → "h:mm:ss"（1時間未満は "m:ss"）
#let format-seconds(s) = {
  let (h, m, sec) = (calc.quo(s, 3600), calc.quo(calc.rem(s, 3600), 60), calc.rem(s, 60))
  let pad(n) = if n < 10 { "0" + str(n) } else { str(n) }
  if h > 0 { str(h) + ":" + pad(m) + ":" + pad(sec) } else { str(m) + ":" + pad(sec) }
}

// "1:18:17" / "18:17" / 秒数（int）→ 秒数
#let to-seconds(t) = if type(t) == int { t } else {
  t.split(":").map(int).fold(0, (acc, n) => acc * 60 + n)
}

// 配信の URL。t（秒）があればその時刻から再生する。YouTube は短い形（QR が小さくなる）
#let stream-url(url, t: none) = {
  let id = youtube-id(url)
  if id != none {
    "https://youtu.be/" + id + if t != none { "?t=" + str(t) }
  } else {
    _strip-si(url)
  }
}

// QR コード（一色刷りでも読めるよう、ink の色で刷る）
#let qr(url, size) = tiaoma.qrcode(url, width: size, options: (fg-color: p.ink, bg-color: p.paper))

// ---------- 本文の目印 ----------

// 小さな再生ボタン
#let play-icon(h) = box(width: h * 1.3, height: h, baseline: h * 0.12,
  rect(width: 100%, height: 100%, radius: h * 0.25, fill: p.ink, inset: 0pt,
    align(center + horizon, polygon(fill: p.paper, (0pt, 0pt), (h * 0.42, h * 0.25), (0pt, h * 0.5)))))

#let _date-text(d) = if d == none { "????.??.??" } else { d.display("[year].[month].[day]") }

#let _src-label(key) = label("src-stream-" + key)

// 同じ日に配信が複数あれば、目印の末尾に a, b, … を付けて区別する（本文で使ったものの中でだけ）
#let _cited-streams() = {
  let keys = query(<miatto-src>).map(m => m.value.key).dedup()
  keys.map(k => streams-by-key.at(k))
}
#let _suffix(stream, cited) = {
  if stream.date == none { return "" }
  let same = cited.filter(s => s.date == stream.date).sorted(key: s => s.title)
  if same.len() < 2 { "" } else { "abcdefghijklmnopqrstuvwxyz".at(same.position(s => s.key == stream.key)) }
}

#let _lookup(id-or-url) = {
  let key = stream-key(id-or-url)
  assert(key in streams-by-key,
    message: "src: 配信が見つかりません: " + id-or-url + "（data/notion_export/streams.json か data/extra-streams.typ に追加してください）")
  streams-by-key.at(key)
}

// 出典の目印。▶ 2021.03.01 1:18:17〜
//   紙では日付と時刻で配信を探せる。PDF では巻末の一覧に飛ぶ。
#let src(id-or-url, t: none) = {
  let stream = _lookup(id-or-url)
  let t = if t == none { none } else { to-seconds(t) }
  [#metadata((kind: "stream", key: stream.key, t: t))<miatto-src>]
  context {
    let mark = text(size: 0.85em, weight: "bold", fill: p.ink, {
      play-icon(0.7em)
      h(0.2em)
      _date-text(stream.date) + _suffix(stream, _cited-streams())
      if t != none { h(0.3em) + format-seconds(t) + "〜" }
    })
    box(link(_src-label(stream.key), mark))
  }
}

// ---------- 巻末の出典一覧 ----------

// 本文で使った配信の一覧（日付順）。見出しは呼ぶ側で付ける（pages/sources.typ）
#let source-list() = context {
  let refs = query(<miatto-src>)
  let cited = _cited-streams().sorted(key: s => (
    if s.date == none { "9999" } else { s.date.display() }, s.title))

  for stream in cited {
    let uses = refs.filter(m => m.value.key == stream.key)
    // この配信を参照している時刻と、そのページ
    let times = uses.map(m => (t: m.value.t, page: counter(page).at(m.location()).first(), loc: m.location()))
    let page-ref(u) = link(u.loc, "p." + str(u.page))
    let lines = times.filter(u => u.t != none).sorted(key: u => u.t).map(u =>
      [#link(stream-url(stream.url, t: u.t), format-seconds(u.t) + "〜")（#page-ref(u)）])
    let no-time = times.filter(u => u.t == none)
    if no-time.len() > 0 { lines.push([配信全体（#no-time.map(page-ref).join("、")）]) }

    [#block(width: 100%, breakable: false, above: 0.9em, below: 0.9em, inset: (bottom: 6pt),
      stroke: (bottom: (paint: p.ink.lighten(40%), thickness: 0.4pt, dash: "densely-dotted")),
      grid(columns: (44pt, 1fr), column-gutter: 10pt, align: top,
        qr(stream-url(stream.url), 44pt),
        {
          set par(first-line-indent: 0pt, leading: 0.5em)
          text(size: 11pt, weight: "bold")[#play-icon(0.75em) #h(0.2em) #_date-text(stream.date)#_suffix(stream, cited)]
          if stream.date == none { text(size: 7pt, fill: p.ink.lighten(30%))[（配信日未確認）] }
          linebreak()
          link(stream-url(stream.url), text(size: 8.5pt, stream.title))
          linebreak()
          text(size: 7.5pt)[#box(baseline: -1pt, sparkle(2.5pt, fill: p.ink)) #lines.join(" / ")]
        },
      ))#_src-label(stream.key)]
  }
}
