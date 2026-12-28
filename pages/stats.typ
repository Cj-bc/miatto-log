// 配信の統計。data/segments.typ（Notion の「配信区間」「配信コンテンツ」）から集計する。
#import "../theme.typ": frame as theme-frame, p, tint, sakura, sparkle, paw, star, crescent, magic-circle, sitting-cat, witch-hat, tile-stripe
#import "../data/segments.typ": by-content, by-year, total-seconds, participatory-seconds, archive-count, dates

// ---------- 設定 ----------
// ランキングに出す件数（残りは「ほか N コンテンツ」にまとめる）
#let ranking-count = 15

// ---------- 部品 ----------

// 秒 → 「12時間34分」。単位は小さく
#let hm(s, unit-size: 0.62em) = {
  let h = calc.quo(s, 3600)
  let m = calc.quo(calc.rem(s, 3600), 60)
  let u(t) = text(size: unit-size, weight: "regular", t)
  if h > 0 [#h#u[時間]#m#u[分]] else [#m#u[分]]
}
#let percent(a, b) = if b == 0 { "0%" } else { str(calc.round(a / b * 100, digits: 1)) + "%" }
#let ymd(d) = if d == none { "—" } else { d.display("[year].[month].[day]") }

// 棒の塗り。ソロ＝桜の地、参加型＝ラベンダーの斜線（一色刷りでも模様で分かる）
#let solo-fill = tint(p.sakura, amount: 15%)
#let party-fill = tile-stripe(tint(p.lavender, amount: 30%), p.ink.lighten(20%))

// 順位のしるし。1〜3位は色だけでなく形（星・桜・肉球）でも区別する
#let rank-badge(n, size: 9pt) = {
  let (fill, icon) = if n == 1 { (p.gold, star(size * 0.32, fill: p.on-ink)) }
    else if n == 2 { (p.lavender, sakura(size * 0.32, fill: p.paper, stroke: 0.4pt + p.ink)) }
    else if n == 3 { (p.sakura, paw(size * 0.3, fill: p.ink)) }
    else { (none, none) }
  box(width: size * 2, height: size * 2, baseline: size * 0.45, {
    if fill == none {
      place(center + horizon, text(size: size * 0.9, weight: "bold", fill: p.ink.lighten(25%), str(n)))
    } else {
      place(circle(radius: size, fill: fill, stroke: 0.8pt + p.ink))
      place(center + horizon, dy: -size * 0.05, text(size: size * 0.95, weight: "bold", fill: p.ink, str(n)))
      place(top + right, dx: size * 0.25, dy: -size * 0.25, icon)
    }
  })
}

// 数字のカード（概要の 4 つ並び）
#let kpi(icon, label, value, note) = block(width: 100%, stroke: 0.8pt + p.ink, radius: 4pt, fill: p.card,
  inset: (x: 8pt, y: 7pt), {
  set par(first-line-indent: 0pt, leading: 0.4em)
  text(size: 7pt, weight: "bold", tracking: 0.5pt)[#box(baseline: 0pt, icon) #h(2pt) #label]
  v(4pt)
  text(size: 17pt, weight: "bold", value)
  v(2pt)
  text(size: 6.5pt, fill: p.ink.lighten(25%), note)
})

// 割合の帯（ソロ／参加型）
#let split-bar(e, height: 7pt) = {
  let solo = e.seconds - e.participatory-seconds
  box(width: 100%, height: height, stroke: 0.6pt + p.ink, radius: 1.5pt, clip: true, {
    stack(dir: ltr,
      if solo > 0 { box(width: solo / e.seconds * 100%, height: 100%, fill: solo-fill) },
      if e.participatory-seconds > 0 { box(width: e.participatory-seconds / e.seconds * 100%, height: 100%, fill: party-fill) },
    )
  })
}

#let legend = {
  set text(size: 7pt)
  let sw(f) = box(width: 14pt, height: 6pt, baseline: 0pt, stroke: 0.6pt + p.ink, radius: 1pt, fill: f)
  [#sw(solo-fill) ソロ #h(10pt) #sw(party-fill) 参加型]
}

// ---------- 本文 ----------

= 配信のきろく

#let first-date = dates.first()
#let last-date = dates.last()

これまでの配信で「なにを」「どのくらい」配信してきたかを、配信の区間ごとに数えてまとめました。ひとつの配信の中で雑談からゲームに移ったようなときは、それぞれのコンテンツに分けて数えています。

#align(right, text(size: 7.5pt, fill: p.ink.lighten(25%))[
  集計の対象：記録済みの配信 #archive-count 本（#ymd(first-date) 〜 #ymd(last-date)）
])

