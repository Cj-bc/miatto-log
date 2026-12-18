#import "../data/events-meta.typ": milestones, online_events, real_events
#import "../data/streams.typ": memorials
#import "../packages/timeline/lib.typ": event, timeline
#import "../theme.typ": palette

// events-meta の各データを timeline 用のイベントに変換する。
// real_events は 04-events.typ の見出し（<event-キー名>）を参照する。
#let events = (
  ..milestones.values().map(m => event(m.date, m.title,
    desc: m.at("short_desc", default: none), kind: "milestone")),
  ..real_events.pairs().map(((key, r)) => event(r.started_at, r.title,
    end: r.at("ended_at", default: none), kind: "real",
    desc: r.at("short_desc", default: if "location" in r [会場：#r.location]),
    ref: label("event-" + key))),
  ..online_events.values().map(o => event(o.started_at, o.title,
    end: o.at("ended_at", default: none), desc: o.at("short_desc", default: none), kind: "online")),
  ..memorials.map(o => event(o.at("配信日"), o.at("名前"),
    end: none, desc:  "", kind: "milestone")),
)

= いままでのイベント

#timeline(events, palette: palette)
