// みあっとろぐ！全体のテーマ。02-timeline（packages/timeline）と同じ
// 魔法 × 桜 × 黒猫 のモチーフ・配色を、見出しや表・引用などにも使う。
//
// 刷り方はコンパイル時に切り替える:
//   typst compile --font-path assets/fonts master.typ                       # フルカラー
//   typst compile --font-path assets/fonts --input print=mono master.typ    # 一色刷り（スミ）
//   typst compile ... --input print=mono --input ink=#26244f master.typ     # 一色刷り（特色）
//   typst compile ... --input layout=web master.typ                         # Web 版（塗り足しなし）
//
// 一色刷りでは全色が ink の濃淡になる。色だけに頼らず、形（アイコン・模様）でも
// 区別できるようにしてあるので、どちらでも読める。

#import "data/fonts.typ"
#import "packages/timeline/lib.typ": default-palette, mono-palette, mia-palette
#import "packages/timeline/src/motifs.typ": *
#import "packages/qrcode/lib.typ": qrcode, qrcode-themed

// フルカラーの配色。"mia"（みあちゃんカラー：髪・服・目の色）か "default"（濃紺）
#let color-scheme = "mia"
#assert(color-scheme in ("default", "mia"), message: "theme: color-scheme は default か mia です: " + repr(color-scheme))

// 本のタイトル（みあっとろぐ！）に使うフォント
#let title-font = fonts.jkgothic.name

#let mode = sys.inputs.at("print", default: "color")
#assert(mode in ("color", "mono"), message: "theme: --input print は color か mono です: " + repr(mode))
#let is-mono = mode == "mono"

#let palette = if is-mono {
  let ink = sys.inputs.at("ink", default: none)
  mono-palette(ink: if ink == none { luma(0) } else { rgb(ink) })
} else {
  if color-scheme == "mia" { mia-palette } else { default-palette }
}
#let p = palette

// 印刷用（print）か、画面で読む Web 版（web）か。Web 版には塗り足しを付けない
#let layout-mode = sys.inputs.at("layout", default: "print")
#assert(layout-mode in ("print", "web"), message: "theme: --input layout は print か web です: " + repr(layout-mode))
#let is-web = layout-mode == "web"
// 塗り足し（四辺）
#let bleed = if is-web { 0mm } else { 5mm }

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
//   飾りの大きさ・余白はすべて文字サイズ（chapter-size）から決める。
//   文字サイズだけ変えても、帯・魔法陣・猫・飾りのつり合いが崩れないようにするため。
#let chapter-size = 25pt
#let chapter-heading(body) = context {
  let side = outer-side()
  let fs = chapter-size
  let pad-y = fs * 0.3
  // 帯の高さ（文字の高さ＋上下の余白）とそろえた魔法陣
  let mark-size = fs + 2 * pad-y
  // 帯は文字のベースラインで並ぶので、魔法陣も同じだけ下げて上下中央をそろえる
  let mark = box(width: mark-size, height: mark-size, baseline: pad-y, {
    place(magic-circle(mark-size / 2, ink: p.ink, bg: p.paper))
    place(dx: mark-size * 0.3, dy: mark-size * 0.3, sakura(mark-size * 0.2, fill: p.sakura, stroke: 0.7pt + p.ink))
  })
  let band = box(fill: p.ink, radius: fs * 0.18, inset: (x: fs * 0.64, y: pad-y), {
    // 帯の内側の端に、黒猫が座ってしっぽを垂らす。猫は帯の上に乗るだけなので、
    // 帯の中に余白は足さない（左右の余白は揃ったまま）。奇数ページは左右反転
    let tilt = _cat-tilt-state.get()
    if tilt == none { tilt = _pick-tilt(body, cat-tilts) }
    // 反転した猫では回転も逆向きになるので、見た目の向きを揃えるため符号を反転する
    let cat-h = fs * 1.4
    let cat = sitting-cat(cat-h, fill: p.ink, eye: p.cat-eye, tilt: if side == right { -tilt } else { tilt })
    let cat-dy = -cat-h * 0.96
    if side == right {
      place(top + left, dx: -cat-h * 0.07, dy: cat-dy, scale(x: -100%, cat))
    } else {
      place(top + right, dx: cat-h * 0.07, dy: cat-dy, cat)
    }
    // 外側の角にきらめき
    place(top + if side == right { right } else { left }, dx: if side == right { fs * 0.3 } else { -fs * 0.3 }, dy: -fs * 0.4,
      sparkle(fs * 0.22, fill: p.gold))
    // 本文の字下げ（first-line-indent）が帯の中に効かないようにする
    set par(first-line-indent: 0pt)
    text(size: fs, weight: "bold", tracking: fs * 0.12, fill: p.on-ink, top-edge: "cap-height", bottom-edge: "baseline", body)
  })
  let trail = box(width: 1fr, height: 10pt, {
    place(horizon, line(length: 100%, stroke: (paint: p.ink, thickness: 1pt, dash: "loosely-dotted")))
  })
  let d = fs / 25pt // 飾りの倍率
  let deco = (
    box(baseline: -9pt * d, crescent(6.5pt * d, fill: p.gold, bg: p.paper)),
    h(1pt * d),
    box(baseline: 0pt, sparkle(4.5pt * d, fill: p.ink)),
    h(1pt * d),
    box(baseline: -6pt * d, petal(5pt * d, fill: p.sakura, stroke: 0.6pt + p.ink, angle: 25deg)),
  )
  let gap = h(fs * 0.3)
  let items = (mark, gap, band, gap, ..deco, h(fs * 0.2), trail)
  // 上は猫の頭が柱にぶつからない分、下は本文と章見出しの格の差が出る分だけ空ける
  block(width: 100%, above: 4pt, below: fs * 0.72, sticky: true, inset: (top: fs * 0.36),
    align(horizon, if side == right { items.rev().join() } else { items.join() }))
}