#grid(columns: (1fr,) * 4, column-gutter: 6pt,
  kpi(crescent(3pt, fill: p.gold, bg: p.card), [ぜんぶの配信時間], [#calc.round(total-seconds / 3600)#text(size: 0.5em)[時間]],
    [1本あたり #hm(calc.quo(total-seconds, archive-count), unit-size: 1em)]),
  kpi(paw(3pt, fill: p.ink), [配信した本数], [#archive-count#text(size: 0.5em)[本]],
    [区間にすると #by-content.map(e => e.streams).sum() 区間]),
  kpi(sakura(3pt, fill: p.sakura, stroke: 0.4pt + p.ink), [コンテンツの種類], [#by-content.len()#text(size: 0.5em)[種]],
    [ゲーム・雑談・歌枠など]),
  kpi(sparkle(3pt, fill: p.ink), [参加型の配信時間], [#percent(participatory-seconds, total-seconds).replace("%", "")#text(size: 0.5em)[%]],
    [#hm(participatory-seconds, unit-size: 1em) が参加型]),
)

== いちばん配信されたコンテンツ

#let (first, second, third) = by-content.slice(0, 3)

// 1 位：大きなカード
#block(width: 100%, breakable: false, above: 1.2em, stroke: 1pt + p.ink, radius: 6pt, fill: p.card, {
  set par(first-line-indent: 0pt)
  block(radius: 6pt, clip: true, grid(columns: (90pt, 1fr), fill: (x, y) => if x == 0 { tint(p.gold, amount: 70%) },
    // 左：魔法陣の上に星と「1」
    grid.cell(align: center + horizon, inset: 10pt, box(width: 64pt, height: 64pt, {
      place(magic-circle(32pt, ink: p.ink, bg: p.paper))
      place(center + horizon, dy: 2pt, text(size: 30pt, weight: "bold", "1"))
      place(top + center, dy: -7pt, star(7pt, fill: p.gold, stroke: 0.7pt + p.ink))
    })),
    grid.cell(inset: (x: 14pt, y: 11pt), {
      text(size: 7pt, weight: "bold", tracking: 2pt)[No.1 #h(4pt) MOST STREAMED]
      v(2pt)
      text(size: 20pt, weight: "bold", first.name)
      v(4pt)
      grid(columns: (auto, auto, 1fr), column-gutter: 16pt, row-gutter: 3pt,
        text(size: 7pt)[累計], text(size: 7pt)[配信回数], text(size: 7pt)[ぜんたいに占める割合],
        text(size: 15pt, weight: "bold", hm(first.seconds)),
        text(size: 15pt, weight: "bold")[#first.streams#text(size: 0.62em, weight: "regular")[回]],
        text(size: 15pt, weight: "bold", percent(first.seconds, total-seconds)),
      )
      v(4pt)
      split-bar(first)
      v(1pt)
      text(size: 7pt, fill: p.ink.lighten(25%))[
        #ymd(first.first) 〜 #ymd(first.last) #h(1fr) 参加型 #percent(first.participatory-seconds, first.seconds)
      ]
    }),
  ))
  place(top + right, dx: 8pt, dy: -10pt, sakura(8pt, fill: p.sakura, stroke: 0.6pt + p.ink))
  place(top + right, dx: -12pt, dy: -6pt, sparkle(4pt, fill: p.gold))
})

// 2・3 位：小さなカードを並べる
#let runner-up(n, e) = block(width: 100%, breakable: false, stroke: 0.8pt + p.ink, radius: 5pt, fill: p.card,
  inset: (x: 10pt, y: 8pt), {
  set par(first-line-indent: 0pt)
  grid(columns: (auto, 1fr), column-gutter: 8pt, align: horizon,
    rank-badge(n, size: 11pt),
    {
      text(size: 12pt, weight: "bold", e.name)
      linebreak()
      text(size: 11pt, weight: "bold", hm(e.seconds))
      h(6pt)
      text(size: 7.5pt)[#e.streams 回 ・ #percent(e.seconds, total-seconds)]
    })
  v(2pt)
  split-bar(e, height: 5pt)
})
#grid(columns: (1fr, 1fr), column-gutter: 8pt, runner-up(2, second), runner-up(3, third))

#align(right, legend)

// 編纂者のひとこと（本文はあとで書く）
#v(1fr)
#align(center, theme-frame(title: [ひとこと], width: 90%)[
  #set par(first-line-indent: 0pt)
  #text(fill: p.ink.lighten(30%))[（ここに編纂者のコメント。例：「参加型スプラは毎回わちゃわちゃしていて楽しかった……」など）]
])

#pagebreak()

== コンテンツ別の配信時間

#text(size: 8pt)[配信時間の長い順に上位 #ranking-count コンテンツ。棒の長さは 1 位を基準にしています。] #h(1fr) #legend

#let top = by-content.slice(0, calc.min(ranking-count, by-content.len()))
#let rest = by-content.slice(top.len())
#let max-seconds = top.first().seconds

#block(above: 0.8em, {
  set par(first-line-indent: 0pt)
  grid(
    columns: (20pt, 10.5em, 1fr, 5.6em, 2.6em),
    column-gutter: 5pt,
    row-gutter: 0pt,
    align: (center + horizon, left + horizon, left + horizon, right + horizon, right + horizon),
    inset: (y: 3.2pt),
    // 見出し行
    [], text(size: 6.5pt, weight: "bold")[コンテンツ], [],
    text(size: 6.5pt, weight: "bold")[配信時間], text(size: 6.5pt, weight: "bold")[回数],
    grid.hline(stroke: 0.8pt + p.ink),
    ..top.enumerate().map(((i, e)) => {
      let n = i + 1
      (
        rank-badge(n, size: if n <= 3 { 7pt } else { 6.5pt }),
        text(size: 8.5pt, weight: if n <= 3 { "bold" } else { "regular" }, e.name),
        // 棒：ソロ＋参加型を積み上げ
        box(width: e.seconds / max-seconds * 100%, height: 9pt, {
          stack(dir: ltr,
            box(width: (e.seconds - e.participatory-seconds) / e.seconds * 100%, height: 100%,
              fill: solo-fill, stroke: 0.6pt + p.ink),
            if e.participatory-seconds > 0 {
              box(width: e.participatory-seconds / e.seconds * 100%, height: 100%, fill: party-fill, stroke: 0.6pt + p.ink)
            },
          )
          // 1 位の棒の先にきらめき
          if n == 1 { place(right + horizon, dx: 7pt, sparkle(3pt, fill: p.gold)) }
        }),
        text(size: 8.5pt, weight: "bold", hm(e.seconds)),
        text(size: 7.5pt)[#e.streams 回],
      )
    }).flatten(),
    grid.hline(stroke: (paint: p.ink, thickness: 0.5pt, dash: "loosely-dotted")),
    [], grid.cell(colspan: 2, text(size: 8pt)[ほか #rest.len() コンテンツ]),
    text(size: 8.5pt, weight: "bold", hm(rest.map(e => e.seconds).sum(default: 0))),
    text(size: 7.5pt)[#rest.map(e => e.streams).sum(default: 0) 回],
    grid.hline(stroke: 0.8pt + p.ink),
  )
})

== 年ごとの配信時間

#text(size: 8pt)[その年にいちばん長く配信したコンテンツも添えています。]

#let max-year = calc.max(..by-year.map(y => y.seconds))
#block(above: 0.8em, {
  set par(first-line-indent: 0pt)
  grid(
    columns: (3em, 1fr, 5.6em, 12.5em),
    column-gutter: 6pt,
    align: (left + horizon, left + horizon, right + horizon, left + horizon),
    inset: (y: 4pt),
    ..by-year.map(y => (
      text(size: 9pt, weight: "bold", y.year),
      box(width: y.seconds / max-year * 100%, height: 10pt, radius: (right: 5pt), fill: tint(p.lavender, amount: 25%),
        stroke: 0.6pt + p.ink,
        // その年の 1 位が占める分を桜色で重ねる
        place(left, box(width: y.top-seconds / y.seconds * 100%, height: 100%, radius: (right: 0pt), fill: solo-fill, stroke: (right: 0.6pt + p.ink)))),
      text(size: 8.5pt, weight: "bold", hm(y.seconds)),
      text(size: 7.5pt)[#box(baseline: 0pt, crescent(2.5pt, fill: p.gold, bg: p.paper)) #y.top（#percent(y.top-seconds, y.seconds)）],
    )).flatten(),
  )
})
#align(right, text(size: 7pt)[
  #box(width: 14pt, height: 6pt, baseline: 0pt, stroke: 0.6pt + p.ink, fill: solo-fill) その年の 1 位 #h(10pt)
  #box(width: 14pt, height: 6pt, baseline: 0pt, stroke: 0.6pt + p.ink, fill: tint(p.lavender, amount: 25%)) それ以外
])

#pagebreak()

== ぜんぶのコンテンツ

#text(size: 8pt)[配信したコンテンツの一覧です（配信時間の長い順）。]

#block(above: 0.8em, {
  set par(first-line-indent: 0pt)
  set text(size: 7.5pt)
  let half = calc.ceil(by-content.len() / 2)
  let col(items, offset) = grid(
    columns: (2em, 1fr, auto, 2.4em),
    column-gutter: 4pt,
    align: (right, left, right, right),
    inset: (y: 2.2pt),
    stroke: (x, y) => (bottom: (paint: p.ink.lighten(55%), thickness: 0.3pt, dash: "densely-dotted")),
    ..items.enumerate().map(((i, e)) => (
      text(fill: p.ink.lighten(30%), str(offset + i + 1)),
      e.name,
      text(weight: "bold", hm(e.seconds, unit-size: 0.85em)),
      [#e.streams 回],
    )).flatten(),
  )
  grid(columns: (1fr, 1fr), column-gutter: 14pt,
    col(by-content.slice(0, half), 0), col(by-content.slice(half), half))
})
