// 色の設定。timeline(palette: (...)) で部分的に上書きできる。
#let default-palette = (
  // 文字・枠線・レール・半券など、情報を担う色。単色刷りでも読めるよう濃い色にする
  ink: rgb("#26244f"),
  // ページの地の色。マーカーの抜きや三日月の欠けに使うので、ページ背景と揃える
  paper: white,
  // カードの地の色
  card: white,
  // 半券の上の文字色
  on-ink: white,
  // アクセント（飾り・タグ・帯の地色）
  sakura: rgb("#ffb7cf"),
  lavender: rgb("#c3b5ff"),
  gold: rgb("#e8b931"),
  // 黒猫の目・帽子のリボン
  cat-eye: rgb("#e8b931"),
  hat-band: rgb("#ffb7cf"),
)

// イベントの種類。色・アイコン・期間帯の模様の三つで区別する（単色刷り対策）。
//   color   : palette のキー名、または色そのもの
//   icon    : "star" | "sakura" | "paw" | "cat"
//   pattern : "solid" | "stripe" | "dot"
//   tag     : カードに種類のタグを付けるか（省略時は付ける）。レールのアイコンだけで足りる種類は false にする
#let default-kinds = (
  milestone: (label: "マイルストーン", color: "gold", icon: "star", pattern: "solid", tag: false),
  real: (label: "リアル", color: "sakura", icon: "sakura", pattern: "stripe"),
  online: (label: "オンライン", color: "lavender", icon: "paw", pattern: "dot"),
)

// 一色刷り用のパレット。すべての色を ink 一色の濃淡（網点）で表す。
//   ink: 刷り色。既定はスミ（グレースケール）。特色なら rgb("#26244f") などを渡す
// 種類ごとの色は濃さを変えてあるが、区別の主役はアイコンと帯の模様。
#let mono-palette(ink: luma(0)) = (
  ink: ink,
  paper: white,
  card: white,
  on-ink: white,
  sakura: ink.lighten(78%),
  lavender: ink.lighten(88%),
  gold: ink.lighten(55%),
  // 目は白抜き、帽子のリボンは薄い網
  cat-eye: white,
  hat-band: ink.lighten(70%),
)

// みあちゃんカラー。本人の髪色・服の色・目の色から取った配色。
//   （元は rofi のテーマ mia-chan-alike!.rasi。括弧内はそこでの名前）
#let mia-colors = (
  hair: rgb("#f9ddae"),        // 髪の色（hairgold）
  hair-light: rgb("#e9cd9e"),  // 髪の色を少し落ち着かせた色（hair-light）
  hair-shadow: rgb("#f0ad69"), // 髪の影の色。白地でも見える金色として使う
  pink: rgb("#ffaee0"),        // メインカラーのピンク（mainColor）
  brown: rgb("#3d3332"),       // 服の茶色（subColor）
  sky: rgb("#9bb9db"),         // 水色（normal-fg）
  magenta: rgb("#ee0dd0"),     // 濃いマゼンタ（pink-light）
  eye: rgb("#c8132f"),         // 目の色。差し色として少しだけ使う
)
// 本文（白い紙）向けの割り当て
#let mia-palette = (
  ink: mia-colors.brown,
  paper: white,
  card: white,
  on-ink: mia-colors.hair,
  sakura: mia-colors.pink,
  lavender: mia-colors.sky,
  gold: mia-colors.hair-shadow,
  cat-eye: mia-colors.hair,
  hat-band: mia-colors.eye,
)
