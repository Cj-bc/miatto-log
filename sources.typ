// 出典（配信アーカイブ）の目印と、巻末の出典一覧。
//
// 本文では巻末の一覧の番号を目印にする:
//   #quote(attribution: [夜桜みあ ― #src("w_DPLjQYHbo", t: "1:18:17")])[...]
// 1つ目の引数は YouTube の動画 ID（または URL）。data/streams.typ の配信（Notion から書き出したもの）から引く。
// 配信が見つからない・配信日がないときはエラーになる。
// 本文で使った配信だけが、巻末の #source-list() に日付順で載る（配信ごとに QR 1つ）。番号もその順に振る。
#import "theme.typ": p, sparkle, qr, link-underline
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

// URL の再生開始時刻（?t=2340 / ?t=2340s）。なければ none
#let _url-time(url) = {
  let m = url.match(regex("[?&]t=(\\d+)s?(?:[&#]|$)"))
  if m == none { none } else { int(m.captures.at(0)) }
}

// ---------- 本文の目印 ----------

// 小さな再生ボタン
#let play-icon(h) = box(width: h * 1.3, height: h, baseline: h * 0.12,
  rect(width: 100%, height: 100%, radius: h * 0.25, fill: p.ink, inset: 0pt,
    align(center + horizon, polygon(fill: p.paper, (0pt, 0pt), (h * 0.42, h * 0.25), (0pt, h * 0.5)))))

#let _date-text(d) = d.display("[year].[month].[day]")

#let _src-label(key) = label("src-stream-" + key)

// 本文で使った配信を日付順（同じ日ならタイトル順）に並べたもの。この順番が目印の番号になる
#let _cited-streams() = {
  let keys = query(<miatto-src>).map(m => m.value.key).dedup()
  keys.map(k => streams-by-key.at(k)).sorted(key: s => (s.date.display(), s.title))
}

// 配信の中の時刻に付ける枝番（a, b, …。時刻の早い順）。
// 本文で参照している箇所（時刻、または配信全体）が1つだけなら区別は要らないので付けない。配信全体への参照にも付けない
#let _branch(key, t) = {
  let spots = query(<miatto-src>).filter(m => m.value.key == key).map(m => m.value.t).dedup()
  if t == none or spots.len() < 2 { "" } else {
    numbering("a", spots.filter(s => s != none).sorted().position(s => s == t) + 1)
  }
}

// 番号の目印（本文と一覧で同じ見た目）。参考リンクの番号（link-number）とは再生ボタンの有無で見分ける
#let stream-number(n, branch: "") = box({
  play-icon(0.7em)
  h(0.15em)
  text(weight: "bold", fill: p.ink, str(n) + branch)
})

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

// 本文の目印の見た目（文字より少し小さい番号）
#let _src-mark(n, branch: "") = text(size: 0.85em, stream-number(n, branch: branch))

// 凡例に載せる目印の見本。見た目は src と同じで、巻末の一覧には載らない
#let src-sample(n, branch: "") = box(_src-mark(n, branch: branch))

// 出典の目印。▶12（同じ配信の複数の箇所を参照しているときは ▶12a, ▶12b, …）
//   番号と枝番で巻末の一覧を引くと、配信日・タイトル・時刻が分かる。PDF では一覧のその項目に飛ぶ。
#let src(id-or-url, t: none) = {
  let stream = _lookup(id-or-url)
  let t = if t == none { none } else { to-seconds(t) }
  [#metadata((kind: "stream", key: stream.key, t: t))<miatto-src>]
  context {
    // 組版の途中（query がまだ揃っていない間）は見つからないことがある
    let i = _cited-streams().position(s => s.key == stream.key)
    if i != none {
      // 前後の文字とくっついて見えないように、左右を少し空ける
      box(inset: (x: 0.15em), link(_src-label(stream.key),
        _src-mark(i + 1, branch: _branch(stream.key, t))))
    }
  }
}

// ---------- 巻末の出典一覧 ----------

