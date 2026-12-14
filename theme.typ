// みあっとろぐ！全体のテーマ。02-timeline（packages/timeline）と同じ
// 魔法 × 桜 × 黒猫 のモチーフ・配色を、見出しや表・引用などにも使う。
//
// 刷り方はコンパイル時に切り替える:
//   typst compile --font-path assets/fonts master.typ                       # フルカラー
//   typst compile --font-path assets/fonts --input print=mono master.typ    # 一色刷り（スミ）
//   typst compile ... --input print=mono --input ink=#26244f master.typ     # 一色刷り（特色）
//
// 一色刷りでは全色が ink の濃淡になる。色だけに頼らず、形（アイコン・模様）でも
// 区別できるようにしてあるので、どちらでも読める。

#import "packages/timeline/lib.typ": default-palette, mono-palette
#import "packages/timeline/src/motifs.typ": *

#let mode = sys.inputs.at("print", default: "color")
#assert(mode in ("color", "mono"), message: "theme: --input print は color か mono です: " + repr(mode))
#let is-mono = mode == "mono"

#let palette = if is-mono {
  let ink = sys.inputs.at("ink", default: none)
  mono-palette(ink: if ink == none { luma(0) } else { rgb(ink) })
} else { default-palette }
#let p = palette

// 薄い地色。フルカラーでは淡い色、一色刷りでは薄い網になる
#let tint(c, amount: 60%) = c.lighten(amount)

// ---------- 部品 ----------

// 外側（小口側）。奇数ページは右、偶数ページは左
#let outer-side() = if calc.odd(here().page()) { right } else { left }

// 章見出しの黒猫の首のかしげ角度。
//   既定では見出しの文字列から疑似ランダムに cat-tilts の中から選ぶ（ビルドごとに変わらない）。
//   特定の見出しだけ変えたいときは、その見出しの直前に #theme.cat-tilt(-10deg) と書く。
#let cat-tilts = (-12deg, -6deg, 0deg, 6deg, 12deg)
#let _cat-tilt-state = state("theme-cat-tilt", none)
#let cat-tilt(angle) = _cat-tilt-state.update(angle)

#let _plain-text(c) = {
  if type(c) == str { c }
  else if c.has("text") { _plain-text(c.text) }
  else if c.has("children") { c.children.map(_plain-text).join() }
  else if c.has("body") { _plain-text(c.body) }
  else { "" }
}
// 文字列から決まる疑似乱数で tilts の中から1つ選ぶ
#let _pick-tilt(body, tilts) = {
  let h = 7
  for cp in _plain-text(body).codepoints() { h = calc.rem(h * 31 + str.to-unicode(cp), 1000003) }
  tilts.at(calc.rem(h, tilts.len()))
}

// 章扉の見出し：魔法陣 ＋ 猫耳つきの帯 ＋ 点線と桜
#let chapter-heading(body) = context {
  let side = outer-side()
  let mark = box(width: 34pt, height: 34pt, {
    place(magic-circle(17pt, ink: p.ink, bg: p.paper))
    place(dx: 10pt, dy: 10pt, sakura(7pt, fill: p.sakura, stroke: 0.6pt + p.ink))
  })
  let band = box(fill: p.ink, radius: 3pt, inset: (x: 12pt, y: 7pt), {
    // 帯の内側の端に、黒猫が座ってしっぽを垂らす。猫は帯の上に乗るだけなので、
    // 帯の中に余白は足さない（左右の余白は揃ったまま）。奇数ページは左右反転
    let tilt = _cat-tilt-state.get()
    if tilt == none { tilt = _pick-tilt(body, cat-tilts) }
    // 反転した猫では回転も逆向きになるので、見た目の向きを揃えるため符号を反転する
    let cat = sitting-cat(28pt, fill: p.ink, eye: p.cat-eye, tilt: if side == right { -tilt } else { tilt })
    if side == right {
      place(top + left, dx: -2pt, dy: -27pt, scale(x: -100%, cat))
    } else {
      place(top + right, dx: 2pt, dy: -27pt, cat)
    }
    // 外側の角にきらめき
    place(top + if side == right { right } else { left }, dx: if side == right { 6pt } else { -6pt }, dy: -8pt,
      sparkle(4pt, fill: p.gold))
    // 本文の字下げ（first-line-indent）が帯の中に効かないようにする
    set par(first-line-indent: 0pt)
    text(size: 25pt, weight: "bold", tracking: 2pt, fill: p.on-ink, body)
  })
  let trail = box(width: 1fr, height: 10pt, {
    place(horizon, line(length: 100%, stroke: (paint: p.ink, thickness: 0.8pt, dash: "loosely-dotted")))
  })
  let deco = (
    box(baseline: -6pt, crescent(4.5pt, fill: p.gold, bg: p.paper)),
    box(baseline: 0pt, sparkle(3pt, fill: p.ink)),
    box(baseline: -4pt, petal(3.5pt, fill: p.sakura, stroke: 0.5pt + p.ink, angle: 25deg)),
  )
  let items = (mark, h(6pt), band, h(6pt), ..deco, h(4pt), trail)
  block(width: 100%, above: 4pt, below: 18pt, sticky: true, inset: (top: 8pt),
    align(horizon, if side == right { items.rev().join() } else { items.join() }))
}

