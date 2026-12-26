#import "../data/events-meta.typ"

#let details = (
  vtuberland2019: [
    VTUBER LAND 2019は、2019年9月14日〜2019年10月26日によみうりランドで行われたイベントです。前年2018年の開催に続いて行われ、「upd8」「IRIAM」「ホロライブ」「.LIVE」「にじさんじ」の５グループ毎に期間を分けて開催されました。
    このうち、2019年9月23日〜10月3日(うち10月2日3日は休館日)に行われていた「IRIAM week」に参加していました。

    ホールイベント、大観覧車、プテラサイクルとコラボしていました。
    初日9月23日のホールイベントの際はプレイパーク&スポーツスタジアム横あたりに囚われていた。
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
