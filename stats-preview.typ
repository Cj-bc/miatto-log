// 統計ページ（pages/stats.typ）だけを master.typ と同じ体裁で組むプレビュー用
#import "data/fonts.typ"
#import "theme.typ"

#set page(paper: "jis-b5", binding: left,
  margin: (top: 20mm, bottom: 25mm, inside: 15mm, outside: 25mm), numbering: "1")
#set par(first-line-indent: (amount: 1.0em, all: true))
#set text(font: fonts.mobo.name, lang: "ja")
#show: theme.apply

#include "pages/stats.typ"
