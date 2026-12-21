#import "theme.typ": p, sakura, sparkle, paw, qr
#import "sources.typ": src, stream-url, to-seconds, no-link-marks
#import "data/streams.typ": stream-key, streams-by-key

// 動画などへのリンクカード（左に QR コード、右にタイトル）
//   qr-style: "themed"（テーマに合わせた見た目）| "plain"（ふつうの見た目）| none（QR なし）
//   qr-size: QR コードの一辺
//   t: 再生を始める時刻（"1:18:17" か秒数）。QR とリンクもその時刻からになる
//   配信データにある動画なら、配信日の目印も出し、巻末の出典一覧に載せる
#let displayLink(url, title, credit, qr-style: "themed", qr-size: 48pt, t: none) = {
  let t = if t == none { none } else { to-seconds(t) }
  let known = stream-key(url) in streams-by-key
  let target = stream-url(url, t: t)
  // カードには QR があるので、巻末の参考リンク一覧には載せない（番号も振らない）
  no-link-marks(link(url)[
    #block(width: 100%, breakable: false, above: 0.8em, below: 0.8em,
      stroke: 1pt + p.ink, radius: 4pt, fill: p.card, inset: 6pt, {
      place(top + right, dx: 4pt, dy: -12pt, sakura(6pt, fill: p.sakura, stroke: 0.6pt + p.ink))
      place(top + right, dx: -10pt, dy: -7pt, sparkle(3pt, fill: p.gold))
      let label = {
        set par(first-line-indent: 0pt)
        text(size: 6.5pt, weight: "bold", tracking: 1pt)[#box(baseline: 0pt, paw(3pt, fill: p.ink)) WATCH]
        if known { h(6pt); text(size: 8pt, src(url, t: t)) }
        linebreak()
        link(target, text(size: 15pt, weight: "bold", title))
        if credit != none and credit != "" { linebreak(); text(size: 8pt, credit) }
      }
      if qr-style == none { label } else {
        // カードの白地と内側の余白が QR コードの周りの余白を兼ねるので、QR コード自体の余白は 1 モジュールにする
        grid(columns: (qr-size, 1fr), column-gutter: 10pt, align: horizon,
          qr(target, size: qr-size, style: qr-style, quiet-zone: 1), label)
      }
    })
  ])
}
