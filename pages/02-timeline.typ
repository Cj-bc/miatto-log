#import "../data/events-meta.typ": milestones, online_events, real_events
#import "../data/streams.typ": memorials, stream-key
#import "../packages/timeline/lib.typ": event, timeline
#import "../theme.typ": palette

// events-meta の各データを timeline 用のイベントに変換する。
// real_events は 04-events.typ の見出し（<event-キー名>）を参照する。
//
// カードにする大きな節目。ほかの出来事は枠なしの短い行になる（リアルイベントは詳細ページへの案内があるので常にカード）
#let major-milestones = ("firstVideo", "iriamDebut", "channelSeparation")
// 同じく、記念日の配信（streams.json）のうちカードにするもの（動画 ID）
#let major-streams = ("NU9nCL8Mgdw",)

#let events = (
  ..milestones.pairs().map(((key, m)) => event(m.date, m.title,
    desc: m.at("short_desc", default: none), kind: "milestone", major: key in major-milestones)),
  ..real_events.pairs().map(((key, r)) => event(r.started_at, r.title,
    end: r.at("ended_at", default: none), kind: "real",
    desc: r.at("short_desc", default: if "location" in r [会場：#r.location]),
    ref: label("event-" + key))),
  ..online_events.values().map(o => event(o.started_at, o.title,
    end: o.at("ended_at", default: none), desc: o.at("short_desc", default: none), kind: "online", major: false)),
  ..memorials.map(o => event(o.date, o.at("名前"),
    kind: "milestone", major: stream-key(o.URL) in major-streams)),
)

= いままでのイベント

#timeline(events, palette: palette, legend: true)
