// 出典の目印と、巻末の出典一覧。
//
// 配信は配信日を目印にする:
//   #quote(attribution: [夜桜みあ ― #src("w_DPLjQYHbo", t: "1:18:17")])[...]
// 1つ目の引数は YouTube の動画 ID（または URL）。data/streams.typ の配信（Notion から書き出したもの）から引く。
// 配信が見つからない・配信日がないときはエラーになる。
//
// SNS の投稿は投稿日とアカウントを目印にする:
//   #post("https://x.com/yozakura_mia/status/1226471739783168002")
// X と Bluesky は URL から投稿日とアカウントを取る。それ以外は date: と by: が要る（ないとエラー）。
//
// 本文で使ったものだけが、巻末の #source-list(kind: ...) に日付順で載る（出典ごとに QR 1つ）。
#import "theme.typ": p, sparkle, qr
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

// ---------- 本文の目印 ----------

// 小さな再生ボタン
#let play-icon(h) = box(width: h * 1.3, height: h, baseline: h * 0.12,
  rect(width: 100%, height: 100%, radius: h * 0.25, fill: p.ink, inset: 0pt,
    align(center + horizon, polygon(fill: p.paper, (0pt, 0pt), (h * 0.42, h * 0.25), (0pt, h * 0.5)))))

#let _date-text(d) = d.display("[year].[month].[day]")

#let _src-label(kind, key) = label("src-" + kind + "-" + key)

// 本文で使った出典（種類ごと、重複なし）。配信は streams-by-key の項目、投稿は目印に埋めた情報
#let _cited(kind) = {
  let found = (:)
  for m in query(<miatto-src>).filter(m => m.value.kind == kind) {
    if m.value.key not in found {
      found.insert(m.value.key, if kind == "stream" { streams-by-key.at(m.value.key) } else { m.value.item })
    }
  }
  found.values()
}
#let _cited-streams() = _cited("stream")

// 目印が同じになるもの（同じ日の配信、同じ日・同じアカウントの投稿）が複数あれば、
// 末尾に a, b, … を付けて区別する（本文で使ったものの中でだけ）
#let _group-key(item) = (item.date.display(), item.at("by", default: none))
#let _suffix(item, cited) = {
  let same = cited.filter(s => _group-key(s) == _group-key(item)).sorted(key: s => s.title)
  if same.len() < 2 { "" } else { "abcdefghijklmnopqrstuvwxyz".at(same.position(s => s.key == item.key)) }
}

// 出典にする配信を引く。見つからない・配信日やタイトルがないときはコンパイルを止める
#let _lookup(id-or-url) = {
  let key = stream-key(id-or-url)
  assert(key in streams-by-key,
    message: "src: 配信が見つかりません: " + id-or-url + "（Notion の配信データベースに追加してください）")
  let stream = streams-by-key.at(key)
  assert(stream.date != none,
    message: "src: 配信日がありません: " + stream.key + " " + stream.title + "（Notion で配信日を設定してください）")
  assert(stream.title != none and stream.title != "",
    message: "src: タイトルがありません: " + stream.key + "（Notion で名前を設定してください）")
  stream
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
    box(link(_src-label("stream", stream.key), mark))
  }
}

// ---------- SNS の投稿 ----------

// 吹き出し
#let post-icon(h) = box(width: h * 1.3, height: h, baseline: h * 0.12, {
  place(rect(width: 100%, height: h * 0.78, radius: h * 0.25, fill: p.ink))
  place(dx: h * 0.3, dy: h * 0.7, polygon(fill: p.ink, (0pt, 0pt), (h * 0.35, 0pt), (0pt, h * 0.3)))
})

// UNIX 時刻（ミリ秒）→ 日本時間の日付
#let _jst-date(ms) = {
  let t = datetime(year: 1970, month: 1, day: 1, hour: 0, minute: 0, second: 0) + duration(seconds: calc.quo(ms, 1000) + 9 * 3600)
  datetime(year: t.year(), month: t.month(), day: t.day())
}

// "YYYY-MM-DD" か datetime → datetime（日付だけ）
#let _to-date(d) = if type(d) == datetime { datetime(year: d.year(), month: d.month(), day: d.day()) } else {
  let (y, m, day) = d.split("-").map(int)
  datetime(year: y, month: m, day: day)
}

// URL から分かること（platform・アカウント・投稿日）。分からないものは none
#let _parse-post(url) = {
  // X / Twitter: 投稿 ID（snowflake）の上位ビットが投稿時刻（ミリ秒、2010-11-04 起点）
  let m = url.match(regex("^https?://(?:www\.|mobile\.)?(?:x|twitter)\.com/([A-Za-z0-9_]+)/status(?:es)?/(\d+)"))
  if m != none {
    let (handle, id) = m.captures
    return (
      platform: "X",
      url: "https://x.com/" + handle + "/status/" + id,
      by: if handle == "i" { none } else { "@" + handle },
      date: _jst-date(calc.quo(int(id), 4194304) + 1288834974657),
    )
  }
  // Bluesky: rkey（TID）は base32 で、上位 53 ビットが投稿時刻（マイクロ秒）
  let m = url.match(regex("^https?://bsky\.app/profile/([^/]+)/post/([a-z2-7]{13})"))
  if m != none {
    let (handle, rkey) = m.captures
    let alphabet = "234567abcdefghijklmnopqrstuvwxyz"
    let n = rkey.clusters().fold(0, (acc, c) => acc * 32 + alphabet.position(c))
    return (
      platform: "Bluesky",
      url: "https://bsky.app/profile/" + handle + "/post/" + rkey,
      by: "@" + handle,
      date: _jst-date(calc.quo(calc.quo(n, 1024), 1000)),
    )
  }
  (platform: none, url: _strip-si(url), by: none, date: none)
}

