# miatto-log
みあっとろぐ！

## ビルド

```sh
nix build   # result/master.pdf（フルカラー）、result/master-mono.pdf（一色刷り）、result/cover.pdf（表紙）
```

直接 typst を使う場合:

```sh
typst compile --font-path assets/fonts master.typ                                       # フルカラー
typst compile --font-path assets/fonts --input print=mono master.typ master-mono.pdf    # 一色刷り（スミ）
typst compile --font-path assets/fonts --input print=mono --input ink=#26244f master.typ # 一色刷り（特色）
typst compile --font-path assets/fonts cover.typ                                        # 表紙・背表紙・裏表紙
```

装飾（見出し・引用・表・ノンブル・柱など）は `theme.typ` にまとまっています。
配色・モチーフは `packages/timeline` と共通です。
フルカラーの配色は `theme.typ` の `color-scheme` で選びます（`"mia"`：みあちゃんカラー／`"default"`：濃紺）。

リンクカード（`lib.typ` の `displayLink`）の QR コードは `packages/qrcode` で作ります。
見た目は `qr-style`（`"themed"`：テーマに合わせた見た目／`"plain"`：ふつうの見た目／`none`：なし）、大きさは `qr-size` で変えます。

表紙は `cover.typ` です。背幅・魔法陣の画像・外枠の太さ・裏表紙の文言などは、ファイル冒頭の「設定」「文言」の変数で変えます。