// 節見出し：桜アイコン ＋ 蛍光ペン風の帯 ＋ 点線
//   highlight は、フォントが切り替わるごとに「帯→文字」の順で描くので、左右にはみ出させた帯が
//   直前の文字に重なり、文字の右下が欠けて見える。そこで1行に収まる見出しでは、
//   全体で1枚の帯を先に敷いてから文字を描く。
//   折り返す長い見出しだけは highlight を使い、はみ出しをなくして重なりを防ぐ。
#let section-size = 14.5pt
#let section-heading(body) = block(width: 100%, above: 1.6em, below: 0.8em, sticky: true, layout(area => {
  let fs = section-size
  let band-fill = tint(p.sakura, amount: 35%)
  let (over, under, extent) = (0.35 * fs, 0.15 * fs, 2pt) // 帯の、ベースラインから上・下と、左右のはみ出し
  let (icon-gap, line-gap) = (5pt, 6pt)
  let icon = box(baseline: 1pt, sakura(5.5pt, fill: p.sakura, stroke: 0.6pt + p.ink))
  let title = text(size: fs, weight: "bold", tracking: 0.5pt, bottom-edge: "baseline", body)
  let w = measure({ set par(first-line-indent: 0pt); title }).width

  icon
  h(icon-gap)
  if measure(icon).width + icon-gap + w + line-gap <= area.width {
    box({
      // 本文の字下げ（first-line-indent）が box の中に効かないようにする
      set par(first-line-indent: 0pt)
      place(bottom + left, dx: -extent, dy: under, rect(width: w + 2 * extent, height: over + under, fill: band-fill))
      title
    })
  } else {
    highlight(fill: band-fill, top-edge: over, bottom-edge: -under, extent: 0pt, title)
  }
  h(line-gap)
  box(width: 1fr, line(length: 100%, stroke: (paint: p.ink, thickness: 0.6pt, dash: "loosely-dotted")))
}))

// 小見出し：肉球アイコン
#let subsection-heading(body) = block(above: 1.7em, below: 0.9em, sticky: true, {
  box(baseline: 0pt, paw(4.5pt, fill: p.ink))
  h(5pt)
  text(size: 12.5pt, weight: "bold", body)
  h(4pt)
  box(baseline: -4pt, sparkle(2.5pt, fill: p.gold))
})

// それより下：きらめき
#let minor-heading(body) = block(above: 1.7em, below: 0.8em, sticky: true, {
  box(baseline: -1pt, sparkle(3.5pt, fill: p.ink))
  h(4pt)
  text(size: 11.5pt, weight: "bold", body)
})

