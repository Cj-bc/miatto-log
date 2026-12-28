// みあっとろぐ！ スペース用のポップ（A4 縦・1枚）
//
//   typst compile --font-path assets/fonts pop.typ                       # 価格は手書き用の空欄
//   typst compile --font-path assets/fonts --input price=500 pop.typ     # 価格を印刷する（数字は例）
//
// タイトル・副題・発行元・色・魔法陣は表紙（cover.typ）のものをそのまま使う。
// 家庭用プリンターやコンビニの印刷で端が欠けてもいいように、文字と枠は紙の端から 10mm 以上離し、塗り足しは付けない。

#import "data/fonts.typ"
#import "theme.typ": title-font
#import "packages/timeline/src/motifs.typ": *
#import "cover.typ": at, bg, c, emblem-color, emblem-path, frame-color, publisher, subtitle, text-color, title, title-color, volume

// ---------- 設定 ----------

#let W = 210mm
#let H = 297mm
#let margin = 10mm        // 紙の端から枠・文字までの距離
#let band-top = 212mm     // 下のピンクの帯が始まる高さ
#let emblem-size = 112mm  // 魔法陣の直径

// 頒布価格（円）。none なら手書き用の空欄にする
#let price = sys.inputs.at("price", default: none)

// ---------- 文言 ----------

#let badge = [新刊] // none なら出さない
#let period = [活動期間 #h(0.6em) 2019.1.1 #h(0.3em) ― #h(0.3em) 2024.5.31]
#let contents-title = [この本にのっていること]
// 本文の章
#let contents = ([プロフィール], [タイムライン], [夜桜みあの世界], [衣装], [参加していたイベント], [おうた])
#let format = [B5判]

// ---------- ここから下はレイアウト ----------

#set page(width: W, height: H, margin: 0pt, fill: bg)
#set text(font: fonts.mobo.name, lang: "ja", top-edge: "cap-height", bottom-edge: "baseline")
#set par(first-line-indent: 0pt, spacing: 0pt)

#let centered(y, body) = at(0mm, y, block(width: W, align(center, body)))

// 上：魔法陣・副題・タイトル
#at(margin, margin, notched-frame(W - 2 * margin, band-top - 2 * margin, r: 9mm, paint: frame-color, thickness: 1.2pt))
#at((W - emblem-size) / 2, 16mm, image(
  bytes(read(emblem-path).replace("#e0489d", emblem-color.to-hex())),
  format: "svg", width: emblem-size, height: emblem-size, fit: "contain",
))
// 漢字とかなの境目で字間が詰まらないよう、script を固定する（cover.typ と同じ）
#centered(138mm, text(size: 30pt, weight: "bold", fill: text-color, tracking: 3pt, script: "hani", subtitle))
// 「！」の右の余白のぶん左に寄って見えるので、右へずらす
#centered(157mm, move(dx: 3mm, text(font: title-font, size: 72pt, fill: title-color, tracking: 2pt, title)))
#centered(188mm, text(size: 15pt, fill: text-color, tracking: 1.5pt, period))

#if badge != none {
  let r = 15mm
  at(W - margin - 2 * r - 7mm, margin + 8mm, box(width: 2 * r, height: 2 * r, {
    place(circle(radius: r, fill: c.hair))
    place(center + horizon, text(size: 27pt, weight: "bold", fill: bg, badge))
  }))
}

// 下：内容と価格
#at(0mm, band-top, rect(width: W, height: H - band-top, fill: c.pink))
#let left-x = margin + 6mm
#at(left-x, band-top + 12mm, text(size: 15pt, weight: "bold", fill: bg, contents-title))
#at(left-x, band-top + 24mm, grid(
  columns: (5.5mm, auto), column-gutter: 2.5mm, row-gutter: 4mm, align: horizon,
  ..contents.map(item => (sparkle(2.4mm, fill: bg), text(size: 17pt, weight: "bold", fill: bg, item))).flatten(),
))

#let card = (x: 114mm, y: band-top + 12mm, w: W - 114mm - margin - 6mm, h: 47mm)
#at(card.x, card.y, rect(width: card.w, height: card.h, radius: 3mm, fill: white))
#at(card.x + 6mm, card.y + 7mm, text(size: 15pt, weight: "bold", fill: bg, [頒布価格]))
#at(card.x, card.y, block(width: card.w, height: card.h, inset: (x: 6mm, bottom: 8mm), align(right + bottom, {
  if price != none { text(size: 62pt, weight: "bold", fill: bg, price); h(2mm) }
  text(size: 24pt, weight: "bold", fill: bg, [円])
})))
#at(card.x, card.y + card.h + 7mm, block(width: card.w, align(right,
  text(size: 12pt, fill: bg, weight: "bold", [#format #h(0.6em) #volume #h(0.6em) #publisher]))))
