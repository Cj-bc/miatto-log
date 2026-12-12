#import "theme.typ": p, sakura, sparkle, paw

// 動画などへのリンクカード（左に QR 用の枠、右にタイトル）
#let displayLink(url, title, credit) = block(width: 100%, breakable: false, above: 0.8em, below: 0.8em,
  stroke: 1pt + p.ink, radius: 4pt, fill: p.card, inset: 6pt, {
  place(top + right, dx: 4pt, dy: -12pt, sakura(6pt, fill: p.sakura, stroke: 0.6pt + p.ink))
  place(top + right, dx: -10pt, dy: -7pt, sparkle(3pt, fill: p.gold))
  grid(columns: (48pt, 1fr), column-gutter: 10pt, align: horizon,
    // TODO QR
    box(width: 48pt, height: 48pt, radius: 3pt, stroke: (paint: p.ink, thickness: 0.8pt, dash: "dashed"),
      align(center + horizon, text(size: 7pt, fill: p.ink.lighten(40%), weight: "bold", "QR"))),
    {
      set par(first-line-indent: 0pt)
      text(size: 6.5pt, weight: "bold", tracking: 1pt)[#box(baseline: 0pt, paw(3pt, fill: p.ink)) WATCH]
      linebreak()
      link(url, text(size: 15pt, weight: "bold", title))
      if credit != none and credit != "" { linebreak(); text(size: 8pt, credit) }
    },
  )
})