// 引用：角丸カード ＋ 大きな引用符
#let quote-card(it) = block(width: 100%, breakable: true, above: 1em, below: 1em,
  fill: tint(p.lavender, amount: 70%), stroke: (left: 2.5pt + p.ink, rest: 0.6pt + p.ink), radius: (right: 4pt),
  // 上の余白は引用符と1行目が近づきすぎないよう広めにとる
  inset: (top: 20pt, bottom: 9pt, left: 16pt, right: 12pt), {
  place(top + left, dx: -11pt, dy: -18pt, text(size: 22pt, weight: "bold", fill: p.ink, "“"))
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

// 柱（ヘッダー）：外側に、偶数ページは本のタイトル、奇数ページはそのページの章名
#let running-head(title) = context {
  let n = here().page()
  if n <= 1 { return }
  // このページまでに始まった最後の章（ページの途中で始まる章も含む）
  let chapter = query(heading.where(level: 1)).filter(h => h.location().page() <= n).at(-1, default: none)
  let head = if calc.odd(n) and chapter != none {
    text(size: 8pt, weight: "bold", tracking: 0.5pt, fill: p.ink, chapter.body)
  } else {
    text(font: title-font, size: 7.5pt, tracking: 1.5pt, fill: p.ink, title)
  }
  let moon = box(baseline: -1pt, crescent(3pt, fill: p.gold, bg: p.paper))
  let rule = box(width: 1fr, line(length: 100%, stroke: (paint: p.ink, thickness: 0.4pt, dash: "loosely-dotted")))
  if calc.odd(n) { [#rule #h(4pt) #moon #h(2pt) #head] } else { [#head #h(2pt) #moon #h(4pt) #rule] }
}

// 本扉：ファンマークとタイトル。柱とノンブルは付けない（ページ番号には数える）。
//   左右の余白を揃えて、紙の中央に置く
#let title-page(title: "みあっとろぐ！", subtitle: none, volume: none, publisher: none) = page(header: none, footer: none, margin: (x: 20mm), {
  set align(center)
  set par(first-line-indent: 0pt)
  v(1fr)
  fanmark(27mm, fill: p.sakura, paw-fill: p.ink)
  v(20mm)
  text(size: 10pt, weight: "bold", tracking: 2.5pt, script: "hani", subtitle)
  v(3mm)
  text(font: title-font, size: 36pt, tracking: 2pt, title)
  v(2mm)
  text(size: 10.5pt, tracking: 2pt, volume)
  v(1.4fr)
  text(size: 9pt, tracking: 1pt, publisher)
})

// 目次：章（太字・桜つき）と節。PDF では各項目からそのページに飛べる
#let toc() = {
  show outline.entry: it => {
    let chapter = it.level == 1
    let fill = box(width: 1fr, line(length: 100%, stroke: (paint: p.ink.lighten(40%), thickness: 0.5pt, dash: "loosely-dotted")))
    let icon = if chapter { box(baseline: 1pt, sakura(5pt, fill: p.sakura, stroke: 0.6pt + p.ink)) + h(5pt) }
    block(width: 100%, above: if chapter { 1.3em } else { 0.65em }, below: 0pt, sticky: chapter,
      inset: (left: if chapter { 0pt } else { 15pt }), {
      set par(first-line-indent: 0pt)
      set text(size: if chapter { 12pt } else { 10pt }, weight: if chapter { "bold" } else { "regular" })
      link(it.element.location(), [#icon#it.element.body #h(5pt) #fill #h(5pt) #it.page()])
    })
  }
  outline(title: [目次], depth: 2)
}

// 絵文字は、配色に合わせて描いた図形に置き換える。
//   絵文字のままだと、一色刷りでもカラーで刷られ、絵文字フォントのない環境（nix build）では消えてしまうため。
//   図形を用意していない絵文字は、きらめきで代用する
#let _crown = box(width: 1em, height: 0.8em, {
  let fill = if is-mono { p.ink } else { p.gold }
  place(polygon(fill: fill, stroke: 0.5pt + p.ink, (0.05em, 0.1em), (0.28em, 0.4em), (0.5em, 0em), (0.72em, 0.4em), (0.95em, 0.1em), (0.85em, 0.65em), (0.15em, 0.65em)))
  place(dx: 0.15em, dy: 0.7em, rect(width: 0.7em, height: 0.1em, fill: p.ink))
})
#let _cake = box(width: 1em, height: 0.85em, {
  place(dx: 0.4em, circle(radius: 0.1em, fill: p.ink))
  place(dx: 0.08em, dy: 0.24em, rect(width: 0.84em, height: 0.59em, radius: 0.06em, fill: p.sakura, stroke: 0.6pt + p.ink))
  place(dx: 0.08em, dy: 0.48em, rect(width: 0.84em, height: 0.12em, fill: p.ink))
})
#let emoji-icon(ch) = {
  let icons = (
    "🌸": box(baseline: 0.1em, sakura(0.48em, fill: p.sakura, stroke: 0.6pt + p.ink)),
    "🐾": box(baseline: 0.1em, paw(0.45em, fill: p.ink)),
    "👑": _crown,
    "🍰": _cake,
  )
  h(0.1em, weak: true) + icons.at(ch, default: box(sparkle(0.4em, fill: p.ink))) + h(0.1em, weak: true)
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

