#let raw = json("./notion_export/streams.json")

#let coverSongs = raw.filter(e => e.at("動画タイプ") == "動画" and e.at("配信カテゴリ").contains("歌ってみた"))

