# AGENT.md

「みあっとろぐ！」の PDF のビルド方法と、原稿（Typst）の仕組みをまとめた、編集する人とコーディングエージェント向けの資料です。
`README.md` は冊子を読む人（非技術者）向けなので、ビルドや実装の説明はこのファイルに書きます。

## ビルド

```sh
nix build   # result/master.pdf（フルカラー）、result/master-mono.pdf（一色刷り）、result/cover.pdf（表紙）
nix build .#web   # result/master-web.pdf（Web 版。表紙・本文・裏表紙を1つにまとめたもの）
```

直接 typst を使う場合:

```sh
typst compile --font-path assets/fonts master.typ                                       # フルカラー
typst compile --font-path assets/fonts --input print=mono master.typ master-mono.pdf    # 一色刷り（スミ）
typst compile --font-path assets/fonts --input print=mono --input ink=#26244f master.typ # 一色刷り（特色）
typst compile --font-path assets/fonts cover.typ                                        # 表紙・背表紙・裏表紙
```

### バージョン名とコミットハッシュ

表紙・本扉・奥付のバージョン名は Git のタグから取ります（`v0.1.1` なら「vol. 0.1.1」）。奥付にはビルドした原稿のコミットハッシュも載ります。表記は `version.typ` で決めています。

GitHub Actions では自動で入ります（release ならそのタグ、手動実行なら直近のタグ）。手元では、タグを環境変数で渡します。

```sh
MIATTO_VERSION=$(git describe --tags --abbrev=0) nix build --impure
```

- タグを渡さない `nix build` では、バージョン名が「開発版」になります。
- コミットハッシュは `nix build` なら自動で入り、コミットしていない変更があると末尾に `-dirty` が付きます。入稿用は、コミットしてからビルドしてください。
- 直接 typst を使うときは `--input version=…`・`--input commit=…` で渡します。

### 判型と塗り足し

判型は JIS B5、塗り足しは四辺 5mm です。PDF のページは塗り足しを含む大きさで、仕上がり線は TrimBox に入ります。Web 版には塗り足しは付きません。

### 入稿用の PDF

印刷所に入稿するときは、`result/outlined/` の同じ名前の PDF を使います。文字をすべてアウトライン（図形）に変換してあり、フォントは含みません。文字の検索やコピーはできないので、画面で読む版にはアウトライン化していない PDF を使います。

## 装飾と配色

装飾（見出し・引用・表・ノンブル・柱など）は `theme.typ` にまとまっています。
配色・モチーフは `packages/timeline` と共通です。
フルカラーの配色は `theme.typ` の `color-scheme` で選びます（`"mia"`：みあちゃんカラー／`"default"`：濃紺）。

絵文字は、配色に合わせた図形に置き換えます（`theme.typ` の `emoji-icon`。図形のない絵文字はきらめきになります）。

## リンクカード

リンクカード（`lib.typ` の `displayLink`）の QR コードは `packages/qrcode` で作ります。
見た目は `qr-style`（`"themed"`：テーマに合わせた見た目／`"plain"`：ふつうの見た目／`none`：なし）、大きさは `qr-size` で変えます。
同じ種類のリンクが続くところは、控えめなカードを2枚ずつ並べる `displayLinks` を使います。
カードの「WATCH」「SHOP」は URL から選びます（BOOTH なら SHOP）。`kind: "watch"`／`"shop"` で指定もできます。

## 年表

年表（`pages/02-timeline.typ`）でカードにするのは、`major-milestones`・`major-streams` に書いた節目とリアルイベントです。ほかは枠なしの短い行になります。
`data/events-meta.typ` の `links`（節目・オンライン）と記念日の配信の URL は、タイトルの後ろに番号で付き、巻末の「出典」に載ります。リアルイベントのリンクは詳細ページに載せます。

## 表紙

表紙は `cover.typ` です。背幅・魔法陣の画像・外枠の太さ・裏表紙の星の大きさなどは、ファイル冒頭の「設定」「文言」の変数で変えます。
裏表紙の星図は `data/notion_export/streams.json` から描きます。夜桜みあが主配信者（空欄を含む）かコラボ者の、配信日のある配信が1件につき星1つになります。

## 出典の書き方

本文で配信を出典にするときは `sources.typ` の `src` を使います。巻末の「出典」に、本文で使った配信が日付順の番号と QR コード付きで載り、本文の目印は再生ボタンとその番号（▶12）になります。同じ配信の複数の箇所を参照しているときは、時刻ごとに枝番が付きます（▶12a、▶12b）。配信日と時刻は巻末の一覧に載ります。

```typ
#import "../sources.typ": src

#quote(attribution: [夜桜みあ ― #src("w_DPLjQYHbo", t: "1:18:17")])[...]
```

- 1つ目の引数は YouTube の動画 ID（URL でも可）です。配信は `data/notion_export/streams.json`（Notion の配信データベース）から引きます。配信が見つからない・配信日やタイトルがないときはコンパイルがエラーになるので、Notion 側に追加してください。
- 見てほしい動画は `lib.typ` の `displayLink`（QR 付きのカード）を使います。`t:` を付けるとその時刻から再生されます。
- 本文中の `link("https://...")[...]`（URL をそのまま書いたものも含む）には、本全体の通し番号の目印が付き、巻末の「出典」の「参考リンク」に同じ番号と QR コード付きで載ります。番号はリンク先が初めて出てきた順で、同じ先へのリンクは同じ番号です。PDF では目印から一覧のその項目に飛べます。リンクの文字が題になります。`displayLink` のカードの中のリンクと、「配信」に載る配信へのリンクには番号を振りません。