// 節見出し：桜アイコン ＋ 蛍光ペン風の帯 ＋ 点線
#let section-heading(body) = block(width: 100%, above: 1.6em, below: 0.8em, sticky: true, {
  box(baseline: 1pt, sakura(5.5pt, fill: p.sakura, stroke: 0.6pt + p.ink))
  h(5pt)
  highlight(fill: tint(p.sakura, amount: 35%), top-edge: 0.35em, bottom-edge: -0.15em, extent: 2pt,
    text(size: 13pt, weight: "bold", tracking: 0.5pt, body))
  h(6pt)
  box(width: 1fr, line(length: 100%, stroke: (paint: p.ink, thickness: 0.6pt, dash: "loosely-dotted")))
})

// 小見出し：肉球アイコン
#let subsection-heading(body) = block(above: 1.3em, below: 0.6em, sticky: true, {
  box(baseline: 0pt, paw(4.5pt, fill: p.ink))
  h(5pt)
  text(size: 11pt, weight: "bold", body)
  h(4pt)
  box(baseline: -4pt, sparkle(2.5pt, fill: p.gold))
})

// それより下：きらめき
#let minor-heading(body) = block(above: 1.1em, below: 0.5em, sticky: true, {
  box(baseline: -1pt, sparkle(3.5pt, fill: p.ink))
  h(4pt)
  text(size: 10pt, weight: "bold", body)
})

// 引用：角丸カード ＋ 大きな引用符 ＋ 桜
#let quote-card(it) = block(width: 100%, breakable: true, above: 1em, below: 1em,
  fill: tint(p.lavender, amount: 70%), stroke: (left: 2.5pt + p.ink, rest: 0.6pt + p.ink), radius: (right: 4pt),
  // 上の余白は引用符・桜の飾りと1行目が近づきすぎないよう広めにとる
  inset: (top: 20pt, bottom: 9pt, left: 16pt, right: 12pt), {
  place(top + left, dx: -11pt, dy: -18pt, text(size: 22pt, weight: "bold", fill: p.ink, "“"))
  place(top + right, dx: 8pt, dy: -14pt, sakura(6pt, fill: p.sakura, stroke: 0.6pt + p.ink))
  place(top + right, dx: -6pt, dy: -8pt, sparkle(3pt, fill: p.gold))
  set text(fill: p.ink.lighten(15%))
  set par(first-line-indent: 0pt)
  it.body
  if it.attribution != none {
    align(right, text(size: 0.85em)[#box(baseline: 0pt, paw(3pt, fill: p.ink)) #it.attribution])
  }
})

// 脚注の区切り線
#let footnote-separator = box(width: 40%, {
  box(baseline: -1pt, sparkle(2.5pt, fill: p.ink))
  h(3pt)
  box(width: 1fr, line(length: 100%, stroke: (paint: p.ink, thickness: 0.5pt, dash: "loosely-dotted")))
})

