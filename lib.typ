#import "theme.typ": p, paw, qr
#import "sources.typ": src, stream-url, to-seconds, no-link-marks, play-icon
#import "data/streams.typ": stream-key, streams-by-key
#import "@preview/rubby:0.10.2": get-ruby

// rubby は中身を箱の中の段落として組むため、本文の字下げ（master.typ の first-line-indent）が
// 箱の中にも効いて、左に1字分の空きができる。ルビの中だけ字下げをなくす
// （set par を box の外に出すと、そこで本文の段落が切れてしまう）
#let ruby(..args) = box({
  set par(first-line-indent: 0pt)
  get-ruby(
    size: 0.5em,         // Ruby font size
    dy: 0pt,             // Vertical offset of the ruby
    pos: top,            // Ruby position (top or bottom)
    alignment: "center", // Ruby alignment ("center", "start", "between", "around")
    delimiter: "|",      // The delimiter between words
    auto-spacing: false,  // Automatically add necessary space around words
  )(..args)
})

// 小さなお店（買い物袋）のアイコン。play-icon と同じ大きさ・形の地に描く
#let shop-icon(h) = box(width: h * 1.3, height: h, baseline: h * 0.12,
  rect(width: 100%, height: 100%, radius: h * 0.25, fill: p.ink, inset: 0pt, {
    place(top + left, dx: h * 0.5, dy: h * 0.17,
      rect(width: h * 0.3, height: h * 0.35, radius: h * 0.15, stroke: h * 0.09 + p.paper))
    place(top + left, dx: h * 0.36, dy: h * 0.38, rect(width: h * 0.58, height: h * 0.44, radius: h * 0.06, fill: p.paper))
  }))

// 動画などへのリンクカード（左に QR コード、右にタイトル）
//   qr-style: "themed"（テーマに合わせた見た目）| "plain"（ふつうの見た目）| none（QR なし）
//   qr-size: QR コードの一辺
//   t: 再生を始める時刻（"1:18:17" か秒数）。QR とリンクもその時刻からになる
//   kind: "watch"（動画）| "shop"（販売ページ）| auto（BOOTH の URL なら shop、ほかは watch）
//   配信データにある動画なら、出典の目印（番号）も出し、巻末の出典一覧に載せる
//   small: true なら、細枠・小さめの文字の控えめなカードにする（ふつうは displayLinks から使う）
//   height: カードの高さ
#let displayLink(url, title, credit, qr-style: "themed", qr-size: auto, t: none, kind: auto, small: false, height: auto) = {
  let qr-size = if qr-size != auto { qr-size } else if small { 44pt } else { 48pt }
  let kind = if kind != auto { kind } else if url.contains("booth.pm") { "shop" } else { "watch" }
  assert(kind in ("watch", "shop"), message: "displayLink: kind は watch か shop です: " + repr(kind))
  let t = if t == none { none } else { to-seconds(t) }
  let known = stream-key(url) in streams-by-key
  let target = stream-url(url, t: t)
  // カードには QR があるので、巻末の参考リンク一覧には載せない（番号も振らない）
  no-link-marks(link(url)[
    #block(width: 100%, height: height, breakable: false, above: 0.8em, below: 0.8em,
      stroke: if small { 0.5pt + p.ink } else { 1pt + p.ink }, radius: 4pt, fill: p.card, inset: if small { 5pt } else { 6pt }, {
      set par(leading: 0.6em)
      let label = {
        set par(first-line-indent: 0pt)
        text(size: 7.5pt, weight: "bold", tracking: 1pt)[#if kind == "shop" [#shop-icon(0.9em) SHOP] else [#box(baseline: 0pt, paw(3pt, fill: p.ink)) WATCH]]
        if known { h(6pt); text(size: 8pt, src(url, t: t)) }
        linebreak()
        link(target, text(size: if small { 9.5pt } else { 13pt }, weight: "bold", title))
        if credit != none and credit != "" { linebreak(); text(size: 8pt, credit) }
      }
      if qr-style == none { label } else {
        // カードの白地と内側の余白が QR コードの周りの余白を兼ねるので、QR コード自体の余白は 1 モジュールにする
        grid(columns: (qr-size, 1fr), column-gutter: if small { 7pt } else { 10pt }, align: horizon,
          qr(target, size: qr-size, style: qr-style, quiet-zone: 1), label)
      }
    })
  ])
}

