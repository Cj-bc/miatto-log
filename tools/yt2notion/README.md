# yt2notion

YouTubeチャンネルの動画・配信アーカイブ一覧を取得し、Notion DBに **未登録の動画だけ** 追加するツールです（Go標準ライブラリのみ。最大解像度の取得に [yt-dlp](https://github.com/yt-dlp/yt-dlp) を使います）。

## 準備

1. **YouTube Data API キー**
   Google Cloud Console でプロジェクトを作成 → 「YouTube Data API v3」を有効化 → 認証情報で APIキーを発行
2. **Notion インテグレーション**
   https://www.notion.so/profile/integrations で内部インテグレーションを作成し、トークンを控える。
   対象DBのページ右上「…」→「コネクト」からそのインテグレーションを追加する。
3. **yt-dlp**（最大解像度の取得用）
   `winget install yt-dlp` などでインストールし、PATH に通しておく。
4. **DB ID**
   DBをフルページで開いたURL `https://www.notion.so/xxxx/<32桁のID>?v=...` の32桁部分。

```sh
export YOUTUBE_API_KEY=...
export NOTION_TOKEN=ntn_...
export NOTION_DATABASE_ID=...
```
（PowerShell の場合は `$env:YOUTUBE_API_KEY="..."`）

## 使い方

```sh
go build -o yt2notion .        # Windows なら yt2notion.exe

# 1. 取得して videos.json に保存
./yt2notion fetch -channel @ハンドル名        # または UC から始まるチャンネルID

# 2. 何が追加されるか確認（Notionには書き込まない）
./yt2notion sync -dry-run

# 3. 書き込み
./yt2notion sync

# 1〜3をまとめて（定期実行向け）
./yt2notion run -channel @ハンドル名
```

オプション:
- `-with-time` … 配信日に時刻も入れる（既定は日付のみ）
- `-tz` … 配信日のタイムゾーン（既定 `Asia/Tokyo`）
- `-file` … 中間JSONのパス（既定 `videos.json`）
- `-yt-dlp` … yt-dlp のパス（既定 `yt-dlp`）。空文字 `-yt-dlp ""` にすると解像度を取得しない

## 書き込むプロパティ

| プロパティ | 型 | 内容 |
|---|---|---|
| 名前 | タイトル（またはテキスト） | 動画タイトル |
| URL | URL | `https://www.youtube.com/watch?v=<ID>` |
| 配信日 | 日付 | 配信は実際の開始日時、動画は公開日時 |
| 時間 | テキスト | `HH:MM:SS`（0埋め） |
| 概要欄 | テキスト | 概要欄全文（2000文字ごとに分割して格納） |
| 動画タイプ | 選択 | `配信` / `動画`。DBに無ければ初回の本実行時に自動作成 |
| 最大解像度 | 選択 | `1080p` / `2160p` など。DBに無ければ初回の本実行時に自動作成。取得できなかった動画は空欄 |

他のプロパティには一切触れません。既存エントリの更新もしません。

## 仕様メモ

- 登録済み判定は、DBの全ページの「URL」から動画IDを取り出して照合します。`youtu.be/…`、`watch?v=…&t=…`、`/live/…`、`/shorts/…` などの表記ゆれは同一動画として扱います。
- 配信予定・配信中の枠はスキップします（アーカイブになった後の実行で追加されます）。
- 取得できるのは公開動画のみです。メンバー限定・限定公開・非公開は取得できません。
- **プレミア公開の動画** はAPI上「配信」と同じ情報を持つため `配信` と判定されます。
- ショート動画もアップロード一覧に含まれるため `動画` として追加されます。
- YouTube APIの消費は数千本のチャンネルでも100ユニット程度です（無料枠 10,000/日）。
- 最大解像度は yt-dlp で動画ごとに全フォーマットを調べ、最も大きいものを入れます（縦型のショートは短辺で数えるので 1080×1920 なら `1080p`）。1本あたり数秒かかるため、前回の `videos.json` に解像度がある動画は再取得しません。
