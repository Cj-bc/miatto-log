// 図形モチーフ（星・きらめき・桜・肉球・黒猫・三角帽子・三日月・魔法陣・模様）
#let _rot(p, a) = (p.at(0) * calc.cos(a) - p.at(1) * calc.sin(a), p.at(0) * calc.sin(a) + p.at(1) * calc.cos(a))
#let _pt(p, r) = (r + p.at(0) * r, r + p.at(1) * r)

#let star(r, fill: black, stroke: none) = polygon(fill: fill, stroke: stroke,
  ..range(10).map(i => {
    let a = -90deg + i * 36deg
    let rr = if calc.even(i) { r } else { r * 0.42 }
    (r + rr * calc.cos(a), r + rr * calc.sin(a))
  }))
#let sparkle(r, fill: black) = polygon(fill: fill,
  ..range(8).map(i => {
    let a = -90deg + i * 45deg
    let rr = if calc.even(i) { r } else { r * 0.22 }
    (r + rr * calc.cos(a), r + rr * calc.sin(a))
  }))

// 桜の花びら1枚（中心(0,0)から上向き、先端に切れ込み）を角度 a 回転
#let _petal(r, a) = {
  let P(x, y) = _pt(_rot((x, y), a), r)
  (
    curve.move(P(0, 0)),
    curve.cubic(P(-0.42, -0.35), P(-0.42, -0.95), P(-0.12, -1.0)),
    curve.line(P(0, -0.82)),
    curve.line(P(0.12, -1.0)),
    curve.cubic(P(0.42, -0.95), P(0.42, -0.35), P(0, 0)),
    curve.close(),
  )
}
#let sakura(r, fill: rgb("#ffb7cf"), stroke: 0.6pt + black, center: none) = box(width: 2 * r, height: 2 * r, {
  for i in range(5) { place(curve(fill: fill, stroke: stroke, .._petal(r, i * 72deg))) }
  place(dx: r * 0.8, dy: r * 0.8, circle(radius: r * 0.2, fill: if center == none { stroke.paint } else { center }))
})
#let petal(r, fill: rgb("#ffb7cf"), stroke: 0.5pt + black, angle: 20deg) = box(width: 2 * r, height: 2 * r,
  place(dy: r * 0.5, curve(fill: fill, stroke: stroke, .._petal(r, angle))))

// 肉球
#let paw(r, fill: black) = box(width: 2 * r, height: 2 * r, {
  place(dx: r * 0.45, dy: r * 0.85, ellipse(width: r * 1.1, height: r * 0.95, fill: fill))
  for (x, y) in ((0.05, 0.55), (0.45, 0.12), (1.05, 0.12), (1.45, 0.55)) {
    place(dx: x * r, dy: y * r, ellipse(width: r * 0.5, height: r * 0.62, fill: fill))
  }
})

// 猫の顔（耳つき）
#let cat-head(r, fill: black, eye: white) = box(width: 2 * r, height: 2 * r, {
  place(polygon(fill: fill, (0.1 * r, 0.25 * r), (0.2 * r, 1.0 * r), (0.85 * r, 0.6 * r)))
  place(polygon(fill: fill, (1.9 * r, 0.25 * r), (1.8 * r, 1.0 * r), (1.15 * r, 0.6 * r)))
  place(dx: 0.15 * r, dy: 0.45 * r, ellipse(width: 1.7 * r, height: 1.45 * r, fill: fill))
  place(dx: 0.55 * r, dy: 0.95 * r, ellipse(width: 0.3 * r, height: 0.38 * r, fill: eye))
  place(dx: 1.15 * r, dy: 0.95 * r, ellipse(width: 0.3 * r, height: 0.38 * r, fill: eye))
})

// おすわり黒猫（後ろ姿気味のシルエット）  h: 高さ
//   tilt: 首のかしげ角度（正で右回り）。首の付け根を中心に頭だけ回す
#let sitting-cat(h, fill: black, eye: white, hat: none, tilt: 0deg) = box(width: h * 0.95, height: h, {
  let u = h / 10
  // しっぽ
  place(curve(stroke: (paint: fill, thickness: u * 0.9, cap: "round"),
    curve.move((5.2 * u, 9.3 * u)), curve.cubic((9.5 * u, 9.8 * u), (9.8 * u, 6.0 * u), (8.3 * u, 4.6 * u))))
  // からだ
  place(dx: 0.8 * u, dy: 4.2 * u, ellipse(width: 5.6 * u, height: 5.6 * u, fill: fill))
  // あたま
  place(dx: 0.6 * u, dy: 1.2 * u, rotate(tilt, origin: center + bottom, cat-head(3 * u, fill: fill, eye: eye)))
  if hat != none { place(dx: 0.9 * u, dy: -2.6 * u, hat) }
})

