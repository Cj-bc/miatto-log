#import "data/fonts.typ"
#import "data/people.typ"

#let page-side() = if calc.odd(counter(page).at(here()).first()) { right } else { left }

#set page(
  // TODO paper: "a5",
  flipped: false,
  binding: left,
  // TODO margin,
  columns: 1,
  numbering: "1",
  footer: context { align(page-side())[#counter(page).at(here()).first()] }
)

#show heading.where(level: 1): it => {
  if it.body == [目次] {
    text()[#it.body]
  } else {
    context {
      let (side, with-pad)  = if calc.odd(counter(page).at(here()).first()) {
          (side: right, with-pad: (content) => [#content#h(10pt)])
        } else {
          (side: left, with-pad: (content) => [#h(10pt)#content])
        }

      let stroke = (:)
      stroke.insert(if side == right {"right"} else {"left"}, (thickness: 10pt, paint: black, cap: "butt"))
      block.with(stroke: stroke)(
        width: 100%,
        inset: 5pt,
      )[
        #align(side)[
          #with-pad(it.body)
        ]
      ]
    }
  }
}


#set par(first-line-indent: (amount: 1.0em, all: true))
#set quote(block: true)

#set text(font: fonts.mobo.name, lang: "ja")

#show quote: it => block(width: 100%
                        , stroke: (left: (thickness: 0.2em, paint: black))
                        , inset: (top: 0.5em, bottom: 0.5em, left: 1em))[
  #set text(fill: luma(100))
  #set par(first-line-indent: 0pt)
  #it.body
  #align(right)[#if it.attribution != none [#it.attribution]]
]

#show regex("\<people\..+?\>"): it => people.resolve(it.text)

#align(center + horizon)[
はじめに

この度は「みあっとろぐ！」を手に取っていただきありがとうございます。本誌は、1黒猫（リスナー）による非公式の活動記録本です。情報の抜け・漏れがあったりする可能性があります。ご了承ください。

v1.x.xを超えるまでの間の版はプレリリース版となります。お気づきの点がございましたら、ご連絡ください（後述）。
]

#for page in (
  "pages/01-introduction.typ",
  "pages/world-of-yozakura.typ",
  "pages/02-timeline.typ",
  "pages/03-clothes.typ",
  "pages/04-events.typ",
  "pages/singings.typ"
  ) [

  #pagebreak()
  #include page
]

#pagebreak()

= あとがき

不備・テキストの乱れ・事実との相違・抜け・漏れその他問題を発見した場合、以下のいずれかの方法でご連絡ください。

- github issue: https://github.com/Cj-cb/miatto-log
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
  #place(top + left,dx: -20pt,dy: -30pt,rect(fill: white, width:130%))
  #text(
    size: 12pt, // フォントサイズ
    lang: "jp", // 言語
  )[みあっとろぐ! vol. 0.1]
  #line(length: 38em, stroke: 1pt) // 罫線
  #table(
    columns: (6em, auto),
    stroke: none,
    table.cell(colspan: 2)[2026年12月27日 初版発行],
  [], [],
  [発行者], [いちくろ編纂室],
  [著者], [Cj.BC_SD],
  [連絡先], [𝕏(旧Twitter): \@cj_bc_sd, email: cj.bc-sd\@outlook.jp],
  [印刷会社], [TODO],
  )
  #line(length: 38em, stroke: 1pt) // 罫線
]

#display_colophon();
