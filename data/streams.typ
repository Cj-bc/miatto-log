#let raw = json("./notion_export/streams.json")

#let all = raw.map(e => {
  (date: {
    // panic(e.at("配信日", default: "9999-99-99").match(regex("([1-9][0-9]{3})-([0-9]{2})-([0-9]{2})")).captures.map(int))
    let (y, m, d) = e.at("配信日", default: "9999-99-99").match(regex("([1-9][0-9]{3})-([0-9]{2})-([0-9]{2})")).captures.map(int)
    datetime(year: y, month: m, day: d)
   }, ..e)
})

#let coverSongs = raw.filter(e => e.at("動画タイプ") == "動画" and e.at("配信カテゴリ").contains("歌ってみた"))
#let memorials = all.filter(e => e.at("配信カテゴリ").contains("記念日"))

// YouTube の URL（youtu.be/ID、/live/ID、watch?v=ID）から動画 ID を取り出す。YouTube でなければ none
#let youtube-id(url) = {
  let m = url.match(regex("(?:youtu\.be/|youtube\.com/(?:live|shorts)/|youtube\.com/watch\?(?:.*&)?v=)([\w-]{11})"))
  if m == none { none } else { m.captures.at(0) }
}

// 配信を指す鍵。YouTube は動画 ID、それ以外は URL そのもの
#let stream-key(url) = {
  let id = youtube-id(url)
  if id == none { url } else { id }
}

// "YYYY-MM-DD" → datetime。none や空文字は none
#let _parse-date(s) = if s == none or s == "" { none } else {
  let (y, m, d) = s.split("-").map(int)
  datetime(year: y, month: m, day: d)
}

// 鍵 → (key, url, title, date) の辞書
#let streams-by-key = {
  let result = (:)
  for e in raw {
    let url = e.at("URL", default: none)
    if url == none or url == "" { continue }
    let key = stream-key(url)
    result.insert(key, (
      key: key,
      url: url,
      title: e.at("名前"),
      date: _parse-date(e.at("配信日", default: none)),
    ))
  }
  result
}
