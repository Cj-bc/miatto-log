#import "theme.typ": p, sakura, sparkle, paw
#import "sources.typ": qr, src, stream-url, to-seconds
#import "data/streams.typ": stream-key, streams-by-key

// 動画などへのリンクカード（左に QR、右にタイトル）
//   t: 再生を始める時刻（"1:18:17" か秒数）。QR とリンクもその時刻からになる
//   配信データにある動画なら、配信日の目印も出し、巻末の出典一覧に載せる
#let displayLink(url, title, credit, t: none) = {
  let t = if t == none { none } else { to-seconds(t) }
  let known = stream-key(url) in streams-by-key
  let target = stream-url(url, t: t)
  block(width: 100%, breakable: false, above: 0.8em, below: 0.8em,
    stroke: 1pt + p.ink, radius: 4pt, fill: p.card, inset: 6pt, {
    place(top + right, dx: 4pt, dy: -12pt, sakura(6pt, fill: p.sakura, stroke: 0.6pt + p.ink))
    place(top + right, dx: -10pt, dy: -7pt, sparkle(3pt, fill: p.gold))
    grid(columns: (48pt, 1fr), column-gutter: 10pt, align: horizon,
      qr(target, 48pt),
      {
        set par(first-line-indent: 0pt)
        text(size: 6.5pt, weight: "bold", tracking: 1pt)[#box(baseline: 0pt, paw(3pt, fill: p.ink)) WATCH]
        if known { h(6pt); text(size: 8pt, src(url, t: t)) }
        linebreak()
        link(target, text(size: 15pt, weight: "bold", title))
        if credit != none and credit != "" { linebreak(); text(size: 8pt, credit) }
      },
    )
  })
}
