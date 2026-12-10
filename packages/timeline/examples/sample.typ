// プレビュー用: typst compile --font-path ../../../assets/fonts sample.typ
#import "../lib.typ": event, timeline
#set page(paper: "a5", margin: 14mm)
#set text(font: "MOBO", lang: "ja", size: 9pt)

#let events = (
  event(datetime(year: 2019, month: 6, day: 1), "はじめての配信", desc: [ここからすべてが始まった。]),
  event(datetime(year: 2019, month: 9, day: 23), "VTuberLand 2019 IRIAM week",
    end: datetime(year: 2019, month: 10, day: 3), kind: "real",
    desc: [よみうりランドでのリアルイベント。], ref: <detail>),
  event(datetime(year: 2019, month: 10, day: 1), "vvv 2019",
    end: datetime(year: 2019, month: 10, day: 27), kind: "online", desc: [告白応援ボイスを担当。]),
  event(datetime(year: 2019, month: 12, day: 21, hour: 18, minute: 0, second: 0), "VOFFクリスマスSP",
    end: datetime(year: 2019, month: 12, day: 21, hour: 19, minute: 0, second: 0), kind: "real",
    desc: [同日中に終わるイベントは単発扱い。], ref: [別冊]),
  event(datetime(year: 2019, month: 12, day: 28), "年またぎイベント",
    end: datetime(year: 2020, month: 2, day: 20), kind: "online"),
  event(datetime(year: 2020, month: 2, day: 14), "バレンタイン配信"),
)

#timeline(events)

// 色の上書き例
#pagebreak()
#timeline(events.slice(0, 3), palette: (ink: rgb("#3b1f2b"), sakura: rgb("#f6a5c0"), gold: rgb("#c99a2e")))

#pagebreak()
= 参照先 <detail>