// QR コード。style: "themed"（丸ドット＋桜。配色はテーマに合わせる）か "plain"（四角いモジュール）
//   plain はフルカラーでは黒、一色刷りでは刷り色（ink）で描く。
//   残りの引数（logo・quiet-zone・ecl など）は packages/qrcode の関数にそのまま渡す
#let qr(data, size: 48pt, style: "themed", ..args) = {
  assert(style in ("themed", "plain"), message: "theme: qr の style は themed か plain です: " + repr(style))
  if style == "themed" {
    qrcode-themed(data, size: size, palette: p, ..args)
  } else {
    qrcode(data, size: size, dark: if is-mono { p.ink } else { black }, light: p.paper, ..args)
  }
}

// 外部へのリンクに引く下線
#let link-underline = underline.with(stroke: (paint: p.ink.lighten(40%), thickness: 0.4pt, dash: "densely-dotted"), offset: 2pt)

// 凡例：左に目印の見本、右に説明。rows は (見本, 説明) の並び
#let legend(..rows) = {
  set par(first-line-indent: 0pt)
  grid(columns: (auto, 1fr), column-gutter: 0pt, inset: (x, y) => (left: if x == 0 { 0pt } else { 12pt }, y: 7pt),
    align: (center + horizon, left + horizon),
    stroke: (x, y) => if y > 0 { (top: (paint: p.ink.lighten(40%), thickness: 0.4pt, dash: "densely-dotted")) },
    ..rows.pos().flatten())
}

// 黒猫のひとこと：薄い地色の囲みに、黒猫と見出しつきの短い注記
#let cat-note(title, body) = block(width: 100%, breakable: false, fill: tint(p.lavender, amount: 70%), radius: 4pt, inset: 9pt, {
  set par(first-line-indent: 0pt)
  grid(columns: (auto, 1fr), column-gutter: 9pt, align: horizon,
    sitting-cat(26pt, fill: p.ink, eye: p.cat-eye),
    [#text(weight: "bold", title) \ #body])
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
  show heading.where(level: 1): it => { chapter-heading(it.body); _cat-tilt-state.update(none) }
  // 見出しが折り返すときは、本文より行間を詰める
  show heading: set par(leading: 0.6em)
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
  show table: set par(leading: 0.65em)
  // 最下段の線は表全体を囲む block で引く（stroke 関数では最終行が分からないため）
  // stroke: none を明示した表（奥付など）には引かない
  // 小さな表はページをまたがせない。見出し行（table.header）のある長い表だけ、行の間で分ける
  show table: it => block(breakable: it.children.any(c => c.func() == table.header), above: 0.8em, below: 0.8em, stroke: if it.stroke == none { none } else { (bottom: 1pt + p.ink) }, it)

  set footnote.entry(separator: footnote-separator)
  show footnote.entry: set par(leading: 0.65em)
  // 脚注番号が行頭に落ちないように、直前の文字とつなぐ（U+2060 WORD JOINER）
  show footnote: it => sym.wj + it

  // ソースの改行は空白になる。句読点の後ろの空白は余計なので取り除く
  show regex("[。、] +"): it => it.text.first()
  show regex("\p{Emoji_Presentation}"): it => emoji-icon(it.text)
  // MOBO の上付き数字（OpenType の sups）は 0・5〜9 のグリフが空で、脚注番号が表示されない。
  // 上付き（脚注番号）は Source Sans 3 の上付き数字で描く
  show super: set text(font: fonts.sourcesans.name)
  // MOBO の太字は è・é などのグリフが空なので、アクセント付きの欧文字（À〜ɏ。× と ÷ は除く）は
  // Source Sans 3 で描く。字形が空でも文字自体はあるため、Typst のフォールバックは効かない
  show "Lumière voilée": text(font: fonts.sourcesans.name)[Lumière voilée]
  show heading.where(level: 1): it => {
    show "Lumière voilée": text(weight: "bold")[Lumière voilée]
    it
  }
  // 外部へのリンク（URL）は下線を引く（巻末の参考リンク一覧への記録と番号は sources.typ の link-marks）
  show link: it => if type(it.dest) == str {
    link-underline(it)
  } else { it }

  body
}