// 本文で使った配信の一覧（日付順）。見出しは呼ぶ側で付ける（pages/sources.typ）
#let source-list() = context {
  let refs = query(<miatto-src>)

  for (i, stream) in _cited-streams().enumerate() {
    let uses = refs.filter(m => m.value.key == stream.key)
    // この配信のある箇所（時刻。none なら配信全体）を参照しているページ
    let page-refs(t) = uses.filter(m => m.value.t == t)
      .map(m => (page: counter(page).at(m.location()).first(), loc: m.location()))
      .dedup(key: u => u.page)
      .map(u => link(u.loc, "p." + str(u.page))).join("、")
    let spots = uses.map(m => m.value.t).dedup()
    let lines = spots.filter(t => t != none).sorted().map(t => {
      let branch = _branch(stream.key, t)
      if branch != "" { strong(branch) + h(0.3em) }
      [#link(stream-url(stream.url, t: t), format-seconds(t) + "〜")（#page-refs(t)）]
    })
    if none in spots { lines.push([配信全体（#page-refs(none)）]) }

    [#block(width: 100%, breakable: false, above: 0.5em, below: 0.5em, inset: (bottom: 4pt),
      stroke: (bottom: (paint: p.ink.lighten(40%), thickness: 0.4pt, dash: "densely-dotted")),
      grid(columns: (44pt, 1fr), column-gutter: 10pt, align: top,
        qr(stream-url(stream.url), size: 44pt, quiet-zone: 1),
        {
          set par(first-line-indent: 0pt, leading: 0.5em, justify: false)
          text(size: 10.5pt, weight: "bold")[#stream-number(i + 1) #h(0.2em) #link(stream-url(stream.url), stream.title)]
          linebreak()
          text(size: 8.5pt, _date-text(stream.date))
          linebreak()
          text(size: 7.5pt)[#box(baseline: -1pt, sparkle(2.5pt, fill: p.ink)) #lines.join(" / ")]
        },
      ))#_src-label(stream.key)]
  }
}

// ---------- 巻末の参考リンク一覧 ----------
// 本文中の link（URL へのもの）は link-marks（master.typ で #show: link-marks）で番号を振って <miatto-link> として記録し、
// 巻末の link-list に、同じ先へのリンクをまとめて載せる（リンク先ごとに QR 1つ）。
// 番号は本全体の通し番号で、リンク先が本文に初めて出てきた順に振る（同じ先へのリンクは同じ番号）。
// 本文のリンクの後ろに番号の目印を付け、一覧のその項目に飛べるようにする。
// 「配信」に載る配信へのリンク、displayLink のカードの中のリンク（no-link-marks の中）、一覧より後ろのリンクには番号を振らず、一覧にも載せない。

#let _no-marks = state("miatto-no-link-marks", false)

// この中のリンクには番号を振らず、一覧にも載せない（displayLink のカードなど）
#let no-link-marks(body) = _no-marks.update(true) + body + _no-marks.update(false)

// リンクの本文を文字列にする。文字だけでできていなければ none（リンクカード全体を包む link など）
#let _plain-text(it) = {
  if type(it) == str { return it }
  let f = it.func()
  if it.has("text") { it.text }  // text・raw・記号（-- など）
  else if f == [ ].func() or f == linebreak { " " }
  else if f == smartquote { if it.double { "\"" } else { "'" } }
  else if f in (strong, emph, underline, highlight, smallcaps, box, link) { _plain-text(it.body) }
  else if it.has("child") { _plain-text(it.child) }  // text(size: ..)[..] などの書式付き
  else if it.has("children") {
    let parts = it.children.map(_plain-text)
    if parts.contains(none) { none } else { parts.join() }
  }
  else { none }
}

// リンクの本文から一覧に出す題を選ぶ。URL をそのまま書いたものしかなければ none
#let _link-title(bodies) = {
  let titles = bodies.map(_plain-text).filter(t => t != none).map(t => t.trim()).filter(t => (
    t != "" and not t.starts-with(regex("https?://"))))
  titles.at(0, default: none)
}

// 同じ先へのリンクをまとめるときの URL（追跡用パラメータや youtube.com / youtu.be の違いは無視する）
#let _link-key(url) = stream-url(url)
#let _link-label(url) = label("miatto-link-" + _link-key(url))
// 番号を振ったリンク先（番号の順）
#let _link-keys() = query(<miatto-link>).map(m => _link-key(m.value.url)).dedup()

// 番号の目印（本文と一覧で同じ見た目）
//   白抜きの数字は小さいと印刷でつぶれるので、周りの文字サイズによらず 7.5pt にする
#let link-number(n) = box(baseline: 1.5pt, rect(fill: p.ink, radius: 2pt, inset: (x: 2.5pt, y: 1.6pt),
  text(size: 7.5pt, weight: "bold", fill: p.paper, str(n))))

// 本文のリンクの後ろに付ける番号
#let _link-mark(n) = h(1.5pt) + link-number(n)

// 凡例に載せるリンクの見本。見た目は本文のリンクと同じで、番号の記録はせず、巻末の一覧にも載らない
#let link-sample(body, n) = box(link-underline(body) + _link-mark(n))

// リンク先を記録して番号を振り、番号の目印だけを出す（context の中で呼ぶ）。body は一覧に出す題
#let _numbered-mark(url, body) = {
  [#metadata((url: url, body: body))<miatto-link>]
  // 組版の途中（query がまだ揃っていない間）は見つからないことがある
  let n = _link-keys().position(k => k == _link-key(url))
  if n != none { box(link(_link-label(url), _link-mark(n + 1))) }
}

// 本文中のリンクに番号を振って記録し、後ろに番号の目印を付ける
#let link-marks(body) = {
  show link: it => {
    if type(it.dest) != str { return it }
    it
    // 本文が文字でないリンクや、リンクの中のリンクには番号を振らない
    if _plain-text(it.body) == none or it.body.func() == link { return }
    context {
      if _no-marks.get() { return }
      if query(selector(<miatto-link-list>).before(here())).len() > 0 { return }
      if stream-key(it.dest) in _cited-streams().map(s => s.key) { return }
      _numbered-mark(it.dest, it.body)
    }
  }
  body
}

