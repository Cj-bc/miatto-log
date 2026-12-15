#let raw = json("./notion_export/streams.json")

#let coverSongs = raw.filter(e => e.動画タイプ == "動画" and e.配信カテゴリ == "歌ってみた")

