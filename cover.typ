// みあっとろぐ！ 表紙・背表紙・裏表紙（1枚の見開き）
//
//   typst compile --font-path assets/fonts cover.typ
//
// 左から 裏表紙 | 背 | 表紙 の順に並ぶ。まわりに塗り足しが付く。
// 値はすべて下の「設定」「文言」で決める（コンパイル時の --input では変えない）。

#import "data/fonts.typ"
#import "theme.typ": title-font
#import "packages/timeline/lib.typ": mia-colors
#import "packages/timeline/src/motifs.typ": *

// ---------- 設定 ----------

// 仕上がりサイズ（JIS B5。本文の master.typ と揃える）と塗り足し（四辺）
#let W = 182mm
#let H = 257mm
#let bleed = 5mm
// 背幅。ページ数と紙の厚さで決まるので、印刷所の計算に合わせて書き換える（今は仮）
#let spine = 1.9mm

// 仕上がり線・背の折り位置の破線を描くか（位置を確かめるときだけ true にする。
//   false でも、仕上がり線と塗り足しは PDF の TrimBox・BleedBox に入る）
#let guides = false

// 表紙の魔法陣の画像。none なら仮の魔法陣を描く。
//   公式の魔法陣に差し替えるときは、画像を assets/ に置いてパスを書く。例: "assets/magic-circle.svg"
#let emblem-path = "assets/mahoujin.svg"
// 表紙の魔法陣の大きさ（直径）
#let emblem-size = 104mm
// 魔法陣の線の色（SVG の線の色をこの色に置き換える）。地色の上で沈まない明るさにする
#let emblem-color = rgb("#f583c3")

// 外枠（角のえぐれた細い枠）
#let frame-thickness = 0.9pt // 線の太さ
#let frame-inset = 10mm      // 仕上がり線から枠までの距離
#let frame-corner = 8.5mm     // 角のえぐれの半径

// 色（みあちゃんカラー）
#let c = mia-colors
#let bg = c.brown                  // 地の色（服の茶色）
#let frame-color = c.pink          // 外枠
#let title-color = c.pink          // タイトル
#let text-color = c.hair           // 副題・本文（髪の色）
#let paw-on-pink = rgb("#444444")  // ファンマークの肉球
#let trail-color = rgb("#756866")  // 地に残る足あと

// ---------- 文言 ----------

#let title = "みあっとろぐ！"
#let subtitle = [夜桜みあ 非公式活動記録本]
#let volume = [vol. 0.1]
#let publisher = "いちくろ編纂室"

// 裏表紙
#let back-catch = [セリーシア王国からの、ちいさな記録。]
#let back-body = [
  セリーシア王国立魔法学校に通っていた魔法使い見習いの女の子、夜桜みあ。魔法学校の課題として配信活動をしていた彼女の歩みを、1黒猫（リスナー）がまとめました。
]
#let back-contents = [夜桜みあ／夜桜みあの世界／いままでのイベント／衣装／おうた]

// 仮の魔法陣の外周に入れる文字（フローレの詠唱）
#let incantation = "時の光の導きよ・星の雫の瞬きよ・舞う花びらに夢をのせ・桜咲きほこれ・Flore!・"

// ---------- ここから下はレイアウト ----------

// 座標はすべて仕上がり線の左上から測る（塗り足しは page の bleed が外側に足す）
#let bx = 0mm       // 裏表紙の左端
#let sx = W         // 背の左端
#let fx = W + spine // 表紙の左端
#let TW = 2 * W + spine

#set page(width: TW, height: H, margin: 0pt, bleed: bleed, fill: bg)
#set text(font: fonts.mobo.name, lang: "ja")
#set par(first-line-indent: 0pt)

#let at(x, y, body) = place(top + left, dx: x, dy: y, body)

// 背の縦書き（1文字ずつ積む）。小書きの仮名は右上に寄せ、長音などは回す
#let tate(s, size: 10pt, fill: black, weight: "regular", font: none) = {
  set text(size: size, fill: fill, weight: weight)
  set text(font: font) if font != none
  stack(dir: ttb, spacing: 0.05em, ..s.clusters().map(ch => {
    let small = ch in ("っ", "ゃ", "ゅ", "ょ", "ぁ", "ぃ", "ぅ", "ぇ", "ぉ")
    let turn = ch in ("ー", "〜", "…")
    box(width: 1em, height: 1em, align(center + horizon,
      if small { move(dx: 0.12em, dy: -0.12em, ch) } else if turn { rotate(90deg, ch) } else { ch }))
  }))
}

// 円周に沿って文字を並べる
#let ring-text(s, r, size: 6pt, fill: black) = box(width: 2 * r, height: 2 * r, {
  let cs = s.clusters()
  for (i, ch) in cs.enumerate() {
    let a = -90deg + i * 360deg / cs.len()
    place(top + left, dx: r + r * calc.cos(a) - size / 2, dy: r + r * calc.sin(a) - size / 2,
      box(width: size, height: size, rotate(a + 90deg, align(center + horizon, text(size: size, fill: fill, weight: "bold", ch)))))
  }
})