// 控えめなリンクカードを2枚ずつ並べる。特に見てほしいものは displayLink（大きいカード）にし、
// 同じ種類のリンクが続くところはこちらを使う。奇数枚なら最後の1枚は横幅いっぱいにする
//   cards: (url: .., title: .., credit: .., t: .., kind: ..) の並び（credit 以降は省略可。意味は displayLink と同じ）
#let displayLinks(..cards) = {
  let gap = 8pt
  let card(c, height: auto) = displayLink(c.url, c.title, c.at("credit", default: none),
    t: c.at("t", default: none), kind: c.at("kind", default: auto), small: true, height: height)
  for row in cards.pos().chunks(2) {
    block(width: 100%, breakable: false, above: gap, below: gap, layout(area => {
      let w = if row.len() == 2 { (area.width - gap) / 2 } else { area.width }
      // 並んだ2枚の高さを、高いほうにそろえる
      let h = calc.max(..row.map(c => measure(card(c), width: w).height))
      grid(columns: row.map(_ => 1fr), column-gutter: gap, ..row.map(c => card(c, height: h)))
    }))
  }
}

// 小さな X（旧 Twitter）のアイコン。play-icon と同じ大きさ・形の地に × を描く
#let x-icon(h) = box(width: h * 1.3, height: h, baseline: h * 0.12,
  rect(width: 100%, height: 100%, radius: h * 0.25, fill: p.ink, inset: 0pt,
    align(center + horizon, box(width: h * 0.5, height: h * 0.5, {
      let stroke = (paint: p.paper, thickness: h * 0.12)
      place(top + left, line(start: (0pt, 0pt), end: (h * 0.5, h * 0.5), stroke: stroke))
      place(top + left, line(start: (h * 0.5, 0pt), end: (0pt, h * 0.5), stroke: stroke))
    }))))

// チャンネルやアカウントへの小さなリンクカード（左に QR コード、右にサービス名と名前）
//   icon: サービス名の前に置くアイコン（play-icon・x-icon など）
//   show-url: 名前の下に URL も書く（長い URL は横幅いっぱいのカードで使う）
#let account-card(url, service, name, icon: none, qr-size: 52pt, show-url: false) = no-link-marks(link(url,
  // カードには QR があるので、巻末の参考リンク一覧には載せない（番号も振らない）
  block(width: 100%, breakable: false, stroke: 1pt + p.ink, radius: 4pt, fill: p.card, inset: 6pt, {
    set par(first-line-indent: 0pt, leading: 0.6em)
    grid(columns: (qr-size, 1fr), column-gutter: 8pt, align: horizon,
      qr(url, size: qr-size, quiet-zone: 1), {
        text(size: 7.5pt, weight: "bold", tracking: 0.5pt)[#icon #service]
        linebreak()
        link(url, text(size: 11pt, weight: "bold", name))
        if show-url {
          linebreak()
          link(url, text(size: 9pt, url))
        }
      })
  })))

// account-card を2枚ずつ並べる。奇数枚なら最後の1枚は横幅いっぱいにする
#let account-cards(..cards) = block(width: 100%, breakable: false, above: 1.4em, below: 1em, {
  let cards = cards.pos()
  let last = if calc.odd(cards.len()) { (grid.cell(colspan: 2, cards.pop()),) } else { () }
  grid(columns: (1fr, 1fr), column-gutter: 12pt, row-gutter: 12pt, ..cards, ..last)
})