// リンクの文字を出さずに、番号の目印だけを並べる（年表など、場所が狭いところ用）
//   links: link(...) の配列。配信データにある動画は「配信」の番号（▶12）、ほかは「参考リンク」の番号になる
//   title: リンクに題がない（URL だけの）ときに、一覧に出す題
#let ref-marks(links, title: none) = links.map(l => {
  if stream-key(l.dest) in streams-by-key { src(l.dest, t: _url-time(l.dest)) }
  else { context _numbered-mark(l.dest, if _link-title((l.body,)) == none { title } else { l.body }) }
}).join()

#let link-list() = [#metadata(none)<miatto-link-list>] + context {
  let refs = query(<miatto-link>)
  let urls = _link-keys()

  for (i, url) in urls.enumerate() {
    let uses = refs.filter(m => _link-key(m.value.url) == url)
    let title = _link-title(uses.map(m => m.value.body))
    // このリンク先を参照しているページ
    let pages = uses.map(m => (page: counter(page).at(m.location()).first(), loc: m.location()))
      .dedup(key: u => u.page)
    let page-refs = pages.map(u => link(u.loc, "p." + str(u.page))).join("、")

    [#metadata(none)#_link-label(url)]
    block(width: 100%, breakable: false, above: 0.5em, below: 0.5em, inset: (bottom: 4pt),
      stroke: (bottom: (paint: p.ink.lighten(40%), thickness: 0.4pt, dash: "densely-dotted")),
      grid(columns: (44pt, 1fr), column-gutter: 10pt, align: top,
        qr(url, size: 44pt, quiet-zone: 1),
        {
          set par(first-line-indent: 0pt, leading: 0.5em, justify: false)
          text(size: 9pt, weight: "bold")[#link-number(i + 1) #h(0.2em) #if title != none { title }]
          linebreak()
          text(size: 7.5pt, link(url, url))
          linebreak()
          text(size: 7.5pt)[#box(baseline: -1pt, sparkle(2.5pt, fill: p.ink)) #page-refs]
        },
      ))
  }
}
