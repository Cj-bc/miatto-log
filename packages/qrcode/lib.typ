// miatto-qrcode: QR コード（ノーマル／テーマ）
//
//   #import "packages/qrcode/lib.typ": qrcode, qrcode-themed
//   #qrcode("https://example.com", size: 2cm)                 // 白地に黒の四角いモジュール
//   #qrcode-themed("https://example.com", size: 2cm)          // 丸ドット＋角丸の目＋中央に桜
//
// 外部パッケージを使わずに符号化している（Nix のサンドボックスでは @preview を取得できないため）。

#import "src/encode.typ": encode, levels
#import "src/render.typ"
#import "../timeline/src/palette.typ": default-palette

/// ふつうの QR コード。
/// - data: 中身（文字列か bytes）
/// - size: 一辺の長さ（余白を含む）
/// - ecl: 誤り訂正レベル "L" | "M" | "Q" | "H"
/// - quiet-zone: 周りの余白（モジュール数）。規格では 4
/// - dark: モジュールの色
/// - light: 地の色。none なら透明
/// - min-version, mask: encode() に渡す
#let qrcode(data, size: 2cm, ecl: "M", quiet-zone: 4, dark: black, light: white, min-version: 1, mask: auto) = {
  let m = encode(data, ecl: ecl, mask: mask, min-version: min-version)
  render.plain(m, size, quiet-zone, dark, light)
}

/// みあっとろぐ！のテーマに合わせた QR コード。
/// - palette: 色の上書き（timeline の palette と同じキー。指定したキーだけ差し替わる）
///     ink: モジュール（濃い色にすること）、paper: 地、eye: 位置検出パターンの中心（既定は ink）、
///     sakura / gold / cat-eye: ロゴ
/// - logo: 中央のロゴ。"sakura" | "paw" | "cat" | none | 任意の content
///     ロゴの下のモジュールは誤り訂正で補うので、ecl が auto ならロゴありで "Q"、なしで "M" にする
/// - quiet-zone: 周りの余白（モジュール数）。白地のカードの中に置くなら 2 でも読める
/// - dot: ドットの直径（モジュールの一辺に対する割合）
/// - logo-ratio: ロゴの一辺（本体の一辺に対する割合）。大きくしすぎると読めなくなる
#let qrcode-themed(data, size: 2cm, ecl: auto, quiet-zone: 2, palette: (:), logo: "sakura",
  dot: 0.86, logo-ratio: 0.22, min-version: 1, mask: auto) = {
  let p = default-palette + palette
  if "eye" not in p { p.insert("eye", p.ink) }
  let level = if ecl != auto { ecl } else if logo == none { "M" } else { "Q" }
  let m = encode(data, ecl: level, mask: mask, min-version: min-version)
  render.themed(m, size, quiet-zone, p, logo, dot, logo-ratio)
}
