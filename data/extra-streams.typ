// Notion の配信データベース（notion_export/streams.json）に入っていない配信。
// 本文から出典として参照するものだけ、ここに書き足す。
// 項目名は streams.json と同じ（URL・名前・配信日）。配信日は "YYYY-MM-DD"、分からなければ none。
// Notion に入ったら、ここからは消す。
#let extra-streams = (
  (
    URL: "https://www.youtube.com/live/l9nmg9zMDBA",
    名前: "【1周年記念配信】フローレ🌸【夜桜姉妹】",
    配信日: none, // TODO 配信日を確認する
  ),
)
