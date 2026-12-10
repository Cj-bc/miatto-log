#import "../data/events-meta.typ"

#let details = (
  vtuberland2019: [
    VTUBER LAND 2019は、2019年9月14日〜2019年10月26日によみうりランドで行われたイベントです。前年2018年の開催に続いて行われ、「upd8」「IRIAM」「ホロライブ」「.LIVE」「にじさんじ」の５グループ毎に期間を分けて開催されました。
    このうち、2019年9月23日〜10月1日に行われていた「IRIAM week」に参加していました。

    初日9月23日のホールイベントでは
    ホールイベント、大観覧車、プテラサイクルとコラボしていました。

    ホールイベントの際はプレイパーク&スポーツスタジアム横あたりに囚われていた。
  ],
  voff_christmas_sp: [
    #quote(attribution: link("https://prtimes.jp/main/html/rd/p/000000011.000034708.html")[https://prtimes.jp/main/html/rd/p/000000011.000034708.html])[
     2019年11月から開催しているVTuber1名とファン最大4名のリアルミニオフ会のことです。初回のお客様満足度は約9.7(10点満点中)と採点いただき、このようなイベントのニーズがあることを強く感じております。
    ]

    少人数制のリアルオフイベであるVOFFのクリスマススペシャルとして、VTuber 2名対ファン30名の形式で開催されました。コラボメニューは「アクリルキーホルダー付コラボソフトクリーム」「コースター付コラボドリンク」「コースター」の3種類だったようです。
    会場となった「原宿LiQumu」のPRTIMESのリンクは切れていますが、2026年9月現在はリニューアルして営業しているようです。
  ]
)

#let format-time(s, e) = if e == s {
    s.display()
  } else if (e - s).days() < 1 {
    [#s.display("[year]/[month]/[day] [hour]:[minute]")-#e.display("[hour]:[minute]")]
  } else {
    [#s.display() 〜 #e.display()]
  }

= 参加していたイベント

#for (eName, body) in events-meta.real_events [
  #heading(level: 2, body.title)#label("event-" + eName)

  #table(
    columns: 2,
    [開催期間], format-time(body.started_at, body.ended_at),
    [開催場所], body.location,
    [他の参加者], body.other_participants.join(", "),
    [SNSタグ], body.sns_tags.at("x", default: ()).map(tag => "#" + tag + " (X)").join(", ")

  )

  #details.at(eName, default: [])

  #if 0 < body.links.len() [
    === 関連リンク

    #for link in body.links [
      - #link
    ]
  ]
]

#table(
  columns: 2,
  [日程], [2019/12/21 18:00-19:30],
  [会場], link("https://www.hotpepper.jp/strJ001223206/")[原宿LiQumu],
  [運営・主催], [#link("https://otagroup.co.jp/")[OTAGROUP株式会社], #link("http://www.polygonmagic.com/")[ポリゴンマジック株式会社]],
  [他参加者], [夜桜のあ（第2部に、柚子花・馬車道はげみ）],
  [公式リンクなど], [#link("https://prtimes.jp/main/html/rd/p/000000011.000034708.html")["VOFFクリスマスSP"12月21日1夜限りVTuberコラボカフェを原宿LiQumuにて開催 -- PRTIMES.jp], #link("https://x.com/v4_account/status/1202484664654450688")[公式Twitter（`@v4_account`）]],
  [SNSタグ], "twitter: #VOFFクリスマスSP"
)
