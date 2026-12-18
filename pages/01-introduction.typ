#import "../data/relations.typ"
#import "../theme.typ"
#import "../sources.typ": src

= 夜桜みあ

#quote(attribution: "夜桜みあ")[
自己紹介セリフ
]

セリーシア王国にあるセリーシア王国立​​Lumière voilée(ルミエール ヴォアレ)魔法学校に通っていた魔法使い見習いの女の子。
魔法学校の課題として、妹の夜桜のあちゃんと一緒に配信活動をしていました。
魔法学校を無事卒業し、活動も終了した…のですが…？

== 基本情報

#table(
  columns: 2,

  [身長], [147.3cm],
  [誕生日], [6月3日],
  [ファン名称], [黒猫さん（夜桜のあちゃんと共通）],
  [ファンマーク], [#box(baseline: 25%, height: 0.9em, theme.fanmark(0.65em, fill: theme.p.sakura, paw-fill: theme.p.ink)) （夜桜のあちゃんと共通）],
)

== 主な活動内容

YouTubeを中心に、IRIAMやTwitterのSpaceなどでも配信を行っていました。ほんの数回程度ですが、hakunaやツイキャス等での配信も行っていました。
雑談やゲームをメインに活動し、たまに歌枠を取っていました。
雑談とスプラを特に得意としています。

== どんな子？

無限に雑談が出来る上に無限に雑談が面白い子。声がとにかくかわいい。動きもとにかくかわいい。ふんわりしていそうなお声の持ち主だが、かっこいい声まで出るので侮れない。
おふざけもしつつ

かわいい女の子が好き。
とはいえ、名取さな（さん）などは配信者としての尊敬などを大きく寄せている模様。

好きなポケモン:
- ギラティナ
- ダークライ（#src("vgGJraJfCv0", t: "1:03:18")）

- ムーンライト#src("vgGJraJfCv0", t: "1:27:14")

- 未確認で進行形、ましろ#src("vgGJraJfCv0", t: "1:38:26")

トリコ
食卓のソーマ

== 活動終了後

活動は終了したものの、極稀にツイートをしたり他枠に顔を出したりしています。
名取さなさんのイベントがあった際、確率で馬車道はげみちゃんの感想配信枠に参加することがあります。はげみちゃん曰く「毎回蘇生している」らしい。

=== グループ・ユニット

#for unit in relations.units.values().sorted(by: (a, b) => a.since < b.since) {
  block(breakable: false)[
    ==== #unit.name

    #table(
      columns: 2,
      [メンバー], unit.members.join(", "),
      [開始時], unit.since.display(),
    )

    #unit.description
  ]
}

