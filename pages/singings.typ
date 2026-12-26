#import "../lib.typ": displayLink, displayLinks
#import "../data/streams.typ": coverSongs, stream-key

// 曲ごとのひとまとまり（見出し・カード・制作者の表・説明）。途中でページをまたがせない
#let song(body) = block(width: 100%, breakable: false, above: 1.7em, body)

= おうた

めちゃくちゃ歌に力を入れて活動しているわけではありませんでしたが、歌を歌うのもすきな子です。配信中ふとした時によく口ずさんでいます。

ちゃんと感情がこもっていたり、面白かったり、かわいかったり、かっこよかったり、色々な魅力をみることができます。

ゆるゆるとした歌枠を取ることが多く、ふにゃふにゃしてる時も多々あります。「歌ったことないけど歌いたいので！」と歌うこともしばしば#footnote[個人的にはこういう緩いのもとても好きなんですけどね。歌詞が抜けたときとかに、そのまま曲に乗せながら喋るのが特に好きです。これはオタクの独り言。]。
しかし、曲によってはちゃんと表現したいと練習をして、でも上手く歌えず…としょぼんとしている時もあるくらいには歌と向き合ってもいます。

== オリジナル曲

みあのあ姉妹での曲が2曲、ソロ曲が1曲で計3曲あります。

#song[
=== 桜色Confiserie

#displayLink("https://youtu.be/6JYwdhN4-QQ?si=K_r_qO7G9s6pn3vV", "桜色Confiserie", "")

#table(columns: 2,
[作詞・作曲], [高級パン専門店],
[イラスト], [nasii],
[動画], [Aizawa Lua],
)

みあのあ姉妹での初のオリジナル曲の1曲目です。VTuberオリ曲コンピにて制作された曲の1つです。
]

#song[
=== Magical Candy life

#displayLink("https://youtu.be/tAw0UV6bKRU?si=j7jEsuZwwbfLnI9t", "Magical Candy life", "")

#table(columns: 2,
[作詞・作曲], [さがはじめ],
[イラスト], [Ryuka],
[動画], [Aizawa Lua],
)

みあのあ姉妹での初のオリジナル曲の2曲目です。桜色Confiserieと同様、VTuberオリ曲コンピにて制作されました。
]


#song[
=== Blooming Magic

#table(columns: 2,
[作詞・作曲・編曲], link("https://sites.google.com/view/shikaku-dot-works")[シカクドット],
)

2020年のVTuberオリ曲コンピ『ALLELOSPHERE』の収録曲です。

コール＆レスポンスのある元気な曲！2番の冒頭のラップも注目な曲です。
とっとぅるとぅるる〜♪#footnote["よぅよぅ元気でやってる？"のとこで別にちょっと泣いたりしてないよ]

残念ながらストリーミングはいつの間にか止まっており、公式の動画等はないため、現在聴けるのは歌枠の中or物理で買っていたリスナーを捕まえるしかありません#footnote[私はストリーミングで聞いていたのでいつの間にか聞けなくなりました。ストリーミングは悪…みんなはちゃんと物理媒体を買おうな…]。 1番だけはここで聴けます#footnote[これを執筆していて、2番以降はどこの枠にも無さそうなことに気がついてびっくりしています。まじで…いい曲なんだ…ほんとに……]↓

#displayLink("https://www.youtube.com/live/w_DPLjQYHbo", "Blooming Magic（1番）", "", t: "1:18:17")
]

あとはオタクの心のなかに

== 歌ってみた動画系

// 題はカードに出るので、見出しは付けない
// まだNotionの配信データにない外部チャンネルの歌唱参加。後のエクスポートで追加されたら二重掲載しない。
#let extra-cover-songs = if coverSongs.any(song => stream-key(song.URL) == "qyChJU2kw7c") { () } else { (
  (url: "https://www.youtube.com/watch?v=qyChJU2kw7c", title: "Blessing（VTuber59人合唱）", credit: "2021.10.31 / 夕月ティア"),
) }
#displayLinks(..coverSongs.map(song => (url: song.URL, title: song.名前)), ..extra-cover-songs)


== 歌枠 Pickup!

編纂者の独断と偏見（と趣味）で歌枠からピックアップ

=== かわいい部門: ビーストダンス

#displayLink("https://www.youtube.com/live/puJkwbEIll4", "ビーストダンス", "がおがおがおがおがおがおがお！")
