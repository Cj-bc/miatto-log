#import "people.typ": people

#let raw = json("./notion_export/streams.json")

// "YYYY-MM-DD" → datetime。none や空文字は none
#let _parse-date(s) = if s == none or s == "" { none } else {
  let (y, m, d) = s.split("-").map(int)
  datetime(year: y, month: m, day: d)
}

// 配信日を datetime にした `date` を足したもの。配信日が無い（Notion で null の）行は date: none
#let all = raw.map(e => (date: _parse-date(e.at("配信日", default: none)), ..e))

#let coverSongs = raw.filter(e => e.at("動画タイプ") == "動画" and e.at("配信カテゴリ").contains("歌ってみた"))
#let memorials = all.filter(e => e.at("配信カテゴリ").contains("記念日"))

// 夜桜みあが主配信者かコラボ者の配信（日付のあるものだけ、日付順）。主配信者が空欄なら夜桜みあとみなす
#let mia-streams = {
  let mia = people.at("夜桜みあ")._id
  all.filter(e => e.date != none and (
    e.at("主配信者").len() == 0 or e.at("主配信者").contains(mia) or e.at("コラボ者").contains(mia)
  )).sorted(key: e => e.date)
}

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
