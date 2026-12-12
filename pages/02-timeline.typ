#import "../data/events-meta.typ": milestones, online_events, real_events
#import "../packages/timeline/lib.typ": event, timeline
#import "../theme.typ": palette

// events-meta の各データを timeline 用のイベントに変換する。
// real_events は 04-events.typ の見出し（<event-キー名>）を参照する。
#let events = (
  ..milestones.values().map(m => event(m.date, m.title,
    desc: m.at("desc", default: none), kind: "milestone")),
  ..real_events.pairs().map(((key, r)) => event(r.started_at, r.title,
    end: r.at("ended_at", default: none), kind: "real",
    desc: r.at("desc", default: if "location" in r [会場：#r.location]),
    ref: label("event-" + key))),
  // online_events はまだ日付が入っていないので、date があるものだけ載せる
  ..online_events.values().filter(o => "date" in o).map(o => event(o.date, o.title,
    end: o.at("end", default: none), desc: o.at("desc", default: none), kind: "online")),
)

= いままでのイベント

#timeline(events, palette: palette)
