#let displayLink(url, title, credit) = box(height:10%,
  stack(dir: ltr,
    spacing: 1em,
    square(height: 100%, stroke: black),
    // TODO QR
    block(inset: 0.5em,
      stack(dir: ttb
           , link(url, text(size: 2em, title))
           , text(credit))
    )
  )
)

