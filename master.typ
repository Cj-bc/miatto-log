#import "data/fonts.typ"
#import "data/people.typ"

#import "theme.typ"
#import "version.typ": volume, commit
#import "sources.typ": link-marks, link-sample, src-sample
#import "lib.typ": account-card, shop-icon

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
  // 塗り足し（四辺）。margin は仕上がり線（JIS B5）から測る
  bleed: theme.bleed,
  columns: 1,
  numbering: "1",
)

// 行送りは文字サイズの約 1.6 倍（1行が約36字と長いので、広めにとる）
#set par(first-line-indent: (amount: 1.0em, all: true), leading: 0.88em, spacing: 1.25em)
#set quote(block: true)

#set text(font: fonts.mobo.name, lang: "ja")

// 見出し・引用・表・ノンブルなどの装飾（フルカラー／一色刷りは theme.typ を参照）
#show: theme.apply
// 本文中のリンクに通し番号を付け、巻末の「参考リンク」に載せる
#show: link-marks

#show regex("\<"+people.TAG+".+?\>"): it => people.resolve(it.text)

#theme.title-page(
  subtitle: [夜桜みあ 非公式活動記録本],
  volume: volume,
  publisher: [いちくろ編纂室],
)

// 扉の次のページ：はじめに・凡例・AIの利用について
#align(center + horizon, block(width: 92%, {
  set align(left)
  set par(first-line-indent: 0pt)

  theme.frame(title: [はじめに])[
    この度は「みあっとろぐ！」を手に取っていただきありがとうございます。本誌は、1黒猫（リスナー）による非公式の活動記録本です。情報の抜け・漏れがあったりする可能性があります。ご了承ください。

    v1.x.xを超えるまでの間の版はプレリリース版となります。お気づきの点がございましたら、ご連絡ください（後述）。

    尚、各種人名は敬称略で書かせていただきます。
  ]

  v(24pt)

  theme.frame(title: [凡例], {
    set text(size: 9.5pt)
    theme.legend(
      (src-sample(12, branch: "a"),
        [*出典の配信*：番号は、巻末の「配信」の番号と同じです。英字は、その配信の中の時刻を表します。]),
      (link-sample([リンク], 3),
        [*参考リンク*：番号は、巻末の「参考リンク」の番号と同じです。]),
    )
  })

  v(14pt)

  theme.cat-note([AIの利用について], text(size: 9pt)[
    本誌は、紙面デザインと組版用パッケージ（タイムライン・QRコードなど）の作成の一部に、生成AIを利用しています。本文では一部の固定のデータ（活動記録・あいさつなど）の記入に使用されていますが、その他の文章は人間が記述しています。
  ])
}))

#pagebreak()

#theme.toc()

#for page in (
  "pages/01-introduction.typ",
  "pages/02-timeline.typ",
  "pages/world-of-yozakura.typ",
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

ここまで読んでいただきありがとうございました。少しでも夜桜みあを知ってもらえたり、思い出してもらえたりしましたでしょうか。
正直やりたいことの30%も出来ていない状態なのですが、完璧主義をやめてひとまず出さないといつまで経っても出せん...という気持ちで今回一度出版しました。
本当はちゃんとイラスト依頼したりレイアウト依頼したりもしたかったよ〜〜!!配信も色々見返して統計取ってみたりとかしてた(なんならこれが一番時間かかっている)もののそこは全く反映出来ていなかったり...
でももう時間がなさすぎる(現在入稿期限ピッタリ1時間前、完徹)ので諦めです(1年前から計画してたのになんでこんなことに)。一旦出版しなきゃ...コミケ欠席は推しの名前に泥を塗ってまう...

また次回のコミケかどこかで更新して頒布出来ればなぁと思っています。

#line(length: 100%, stroke: 0.6pt + theme.p.ink)

不備・テキストの乱れ・事実との相違・抜け・漏れその他問題を発見した場合、以下のいずれかの方法でご連絡ください。

- github issue: #link("https://github.com/Cj-bc/miatto-log")
- Twitter(現X): #link("https://x.com/cj_bc_sd")
- bluesky: #link("https://bsky.app/profile/cj-bc-sd.bsky.social")
- misskey: #link("https://misskey.io/@cj_bc_sd")
- email: cj.bc-sd\@outlook.jp
- discord: cj.bc_sd

#line(length: 100%, stroke: 0.6pt + theme.p.ink)

// 本誌の配布ページとリポジトリ。紙からも開けるよう、QR と URL を載せる（URL が1行に収まるよう縦に並べる）
#block(breakable: false, above: 1.4em, stack(spacing: 10pt,
  account-card("https://cj-bc-sd.booth.pm/items/9546168", [BOOTH], [PDF版], icon: shop-icon(0.9em), show-url: true),
  account-card("https://github.com/Cj-bc/miatto-log", [GitHub], [原稿データ], show-url: true),
))

//--------------------
// 奥付表示
//--------------------
#let display_colophon() = [
  #text(
    size: 12pt, // フォントサイズ
    lang: "ja", // 言語
  )[#box(baseline: 2pt, theme.sitting-cat(22pt, fill: theme.p.ink, eye: theme.p.cat-eye, hat: theme.witch-hat(12pt, fill: theme.p.ink, band: theme.p.hat-band))) #h(4pt) #text(font: theme.title-font)[みあっとろぐ！] #volume #box(baseline: -6pt, theme.crescent(4pt, fill: theme.p.gold, bg: theme.p.paper))]
  #line(length: 100%, stroke: 1pt + theme.p.ink) // 罫線
  #table(
    columns: (6em, auto),
    stroke: none,
    fill: none,
    table.cell(colspan: 2)[2026年12月30日 初版発行],
  [], [],
  [発行者], [いちくろ編纂室],
  [著者], [Cj.BC_SD],
  [連絡先], [𝕏(旧Twitter): \@cj_bc_sd, email: cj.bc-sd\@outlook.jp],
  [印刷会社], [株式会社ホープツーワン],
  [コミット], [#commit],
  )
  #line(length: 100%, stroke: 1pt + theme.p.ink) // 罫線
]

// 奥付は独立したページにする。本の最後（左ページ）に来るように、偶数ページに置く
#pagebreak(to: "even")
#align(bottom, display_colophon())
