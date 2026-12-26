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

// 点を順に通る、なめらかな閉じた形（Catmull-Rom 曲線）。pts は (x, y) の長さの並び
#let _blob(pts, fill: black) = {
  let n = pts.len()
  let at(i) = pts.at(calc.rem(i + n, n))
  let ctrl(a, b, c, sign) = range(2).map(k => b.at(k) + sign * (c.at(k) - a.at(k)) / 6)
  curve(fill: fill, curve.move(at(0)),
    ..range(n).map(i => curve.cubic(ctrl(at(i - 1), at(i), at(i + 1), 1), ctrl(at(i), at(i + 1), at(i + 2), -1), at(i + 1))),
    curve.close(mode: "straight"))
}

// ファンマーク（🌸🐾）：縁取りのない桜に、足あとが2つ。1つは左下の花びらの上、もう1つはその外側
//   r: 桜の半径。箱の大きさは桜の分だけで、外側の足あとは左下にはみ出す（左へ 0.35r、下へ 0.3r ほど）
//   paw-fill: 花びらの上の足あとの色  trail: 外側の足あとの色（auto なら paw-fill と同じ。none で描かない）
#let fanmark(r, fill: rgb("#ffaee0"), paw-fill: rgb("#3d3332"), trail: auto) = box(width: 2 * r, height: 2 * r, {
  // 座標は桜の中心を (0, 0)、半径を 1 とする
  let P(x, y) = _pt((x, y), r)
  for i in range(5) {
    let Q(x, y) = _pt(_rot((x, y), i * 72deg), r)
    place(top + left, curve(fill: fill, stroke: (paint: fill, thickness: r * 0.01, join: "round"),
      curve.move(Q(0, 0)),
      curve.line(Q(-0.36, -0.5)),
      curve.cubic(Q(-0.46, -0.8), Q(-0.4, -0.96), Q(-0.18, -1.02)),
      curve.cubic(Q(-0.1, -1.04), Q(-0.06, -0.98), Q(0, -0.91)),
      curve.cubic(Q(0.06, -0.98), Q(0.1, -1.04), Q(0.18, -1.02)),
      curve.cubic(Q(0.4, -0.96), Q(0.46, -0.8), Q(0.36, -0.5)),
      curve.close(mode: "straight")))
  }
  // 花びらの付け根のすき間を埋める
  place(top + left, dx: 0.4 * r, dy: 0.4 * r, circle(radius: 0.6 * r, fill: fill))
  // 足あと。pad: 大きな肉球の輪郭、toes: 指の (中心x, 中心y, 横の半径, 縦の半径, 傾き)
  let footprint(color, pad, toes) = {
    place(top + left, _blob(pad.map(((x, y)) => P(x, y)), fill: color))
    for (x, y, a, b, angle) in toes {
      let (cx, cy) = P(x, y)
      place(top + left, dx: cx - a * r, dy: cy - b * r, rotate(angle, ellipse(width: 2 * a * r, height: 2 * b * r, fill: color)))
    }
  }
  footprint(paw-fill,
    ((-0.47, 0.435), (-0.38, 0.515), (-0.335, 0.695), (-0.41, 0.79), (-0.54, 0.725), (-0.7, 0.71), (-0.765, 0.635), (-0.72, 0.545), (-0.59, 0.465)),
    ((-0.705, 0.412, 0.056, 0.07, 25deg), (-0.574, 0.311, 0.067, 0.1, 8deg), (-0.383, 0.311, 0.071, 0.105, 4deg), (-0.257, 0.489, 0.067, 0.097, 12deg)))
  let trail = if trail == auto { paw-fill } else { trail }
  if trail != none {
    footprint(trail,
      ((-1.02, 0.89), (-0.91, 0.935), (-0.785, 1.03), (-0.85, 1.12), (-0.965, 1.195), (-1.09, 1.28), (-1.175, 1.215), (-1.175, 1.07), (-1.15, 0.935)),
      ((-1.104, 0.787, 0.07, 0.085, -40deg), (-0.887, 0.804, 0.065, 0.08, -40deg), (-1.26, 0.917, 0.066, 0.083, -12deg), (-1.287, 1.135, 0.056, 0.083, -8deg)))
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
