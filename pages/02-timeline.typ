#import "../data/events-meta.typ": milestones, online_events, real_events

#let truncateTime(d) = datetime(year: d.year(), month: d.month(), day: d.day())

#let all_events = (
  milestones.values()
, online_events.values().map(d => (date: datetime(year: 0, month:1, day:1), ..d))
, real_events.values().map(d => (date: truncateTime(d.started_at), ..d))
)


= いままでのイベント

#for e in all_events.flatten().sorted(key: i => i.date) [
  == #e.title
  at: #e.date
]