// SNS の投稿を出典にする目印。💬 2020.02.10 @yozakura_mia
//   date: 投稿日（"YYYY-MM-DD"）。X / Bluesky 以外では必須
//   by: 投稿したアカウント。X / Bluesky 以外では必須
//   platform: SNS の名前（巻末に出す）。X / Bluesky 以外では必須
//   note: 巻末に添える説明（「告知ツイート」など）
#let post(url, date: none, by: none, platform: none, note: none) = {
  let parsed = _parse-post(url)
  let item = (
    key: parsed.url,
    url: parsed.url,
    platform: if platform != none { platform } else { parsed.platform },
    by: if by != none { by } else { parsed.by },
    date: if date != none { _to-date(date) } else { parsed.date },
    note: note,
  )
  assert(item.date != none, message: "post: 投稿日が分かりません: " + url + "（date: \"YYYY-MM-DD\" を指定してください）")
  assert(item.by != none, message: "post: 投稿したアカウントが分かりません: " + url + "（by: を指定してください）")
  assert(item.platform != none, message: "post: SNS の名前が分かりません: " + url + "（platform: を指定してください）")
  // 目印が同じものを並べ替えるときのため、title にもアカウントを入れておく
  item.insert("title", item.by + " " + item.url)

  [#metadata((kind: "post", key: item.key, t: none, item: item))<miatto-src>]
  context {
    let mark = text(size: 0.85em, weight: "bold", fill: p.ink, {
      post-icon(0.7em)
      h(0.2em)
      _date-text(item.date) + _suffix(item, _cited("post"))
      h(0.3em)
      item.by
    })
    box(link(_src-label("post", item.key), mark))
  }
}

// ---------- 巻末の出典一覧 ----------

// 巻末の1項目：左に QR、右に目印・説明・参照しているページ
#let _entry(kind, item, icon, head, desc, lines) = [#block(width: 100%, breakable: false, above: 0.9em, below: 0.9em, inset: (bottom: 6pt),
  stroke: (bottom: (paint: p.ink.lighten(40%), thickness: 0.4pt, dash: "densely-dotted")),
  grid(columns: (44pt, 1fr), column-gutter: 10pt, align: top,
    qr(item.url, size: 44pt, quiet-zone: 1),
    {
      set par(first-line-indent: 0pt, leading: 0.5em)
      text(size: 11pt, weight: "bold")[#icon(0.75em) #h(0.2em) #head]
      linebreak()
      text(size: 8.5pt, desc)
      linebreak()
      text(size: 7.5pt)[#box(baseline: -1pt, sparkle(2.5pt, fill: p.ink)) #lines.join(" / ")]
    },
  ))#_src-label(kind, item.key)]

// 本文で使った出典の一覧（日付順）。1つもなければ何も出さない
//   kind: "stream"（配信）か "post"（SNS の投稿）
//   heading: 一覧の見出し。一覧が空なら見出しも出さない
#let source-list(kind: "stream", heading: none) = context {
  assert(kind in ("stream", "post"), message: "source-list: kind は stream か post です: " + repr(kind))
  let refs = query(<miatto-src>).filter(m => m.value.kind == kind)
  let cited = _cited(kind).sorted(key: s => (s.date.display(), s.title))
  if cited.len() == 0 { return }
  if heading != none { std.heading(level: 2, heading) }

  for item in cited {
    // この出典を参照している時刻と、そのページ
    let uses = refs.filter(m => m.value.key == item.key).map(m =>
      (t: m.value.t, page: counter(page).at(m.location()).first(), loc: m.location()))
    let page-ref(u) = link(u.loc, "p." + str(u.page))
    // 同じページからの参照は1つにまとめる
    let page-refs(us) = us.fold((), (acc, u) => if acc.any(a => a.page == u.page) { acc } else { acc + (u,) }).map(page-ref).join("、")
    let head = [#_date-text(item.date)#_suffix(item, cited)]

    if kind == "stream" {
      let url = stream-url(item.url)
      let lines = uses.filter(u => u.t != none).sorted(key: u => u.t).map(u =>
        [#link(stream-url(item.url, t: u.t), format-seconds(u.t) + "〜")（#page-ref(u)）])
      let no-time = uses.filter(u => u.t == none)
      if no-time.len() > 0 { lines.push([配信全体（#page-refs(no-time)）]) }
      _entry(kind, (..item, url: url), play-icon, head, link(url, item.title), lines)
    } else {
      let desc = [#link(item.url)[#item.platform の投稿]#if item.note != none [ ― #item.note]]
      _entry(kind, item, post-icon, [#head #h(0.3em) #item.by], desc, (page-refs(uses),))
    }
  }
}
