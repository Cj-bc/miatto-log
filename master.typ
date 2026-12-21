#import "data/fonts.typ"
#import "data/people.typ"

#import "theme.typ"
#import "sources.typ": link-marks

#set page(
  paper: "jis-b5",
  flipped: false,
  binding: left,
  margin: (
    top: 20mm,
    bottom: 25mm,
    inside: 15mm,
    outside: 25mm,
  ),
  columns: 1,
  numbering: "1",
)

#set par(first-line-indent: (amount: 1.0em, all: true))
#set quote(block: true)

#set text(font: fonts.mobo.name, lang: "ja")

// 見出し・引用・表・ノンブルなどの装飾（フルカラー／一色刷りは theme.typ を参照）
#show: theme.apply
// 本文中のリンクに通し番号を付け、巻末の「参考リンク」に載せる
#show: link-marks

#show regex("\<"+people.TAG+".+?\>"): it => people.resolve(it.text)

#align(center + horizon, theme.frame(title: [はじめに], width: 85%)[
  #set par(first-line-indent: 0pt)
  この度は「みあっとろぐ！」を手に取っていただきありがとうございます。本誌は、1黒猫（リスナー）による非公式の活動記録本です。情報の抜け・漏れがあったりする可能性があります。ご了承ください。

  v1.x.xを超えるまでの間の版はプレリリース版となります。お気づきの点がございましたら、ご連絡ください（後述）。

  尚、各種人名は敬称略で書かせていただきます。
])

#for page in (
  "pages/01-introduction.typ",
  "pages/world-of-yozakura.typ",
  "pages/02-timeline.typ",
  "pages/03-clothes.typ",
  "pages/04-events.typ",
  "pages/singings.typ",
  "pages/sources.typ",
  ) [

  #pagebreak()
  #include page
]

#pagebreak()

= あとがき

不備・テキストの乱れ・事実との相違・抜け・漏れその他問題を発見した場合、以下のいずれかの方法でご連絡ください。

- github issue: https://github.com/Cj-bc/miatto-log
- Twitter(現X): 
- bluesky:
- misskey
- email: 
- discord:

#pagebreak()

//--------------------
// 奥付表示
//--------------------
#let display_colophon() = [
  #place(top + left,dx: -20pt,dy: -30pt,rect(fill: theme.p.paper, width:130%))
  #text(
    size: 12pt, // フォントサイズ
    lang: "jp", // 言語
  )[#box(baseline: 2pt, theme.sitting-cat(22pt, fill: theme.p.ink, eye: theme.p.cat-eye, hat: theme.witch-hat(12pt, fill: theme.p.ink, band: theme.p.hat-band))) #h(4pt) #text(font: theme.title-font)[みあっとろぐ！] vol. 0.1 #box(baseline: -6pt, theme.crescent(4pt, fill: theme.p.gold, bg: theme.p.paper))]
  #line(length: 38em, stroke: 1pt + theme.p.ink) // 罫線
  #table(
    columns: (6em, auto),
    stroke: none,
    fill: none,
    table.cell(colspan: 2)[2026年12月27日 初版発行],
  [], [],
  [発行者], [いちくろ編纂室],
  [著者], [Cj.BC_SD],
  [連絡先], [𝕏(旧Twitter): \@cj_bc_sd, email: cj.bc-sd\@outlook.jp],
  [印刷会社], [TODO],
  )
  #line(length: 38em, stroke: 1pt + theme.p.ink) // 罫線
]

#display_colophon();
