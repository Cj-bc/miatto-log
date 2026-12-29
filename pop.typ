// みあっとろぐ！ スペース用のポップ（A4 縦・1枚）
//
//   typst compile --font-path assets/fonts pop.typ
//
// 机の上の本に隠れても読めるように、文字の情報は上に寄せ、魔法陣を下に置く。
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
#let band-height = 56mm   // 上のピンクの帯の高さ
#let emblem-size = 128mm  // 魔法陣の直径

// ---------- 文言 ----------

#let space = [N36a] // スペース番号。イベントごとに書き換える
#let badge = [新刊] // none なら出さない
#let period = [活動期間 #h(0.6em) 2019.1.1 #h(0.3em) ― #h(0.3em) 2024.5.31]
#let price-label = [頒布価格]
#let price = [無料]

// ---------- ここから下はレイアウト ----------

#set page(width: W, height: H, margin: 0pt, fill: bg)
#set text(font: fonts.mobo.name, lang: "ja", top-edge: "cap-height", bottom-edge: "baseline")
#set par(first-line-indent: 0pt, spacing: 0pt)

#let centered(y, body) = at(0mm, y, block(width: W, align(center, body)))

// 上の帯：スペース番号・サークル名・価格
#at(0mm, 0mm, rect(width: W, height: band-height, fill: c.pink))
#let inner = margin + 6mm // 帯の中の文字の左右の余白
#at(inner, 15mm, block(width: W - 2 * inner, height: 26mm, {
  set text(weight: "bold", fill: bg)
  place(left + horizon, text(size: 88pt, tracking: -1pt, top-edge: "bounds", bottom-edge: "bounds", space))
  place(top + right, block(width: 88mm, height: 100%, {
    place(top + left, text(size: 35pt, top-edge: "bounds", publisher))
    place(bottom + left, text(size: 22pt, [#price-label #h(0.3em) #price]))
    if badge != none {
      place(bottom + right, dy: 1.8mm, box(fill: bg, radius: 5.5mm, inset: (x: 4.5mm), height: 11mm,
        align(horizon, text(size: 20pt, fill: c.hair, badge))))
    }
  }))
}))

// 下：副題・タイトル・魔法陣
#at(margin, band-height + margin, notched-frame(W - 2 * margin, H - band-height - 2 * margin, r: 9mm, paint: frame-color, thickness: 1.2pt))
// 漢字とかなの境目で字間が詰まらないよう、script を固定する（cover.typ と同じ）
#centered(80mm, text(size: 30pt, weight: "bold", fill: text-color, tracking: 3pt, script: "hani", subtitle))
// 「！」の右の余白のぶん左に寄って見えるので、右へずらす
#centered(100mm, move(dx: 3mm, text(font: title-font, size: 72pt, fill: title-color, tracking: 2pt, title)))
#centered(132mm, text(size: 15pt, fill: text-color, tracking: 1.5pt, [#volume #h(1.2em) #period]))
#at((W - emblem-size) / 2, 148mm, image(
  bytes(read(emblem-path).replace("#e0489d", emblem-color.to-hex())),
  format: "svg", width: emblem-size, height: emblem-size, fit: "contain",
))