// ノンブル（ページ番号）：外側に、猫耳つきの丸
#let folio(n) = {
  let num = box(width: 18pt, height: 18pt, {
    place(dx: 2pt, dy: -3pt, polygon(fill: p.ink, (0pt, 6pt), (2pt, 0pt), (7pt, 4pt)))
    place(dx: 16pt, dy: -3pt, polygon(fill: p.ink, (0pt, 6pt), (-2pt, 0pt), (-7pt, 4pt)))
    place(circle(radius: 9pt, fill: p.ink))
    place(center + horizon, text(size: 8pt, weight: "bold", fill: p.on-ink, str(n)))
  })
  let line-part = box(width: 30%, line(length: 100%, stroke: (paint: p.ink, thickness: 0.6pt, dash: "loosely-dotted")))
  let petal-part = box(baseline: -3pt, petal(3pt, fill: p.sakura, stroke: 0.5pt + p.ink, angle: 25deg))
  if calc.odd(n) {
    align(right + horizon, [#line-part #h(3pt) #petal-part #h(3pt) #num])
  } else {
    align(left + horizon, [#num #h(3pt) #petal-part #h(3pt) #line-part])
  }
}

// 柱（ヘッダー）：外側に本のタイトル
#let running-head(title) = context {
  let n = here().page()
  if n <= 1 { return }
  let head = text(size: 7pt, weight: "bold", tracking: 1.5pt, fill: p.ink, title)
  let moon = box(baseline: -1pt, crescent(3pt, fill: p.gold, bg: p.paper))
  let rule = box(width: 1fr, line(length: 100%, stroke: (paint: p.ink, thickness: 0.4pt, dash: "loosely-dotted")))
  if calc.odd(n) { [#rule #h(4pt) #moon #h(2pt) #head] } else { [#head #h(2pt) #moon #h(4pt) #rule] }
}

// 囲み（はじめに・奥付など）：二重枠（実線＋点線）と四隅の飾り
#let frame(body, title: none, width: 100%) = block(width: width, breakable: false,
  stroke: 1pt + p.ink, radius: 5pt, inset: 4pt, {
  place(top + left, dx: -12pt, dy: -12pt, sakura(8pt, fill: p.sakura, stroke: 0.6pt + p.ink))
  place(top + right, dx: 9pt, dy: -9pt, sparkle(5pt, fill: p.gold))
  place(bottom + right, dx: 9pt, dy: 9pt, paw(5pt, fill: p.ink))
  place(bottom + left, dx: -8pt, dy: 8pt, star(4pt, fill: p.ink))
  if title != none {
    place(top + center, dy: -14pt, box(fill: p.paper, inset: (x: 8pt, y: 2pt),
      text(size: 13pt, weight: "bold", tracking: 2pt)[#box(baseline: -2pt, sparkle(3pt, fill: p.ink)) #title #box(baseline: -2pt, sparkle(3pt, fill: p.ink))]))
  }
  block(width: 100%, radius: 3pt, stroke: (paint: p.ink, thickness: 0.4pt, dash: "densely-dotted"),
    inset: (x: 12pt, top: if title != none { 16pt } else { 10pt }, bottom: 10pt), body)
})

// ---------- まとめて適用 ----------
//   #show: theme.apply
#let apply(title: "みあっとろぐ！", body) = {
  set page(
    fill: p.paper,
    header: running-head(title),
    footer: context folio(here().page()),
  )
  set text(fill: p.ink)

  // cat-tilt() の指定はその見出し1つだけに効かせ、使ったら戻す
  show heading.where(level: 1): it => if it.body == [目次] { it } else { chapter-heading(it.body); _cat-tilt-state.update(none) }
  show heading.where(level: 2): it => section-heading(it.body)
  show heading.where(level: 3): it => subsection-heading(it.body)
  show heading: it => if it.level >= 4 { minor-heading(it.body) } else { it }

  show quote.where(block: true): quote-card

  set list(marker: (
    box(baseline: -0.5pt, sakura(3.2pt, fill: p.sakura, stroke: 0.4pt + p.ink)),
    box(baseline: -0.5pt, paw(2.8pt, fill: p.ink)),
    box(baseline: -0.5pt, sparkle(2.8pt, fill: p.ink)),
  ))
  set enum(numbering: n => box(inset: (x: 2pt), text(weight: "bold", fill: p.ink)[#n.]))

  // 表：細い枠、1列目（項目名）に薄い地色
  set table(
    stroke: (x, y) => (
      top: if y == 0 { 1pt + p.ink } else { 0.4pt + p.ink.lighten(40%) },
      left: none, right: none,
    ),
    fill: (x, y) => if x == 0 { tint(p.sakura, amount: 55%) } else { p.card },
    inset: (x: 6pt, y: 4pt),
  )
  show table.cell.where(x: 0): set text(weight: "bold")
  // 最下段の線は表全体を囲む block で引く（stroke 関数では最終行が分からないため）
  // stroke: none を明示した表（奥付など）には引かない
  show table: it => block(above: 0.8em, below: 0.8em, stroke: if it.stroke == none { none } else { (bottom: 1pt + p.ink) }, it)

  set footnote.entry(separator: footnote-separator)
  show link: it => if type(it.dest) == str {
    underline(stroke: (paint: p.ink.lighten(40%), thickness: 0.4pt, dash: "densely-dotted"), offset: 2pt, it)
  } else { it }

  body
}
