#import "../data/events-meta.typ": milestones, online_events, real_events
#import "../data/streams.typ": memorials, stream-key
#import "../packages/timeline/lib.typ": event, timeline
#import "../sources.typ": ref-marks, src
#import "../theme.typ": palette

// events-meta の各データを timeline 用のイベントに変換する。
// real_events は 04-events.typ の見出し（<event-キー名>）を参照する。
// タイトルの後ろには、links（記念日の配信は URL）の番号を付ける。リンク先は巻末の「出典」に載る。
// リアルイベントのリンクは詳細ページにあるので、ここには付けない。
//
// カードにする大きな節目。ほかの出来事は枠なしの短い行になる（リアルイベントは詳細ページへの案内があるので常にカード）
#let major-milestones = ("firstVideo", "iriamDebut", "channelSeparation", "secondAnniversary")
// 同じく、記念日の配信（streams.json）のうちカードにするもの（動画 ID）
#let major-streams = ("NU9nCL8Mgdw", "l9nmg9zMDBA", "go7hXqqw8E0", "WuDRN1ZWP0s", "WuDRN1ZWP0s")

// 同じ日の節目と記念日の配信が同じ動画を指しているときは、節目の1行にまとめる（配信のタイトルは説明に出す）
#let milestone-stream(m) = {
  let keys = m.links.map(l => stream-key(l.dest))
  memorials.find(o => o.date == m.date and stream-key(o.URL) in keys)
}
#let merged-streams = milestones.values().map(milestone-stream).filter(o => o != none).map(o => stream-key(o.URL))

#let events = (
  ..milestones.pairs().map(((key, m)) => {
    let stream = milestone-stream(m)
    event(m.date, m.title,
      desc: m.at("short_desc", default: if stream != none { stream.at("名前") }), kind: "milestone", major: key in major-milestones,
      marks: ref-marks(m.links, title: m.title))
  }),
  ..real_events.pairs().map(((key, r)) => event(r.started_at, r.title,
    end: r.at("ended_at", default: none), kind: "real",
    desc: r.at("short_desc", default: if "location" in r [会場：#r.location]),
    ref: label("event-" + key))),
  ..online_events.values().map(o => event(o.started_at, o.title,
    end: o.at("ended_at", default: none), desc: o.at("short_desc", default: none), kind: "online", major: false,
    marks: ref-marks(o.links, title: o.title))),
  ..memorials.filter(o => stream-key(o.URL) not in merged-streams).map(o => event(o.date, o.at("名前"),
    kind: "milestone", major: stream-key(o.URL) in major-streams, marks: src(o.URL))),
)

= タイムライン

#timeline(events, palette: palette, legend: true)
