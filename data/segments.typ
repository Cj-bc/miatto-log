// 配信区間（Notion の「配信区間」DB）と配信コンテンツ（「配信コンテンツ」DB）の集計。
//
// 集計は配信区間の in_seconds から行う（配信コンテンツ側の累計 formula は使わない）。
// 参加型かどうかの内訳や年ごとの内訳も、区間から出すため。
//
// TODO: 本番の書き出しができたら .sample を外す
#import "streams.typ": all as streams

#let raw-segments = json("./notion_export/stream_segments.sample.json")
#let raw-contents = json("./notion_export/stream_contents.sample.json")

#let _content-name = raw-contents.map(c => (c._id, c.at("名前"))).to-dict()
#let _stream-by-id = streams.map(s => (s._id, s)).to-dict()

// 配信区間 1 件ずつに、コンテンツ名・配信日・参加型かどうかを足したもの
#let segments = raw-segments.map(s => {
  let cid = s.content.at(0, default: none)
  let stream = _stream-by-id.at(s.archive.at(0, default: ""), default: none)
  (
    content-id: cid,
    content: if cid == none { "（未設定）" } else { _content-name.at(cid, default: "（不明）") },
    seconds: s.in_seconds,
    participatory: s.at("参加型?", default: "no") == "yes",
    archive: s.archive.at(0, default: none),
    date: if stream == none { none } else { stream.date },
  )
})

// コンテンツごとの集計。配信時間の長い順
//   (name, seconds, participatory-seconds, streams, first, last)
#let by-content = {
  let acc = (:)
  for s in segments {
    let k = s.content
    let e = acc.at(k, default: (name: k, seconds: 0, participatory-seconds: 0, archives: (), first: none, last: none))
    e.seconds += s.seconds
    if s.participatory { e.participatory-seconds += s.seconds }
    if s.archive != none and s.archive not in e.archives { e.archives.push(s.archive) }
    if s.date != none {
      if e.first == none or s.date < e.first { e.first = s.date }
      if e.last == none or s.date > e.last { e.last = s.date }
    }
    acc.insert(k, e)
  }
  acc.values().map(e => (..e, streams: e.archives.len())).sorted(key: e => -e.seconds)
}

// 年ごとの集計。(year, seconds, top: その年いちばん配信したコンテンツ, top-seconds)
#let by-year = {
  let acc = (:)
  for s in segments.filter(s => s.date != none) {
    let y = str(s.date.year())
    let e = acc.at(y, default: (:))
    e.insert(s.content, e.at(s.content, default: 0) + s.seconds)
    acc.insert(y, e)
  }
  acc.keys().sorted().map(y => {
    let per = acc.at(y)
    let top = per.pairs().sorted(key: p => -p.at(1)).first()
    (year: y, seconds: per.values().sum(), top: top.at(0), top-seconds: top.at(1))
  })
}

#let total-seconds = segments.map(s => s.seconds).sum()
#let participatory-seconds = segments.filter(s => s.participatory).map(s => s.seconds).sum(default: 0)
#let archive-count = segments.map(s => s.archive).filter(a => a != none).dedup().len()
#let dates = segments.map(s => s.date).filter(d => d != none).sorted()
