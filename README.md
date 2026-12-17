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

## 出典の書き方

本文で配信を出典にするときは `sources.typ` の `src` を使います。目印は配信日（と時刻）で、巻末の「出典」に、本文で使った配信が日付順に QR コード付きで載ります。

```typ
#import "../sources.typ": src

#quote(attribution: [夜桜みあ ― #src("w_DPLjQYHbo", t: "1:18:17")])[...]
```

- 1つ目の引数は YouTube の動画 ID（URL でも可）です。配信は `data/notion_export/streams.json`（Notion の配信データベース）から引きます。配信が見つからない・配信日やタイトルがないときはコンパイルがエラーになるので、Notion 側に追加してください。
- 見てほしい動画は `lib.typ` の `displayLink`（QR 付きのカード）を使います。`t:` を付けるとその時刻から再生されます。

SNS の投稿を出典にするときは `post` を使います。目印は投稿日とアカウントで、巻末の「SNS の投稿」に載ります。

```typ
#import "../sources.typ": post

#post("https://x.com/yozakura_mia/status/1226471739783168002", note: [告知ツイート])
```

- X と Bluesky は、URL から投稿日とアカウントを取ります。
- それ以外の SNS では `date: "YYYY-MM-DD"`・`by:`（アカウント）・`platform:`（SNS の名前）が必要です。足りないとコンパイルがエラーになります。
- `note:` は巻末に添える説明です（省略可）。