// 仮の魔法陣（公式のものが入るまでの代わり）
#let placeholder-magic-circle(d, ink) = box(width: d, height: d, {
  let r = d / 2
  let ring = 3.6mm // 外周の文字の帯の幅
  place(circle(radius: r, stroke: 1.2pt + ink))
  place(dx: r * 0.04, dy: r * 0.04, circle(radius: r * 0.96, stroke: 0.4pt + ink))
  place(dx: r * 0.2, dy: r * 0.2, circle(radius: r * 0.8, stroke: 0.8pt + ink))
  place(dx: r * 0.23, dy: r * 0.23, circle(radius: r * 0.77, stroke: (paint: ink, thickness: 0.4pt, dash: "densely-dotted")))
  place(dx: r * 0.23, dy: r * 0.23, star(r * 0.77, fill: none, stroke: 0.6pt + ink))
  place(dx: r * 0.52, dy: r * 0.52, circle(radius: r * 0.48, stroke: 0.4pt + ink))
  place(dx: ring + r * 0.02, dy: ring + r * 0.02, ring-text(incantation, r * 0.98 - ring, size: 6.5pt, fill: ink))
  for i in range(5) {
    let a = -90deg + i * 72deg
    let (x, y) = (r + r * 0.8 * calc.cos(a), r + r * 0.8 * calc.sin(a))
    place(dx: x - 2.2mm, dy: y - 2.2mm, circle(radius: 2.2mm, fill: bg, stroke: 0.6pt + ink))
    place(dx: x - 1.4mm, dy: y - 1.4mm, sparkle(1.4mm, fill: ink))
  }
})

#let emblem = if emblem-path != none {
  let svg = read(emblem-path).replace("#e0489d", emblem-color.to-hex())
  image(bytes(svg), format: "svg", width: emblem-size, height: emblem-size, fit: "contain")
} else {
  placeholder-magic-circle(emblem-size, frame-color)
}

// ---------- 描画 ----------

// 外枠（裏表紙・表紙）
#for x0 in (bx, fx) {
  at(x0 + frame-inset, frame-inset,
    notched-frame(W - 2 * frame-inset, H - 2 * frame-inset, r: frame-corner, paint: frame-color, thickness: frame-thickness))
}

// 表紙：魔法陣・タイトル・発行元
#at(fx + (W - emblem-size) / 2, 29mm, emblem)
#at(fx + 18mm, 147mm, align(center, block(width: W - 36mm, {
  // 漢字とかなの境目（桜｜み）で tracking が抜けて字間が詰まるので、script を固定してひと続きに組む
  text(size: 10.5pt, fill: text-color, tracking: 3pt, weight: "bold", script: "hani", subtitle)
  v(4mm)
  text(font: title-font, size: 45pt, fill: title-color, tracking: 2pt, title)
  v(3mm)
  text(size: 12pt, fill: text-color, tracking: 2pt, volume)
})))
#at(fx, H - frame-inset - 17mm, align(center, block(width: W,
  text(size: 9pt, fill: text-color.transparentize(20%), tracking: 1pt, publisher))))

// 裏表紙：ファンマーク・紹介文・足あと
#at(bx + W / 2 - 11mm, 50mm, fanmark(11mm, fill: c.pink, paw-fill: paw-on-pink))
#at(bx + 30mm, 89mm, align(center, block(width: W - 60mm, {
  set text(size: 10pt, fill: text-color)
  set par(leading: 1.1em)
  text(size: 12pt, fill: c.pink, weight: "bold", back-catch)
  v(4mm)
  back-body
  v(5mm)
  text(size: 9pt, fill: c.sky, back-contents)
})))
#for i in range(5) {
  at(bx + 37mm + i * 27mm, H - 44mm + if calc.even(i) { 0mm } else { 6mm },
    rotate(90deg, paw(3.2mm, fill: trail-color)))
}

// 背：ファンマーク・タイトル・発行元
#at(sx + spine / 2 - 2mm, 12mm, fanmark(2mm, fill: c.pink, paw-fill: bg))
#at(sx + (spine - 9pt) / 2, 24mm, tate(title, size: 9pt, fill: title-color, font: title-font))
#at(sx + (spine - 6pt) / 2, H - 44mm, tate(publisher, size: 6pt, fill: text-color))

// 仕上がり線・背の折り位置
#if guides {
  let st = (paint: frame-color.transparentize(60%), thickness: 0.3pt, dash: "dashed")
  at(-bleed, 0pt, line(length: TW + 2 * bleed, stroke: st))
  at(-bleed, H, line(length: TW + 2 * bleed, stroke: st))
  for x in (bx, sx, fx, fx + W) { at(x, -bleed, line(length: H + 2 * bleed, angle: 90deg, stroke: st)) }
}
