// 見た目の部品。すべて palette (p) と kinds を受け取って描く。
#import "motifs.typ": *

#let md(d) = d.display("[month padding:none]/[day padding:none]")
// 左の列の日付。「/」が縦にそろうように、月は右寄せ・日は左寄せで、どちらも2桁分の幅に置く
#let date-label(d) = context {
  let w = measure[00].width
  box(width: w, align(right, d.display("[month padding:none]")))
  [/]
  box(width: w, align(left, d.display("[day padding:none]")))
}
#let span-days(e) = int((e.end - e.date).days()) + 1

#let resolve-color(p, c) = if type(c) == str { p.at(c) } else { c }
#let kind-of(kinds, k) = {
  assert(k in kinds, message: "timeline: 未知の kind です: " + repr(k) + "（使えるもの: " + kinds.keys().join(", ") + "）")
  kinds.at(k)
}
#let kind-color(p, kinds, k) = resolve-color(p, kind-of(kinds, k).color)

#let icon(p, kinds, k, s) = {
  let name = kind-of(kinds, k).icon
  let c = kind-color(p, kinds, k)
  if name == "star" { star(s, fill: p.ink) }
  else if name == "sakura" { sakura(s, fill: c, stroke: 0.7pt + p.ink) }
  else if name == "paw" { paw(s, fill: p.ink) }
  else if name == "cat" { cat-head(s, fill: p.ink, eye: p.paper) }
  else { panic("timeline: 未知の icon です: " + repr(name)) }
}

#let band-paint(p, kinds, k) = {
  let name = kind-of(kinds, k).pattern
  let c = kind-color(p, kinds, k)
  if name == "stripe" { tile-stripe(c, p.ink) }
  else if name == "dot" { tile-dot(c, p.ink) }
  else { c }
}

#let tag(p, kinds, k) = box(fill: kind-color(p, kinds, k).lighten(55%), stroke: 0.6pt + p.ink, radius: 99pt,
  inset: (x: 5pt, y: 2pt), baseline: 2pt,
  [#box(baseline: 0pt, icon(p, kinds, k, 3pt)) #text(size: 7pt, weight: "bold", kind-of(kinds, k).label)])

// 参照ハンコ。ref はラベル（ページ番号を自動表示）か、任意のコンテンツ。
#let stamp(p, ref) = {
  let face(body) = box(rotate(-7deg, box(stroke: 1.2pt + p.ink, radius: 3pt, inset: 1.5pt,
    box(stroke: 0.5pt + p.ink, radius: 2pt, inset: (x: 4pt, y: 2pt),
      text(size: 7.5pt, weight: "bold")[#box(baseline: 1pt, paw(3.5pt, fill: p.ink)) #body へ #box(sparkle(3pt, fill: p.ink))]))))
  if type(ref) == label {
    context {
      let found = query(ref)
      if found.len() > 0 {
        let loc = found.first().location()
        link(loc, face[p.#counter(page).at(loc).first()])
      }
    }
  } else { face(ref) }
}

#let has-desc(e) = e.desc not in (none, "", [])

#let body(p, kinds, e, extra: none) = [
  #if kind-of(kinds, e.kind).at("tag", default: true) or extra != none [
    #tag(p, kinds, e.kind) #extra
    #v(-1pt)
  ]
  #text(size: 12pt, weight: "bold", e.title)#e.marks
  #if has-desc(e) [\ #text(size: 8.5pt, e.desc)]
  #if e.ref != none { linebreak(); h(1fr); stamp(p, e.ref) }
]

// 小さな出来事：枠なしの短い行。文字の1行目が、左の日付・アイコンの高さとそろう
#let compact(p, kinds, e) = block(width: 100%, inset: (left: 8pt, y: 3pt), breakable: false)[
  #text(size: 10.5pt, e.title)#e.marks
  #if has-desc(e) [\ #text(size: 8.5pt, e.desc)]
  #if e.ref != none { linebreak(); h(1fr); stamp(p, e.ref) }
]

// 種類の凡例
#let legend(p, kinds) = block(above: 0pt, below: 0pt, text(size: 8.5pt,
  kinds.keys().map(k => box[#box(baseline: 1.5pt, icon(p, kinds, k, 4.5pt)) #kind-of(kinds, k).label]).join(h(14pt))))

// 単発イベントのカード
#let card(p, kinds, e) = block(width: 100%, inset: 8pt, radius: 4pt, fill: p.card, stroke: 1pt + p.ink, breakable: false)[
  #body(p, kinds, e)
]

// 期間イベント：猫耳つき半券のチケット
#let ticket(p, kinds, e, pass-label) = block(breakable: false, grid(columns: (1fr, 54pt),
  fill: (x, y) => if x == 1 { p.ink } else { p.card },
  stroke: (x, y) => if x == 0 { 1pt + p.ink } else { (left: (paint: p.on-ink, thickness: 1.2pt, dash: "dashed"), rest: 1pt + p.ink) },
  inset: 8pt,
  body(p, kinds, e, extra: if pass-label != none { text(size: 6.5pt, weight: "bold", tracking: 1pt, pass-label) }),
  {
    place(top + center, dy: -16pt, box(width: 40pt, height: 9pt, {
      place(polygon(fill: p.ink, (2pt, 9pt), (6pt, 0pt), (15pt, 9pt)))
      place(polygon(fill: p.ink, (25pt, 9pt), (34pt, 0pt), (38pt, 9pt)))
    }))
    place(top + right, dx: 4pt, dy: -4pt, sparkle(4pt, fill: p.gold))
    place(bottom + center, dy: 6pt, sakura(4.5pt, fill: p.sakura, stroke: 0.5pt + p.on-ink))
    align(center + horizon, text(fill: p.on-ink, weight: "bold")[
      #text(size: 10pt, md(e.date)) \
      #text(size: 7pt)[▼ #span-days(e)日間] \
      #text(size: 10pt, md(e.end))
    ])
  },
))

// 年見出し（レール上の魔法陣と、帽子の黒猫・三日月）
#let year-mark(p) = box(width: 28pt, height: 28pt, {
  place(magic-circle(14pt, ink: p.ink, bg: p.paper))
  place(dx: 8pt, dy: 8pt, sakura(6pt, fill: p.sakura, stroke: 0.6pt + p.ink))
})
#let year-heading(p, y) = {
  v(8pt)
  box(baseline: 0pt, sitting-cat(30pt, fill: p.ink, eye: p.cat-eye, hat: witch-hat(16pt, fill: p.ink, band: p.hat-band)))
  h(6pt)
  text(size: 22pt, weight: "bold", tracking: 2pt, str(y))
  h(3pt)
  box(baseline: -12pt, crescent(5pt, fill: p.gold, bg: p.paper))
  box(baseline: -1pt, sparkle(3pt, fill: p.ink))
  box(baseline: -8pt, petal(3.5pt, fill: p.sakura, stroke: 0.5pt + p.ink, angle: 25deg))
  h(6pt)
  box(width: 1fr, line(length: 100%, stroke: (paint: p.ink, thickness: 0.8pt, dash: "loosely-dotted")))
  v(2pt)
}
