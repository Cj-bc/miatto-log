# miatto-qrcode

みあっとろぐ！用の QR コード。ふつうの見た目と、テーマ（魔法 × 桜 × 黒猫）に合わせた見た目の二通り。

- 外部パッケージを使わずに符号化します（Nix のビルドでは `@preview` のパッケージを取得できないため）
- バイトモード（UTF-8）で、型番 1〜40・誤り訂正レベル L / M / Q / H に対応しています
- 図は SVG にして埋め込むので、PDF でもベクターのままです

## 使い方

```typst
#import "../packages/qrcode/lib.typ": qrcode, qrcode-themed

#qrcode("https://example.com", size: 2cm)          // 白地に黒の四角いモジュール
#qrcode-themed("https://example.com", size: 2cm)   // 丸ドット、角の丸い目、中央に桜
```

本文では `theme.typ` の `qr` を使うと、刷り方（フルカラー／一色刷り）に合わせた色になります。

```typst
#import "../theme.typ"
#theme.qr("https://example.com", size: 2cm)                   // テーマ
#theme.qr("https://example.com", size: 2cm, style: "plain")   // ノーマル
```

`lib.typ` の `displayLink` も、`qr-style` と `qr-size` で見た目と大きさを変えられます。

```typst
#displayLink(url, title, credit)                                  // テーマ、48pt
#displayLink(url, title, credit, qr-style: "plain", qr-size: 64pt) // ノーマル、64pt
#displayLink(url, title, credit, qr-style: none)                  // QR なし
```

### `qrcode(data, size: 2cm, ecl: "M", quiet-zone: 4, dark: black, light: white, min-version: 1, mask: auto)`

| 引数 | 内容 |
|---|---|
| `data` | 中身。文字列か bytes |
| `size` | 一辺の長さ（余白を含む） |
| `ecl` | 誤り訂正レベル。`"L"` / `"M"` / `"Q"` / `"H"`（およそ 7% / 15% / 25% / 30% まで復元できる） |
| `quiet-zone` | 周りの余白（モジュール数）。規格では 4 |
| `dark` / `light` | モジュールと地の色。`light: none` で透明 |
| `min-version` | 型番の下限。大きくするとマス目が細かくなる |
| `mask` | マスク 0〜7。`auto` なら読み取りやすいものを選ぶ |

### `qrcode-themed(data, size: 2cm, ecl: auto, quiet-zone: 2, palette: (:), logo: "sakura", dot: 0.86, logo-ratio: 0.22, min-version: 1, mask: auto)`

| 引数 | 内容 |
|---|---|
| `palette` | 色の上書き。`packages/timeline` の palette と同じキーで、指定したキーだけ差し替わる |
| `logo` | 中央のロゴ。`"sakura"` / `"paw"` / `"cat"` / `none` / 任意の content |
| `ecl` | `auto` ならロゴありで `"Q"`、ロゴなしで `"M"` |
| `quiet-zone` | 周りの余白（モジュール数）。白地のカードの中に置く前提で 2 |
| `dot` | ドットの直径（モジュールの一辺に対する割合） |
| `logo-ratio` | ロゴの一辺（本体の一辺に対する割合）。大きくしすぎると読めなくなる |

palette のうち使うキー:

| キー | 使いみち |
|---|---|
| `ink` | モジュール。地との差がはっきりした濃い色にすること |
| `paper` | 地。`none` で透明 |
| `eye` | 位置検出パターン（三つの角の目）の中心。既定は `ink`。濃い色にすること |
| `sakura` / `gold` / `cat-eye` | ロゴ |

ロゴの下のモジュールは誤り訂正で補っています。ロゴの場所に位置合わせパターンがかかる長いデータ（型番 7 以上）では、ロゴは自動で省きます。

マス目だけほしいときは `encode` を使います。

```typst
#import "../packages/qrcode/lib.typ": encode
#let m = encode("https://example.com", ecl: "M")
// m.version, m.size, m.modules（行の配列。true が暗）, m.function, m.alignments, m.mask
```

## 読み取りテスト

`tests/cases.json` の各ケースを PNG にして、[zxing-cpp](https://github.com/zxing-cpp/zxing-cpp) で読み取れるか確かめます。

```sh
pip install zxing-cpp pillow
python3 packages/qrcode/tests/check.py
```