// 三角帽子
#let witch-hat(w, fill: black, band: rgb("#ffb7cf")) = box(width: w, height: w * 0.9, {
  place(polygon(fill: fill, (w * 0.18, w * 0.75), (w * 0.62, 0pt), (w * 0.52, w * 0.18), (w * 0.82, w * 0.75)))
  place(dy: w * 0.66, ellipse(width: w, height: w * 0.22, fill: fill))
  place(dx: w * 0.22, dy: w * 0.6, rect(width: w * 0.56, height: w * 0.08, fill: band))
})

// 三日月
#let crescent(r, fill: black, bg: white) = box(width: 2 * r, height: 2 * r, {
  place(circle(radius: r, fill: fill))
  place(dx: r * 0.55, dy: -r * 0.2, circle(radius: r * 0.85, fill: bg))
})

#let magic-circle(r, ink: black, bg: white) = box(width: 2 * r, height: 2 * r, {
  place(circle(radius: r, fill: bg, stroke: 1.2pt + ink))
  place(dx: r * 0.12, dy: r * 0.12, circle(radius: r * 0.88, stroke: (paint: ink, thickness: 0.5pt, dash: "densely-dotted")))
  place(dx: r * 0.25, dy: r * 0.25, star(r * 0.75, fill: none, stroke: 0.6pt + ink))
})

#let tile-stripe(c, ink) = tiling(size: (5pt, 5pt), {
  place(rect(width: 5pt, height: 5pt, fill: c))
  place(line(start: (0pt, 5pt), end: (5pt, 0pt), stroke: 1.2pt + ink))
})
#let tile-dot(c, ink) = tiling(size: (5pt, 5pt), {
  place(rect(width: 5pt, height: 5pt, fill: c))
  place(dx: 1.5pt, dy: 1.5pt, circle(radius: 1pt, fill: ink))
})

// ファンマーク（🌸🐾）：縁取りのない桜の、左下の花びらに肉球。外側に薄い足あとがひとつ続く
//   r: 桜の半径  trail: 外側の足あとの色（none で描かない）
#let fanmark(r, fill: rgb("#ffaee0"), paw-fill: rgb("#3d3332"), trail: none) = box(width: 2 * r, height: 2 * r, {
  // 花びらを太らせるため、少し大きめの桜を重ねて切れ込みの縁を消す
  place(sakura(r, fill: fill, stroke: 1.2pt + fill, center: fill))
  place(dx: r * 0.55, dy: r * 0.55, circle(radius: r * 0.45, fill: fill))
  // 左下の花びら（216°方向）の上に肉球
  let a = 216deg - 90deg
  let d = r * 0.6
  place(dx: r + d * calc.cos(a) - r * 0.3, dy: r + d * calc.sin(a) - r * 0.3,
    rotate(-25deg, paw(r * 0.32, fill: paw-fill)))
  if trail != none {
    let d2 = r * 1.35
    place(dx: r + d2 * calc.cos(a) - r * 0.3, dy: r + d2 * calc.sin(a) - r * 0.18,
      rotate(-40deg, paw(r * 0.3, fill: trail)))
  }
})

// 角が内側に丸くえぐれた細い枠（ラベル・額縁風）
#let notched-frame(w, h, r: 6mm, paint: black, thickness: 0.8pt) = box(width: w, height: h, {
  let k = 0.552
  place(curve(stroke: (paint: paint, thickness: thickness, join: "round"),
    curve.move((r, 0pt)),
    curve.line((w - r, 0pt)),
    curve.cubic((w - r, k * r), (w - k * r, r), (w, r)),
    curve.line((w, h - r)),
    curve.cubic((w - k * r, h - r), (w - r, h - k * r), (w - r, h)),
    curve.line((r, h)),
    curve.cubic((r, h - k * r), (k * r, h - r), (0pt, h - r)),
    curve.line((0pt, r)),
    curve.cubic((k * r, r), (r, k * r), (r, 0pt)),
    curve.close(mode: "straight"),
  ))
})
