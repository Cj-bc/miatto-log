#import "theme.typ": p, sakura, sparkle, paw, qr

// 動画などへのリンクカード（左に QR コード、右にタイトル）
//   qr-style: "themed"（テーマに合わせた見た目）| "plain"（ふつうの見た目）| none（QR なし）
//   qr-size: QR コードの一辺
#let displayLink(url, title, credit, qr-style: "themed", qr-size: 48pt) = block(width: 100%, breakable: false, above: 0.8em, below: 0.8em,
  stroke: 1pt + p.ink, radius: 4pt, fill: p.card, inset: 6pt, {
  place(top + right, dx: 4pt, dy: -12pt, sakura(6pt, fill: p.sakura, stroke: 0.6pt + p.ink))
  place(top + right, dx: -10pt, dy: -7pt, sparkle(3pt, fill: p.gold))
  let label = {
    set par(first-line-indent: 0pt)
    text(size: 6.5pt, weight: "bold", tracking: 1pt)[#box(baseline: 0pt, paw(3pt, fill: p.ink)) WATCH]
    linebreak()
    link(url, text(size: 15pt, weight: "bold", title))
    if credit != none and credit != "" { linebreak(); text(size: 8pt, credit) }
  }
  if qr-style == none { label } else {
    // カードの白地と内側の余白が QR コードの周りの余白を兼ねるので、QR コード自体の余白は 1 モジュールにする
    grid(columns: (qr-size, 1fr), column-gutter: 10pt, align: horizon,
      qr(url, size: qr-size, style: qr-style, quiet-zone: 1), label)
  }
})
