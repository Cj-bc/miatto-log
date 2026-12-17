// QR コードの描き方。マス目（encode の戻り値）を SVG にして image で置く。
//   1 つの path にまとめるので、モジュールの継ぎ目に細い隙間が出ない。

#import "../../timeline/src/motifs.typ": sakura, paw, cat-head

// str() は負の数に U+2212（−）を使うが、SVG は ASCII のハイフンしか読めない
#let _num(x) = str(calc.round(x, digits: 3)).replace("\u{2212}", "-")
#let _svg(view, body) = (
  "<svg xmlns='http://www.w3.org/2000/svg' viewBox='" + view.map(_num).join(" ") + "'>" + body + "</svg>"
)
#let _image(svg, size) = image(bytes(svg), format: "svg", width: size, height: size)

// ---------- ノーマル ----------

/// 四角いモジュールの、ふつうの QR コード。
/// 横に続く暗モジュールを 1 つの長方形にまとめて描く。
#let plain(m, size, quiet-zone, dark, light) = {
  let (n, q) = (m.size, quiet-zone)
  let d = ""
  for (y, row) in m.modules.enumerate() {
    let x = 0
    while x < n {
      if not row.at(x) { x += 1; continue }
      let s = x
      while x < n and row.at(x) { x += 1 }
      d += "M" + str(s) + " " + str(y) + "h" + str(x - s) + "v1h-" + str(x - s) + "z"
    }
  }
  let bg = if light == none { "" } else {
    let w = _num(n + 2 * q)
    "<rect x='" + _num(-q) + "' y='" + _num(-q) + "' width='" + w + "' height='" + w + "' fill='" + light.to-hex() + "'/>"
  }
  _image(_svg((-q, -q, n + 2 * q, n + 2 * q), bg + "<path fill='" + dark.to-hex() + "' d='" + d + "'/>"), size)
}

// ---------- テーマ ----------

// 中央のロゴ用に空ける正方形（モジュール数）。マス目と同じ奇数にして中央にそろえる
#let _logo-span(n, ratio) = {
  let s = calc.max(3, int(calc.round(n * ratio)))
  if calc.even(s) { s + 1 } else { s }
}

// 空ける範囲に機能パターン（型番 7 以上の中央の位置合わせパターンなど）があるか
#let _logo-fits(m, start, span) = {
  for y in range(start, start + span) {
    for x in range(start, start + span) {
      if m.function.at(y).at(x) { return false }
    }
  }
  true
}

// 位置検出パターン（7×7）・位置合わせパターン（5×5）の左上の座標
#let _finders(n) = ((0, 0), (n - 7, 0), (0, n - 7))
#let _logo-content(logo, w, p) = {
  if logo == "sakura" { sakura(w / 2, fill: p.sakura, stroke: (w / 24) + p.ink, center: p.gold) }
  else if logo == "paw" { paw(w / 2, fill: p.ink) }
  else if logo == "cat" { cat-head(w / 2, fill: p.ink, eye: p.cat-eye) }
  else { box(width: w, height: w, align(center + horizon, logo)) }
}

/// テーマに合わせた QR コード。丸いドットのモジュール、角の丸い位置検出パターン、中央にロゴ。
/// - p: 色（ink: モジュール、paper: 背景、eye: 位置検出パターンの中心、sakura / gold / cat-eye: ロゴ）
/// - logo: "sakura" | "paw" | "cat" | none | 任意の content
/// - dot: ドットの直径（モジュール 1 つに対する割合）
/// - logo-ratio: ロゴの一辺（QR コード本体の一辺に対する割合）
#let themed(m, size, quiet-zone, p, logo, dot, logo-ratio) = {
  let (n, q) = (m.size, quiet-zone)
  let ink = p.ink.to-hex()

  // ロゴの場所。機能パターンに重なるなら置かない（読めなくなるため）
  let span = _logo-span(n, logo-ratio)
  let start = calc.quo(n - span, 2)
  let show-logo = logo != none and _logo-fits(m, start, span)
  let in-logo(x, y) = show-logo and start <= x and x < start + span and start <= y and y < start + span

  let finders = _finders(n)
  let aligns = m.alignments.map(((x, y)) => (x - 2, y - 2))
  let in-box(x, y, boxes, w) = boxes.any(((bx, by)) => bx <= x and x < bx + w and by <= y and y < by + w)

  // ドット（位置検出・位置合わせパターンとロゴの場所を除く）
  let r = dot / 2
  let arc = "a" + _num(r) + " " + _num(r) + " 0 1 0 "
  let d = ""
  for (y, row) in m.modules.enumerate() {
    for (x, dark) in row.enumerate() {
      if not dark or in-logo(x, y) or in-box(x, y, finders, 7) or in-box(x, y, aligns, 5) { continue }
      // 円を半円の弧 2 つで描く
      d += "M" + _num(x + 0.5 - r) + " " + _num(y + 0.5) + arc + _num(dot) + " 0" + arc + _num(-dot) + " 0z"
    }
  }

  let rrect(x, y, w, rx, attrs) = (
    "<rect x='" + _num(x) + "' y='" + _num(y) + "' width='" + _num(w) + "' height='" + _num(w) +
      "' rx='" + _num(rx) + "' " + attrs + "/>"
  )
  let body = ""
  if p.paper != none {
    body += rrect(-q, -q, n + 2 * q, calc.min(q, 2) * 0.75, "fill='" + p.paper.to-hex() + "'")
  }
  body += "<path fill='" + ink + "' d='" + d + "'/>"
  // 位置検出パターン：角の丸い枠（幅 1 モジュール）と、中の角丸の正方形
  for (x, y) in finders {
    body += rrect(x + 0.5, y + 0.5, 6, 1.8, "fill='none' stroke='" + ink + "' stroke-width='1'")
    body += rrect(x + 2, y + 2, 3, 0.9, "fill='" + p.eye.to-hex() + "'")
  }
  // 位置合わせパターン：小さな角丸の枠と中央の丸
  for (x, y) in aligns {
    body += rrect(x + 0.5, y + 0.5, 4, 1.3, "fill='none' stroke='" + ink + "' stroke-width='1'")
    body += "<circle cx='" + _num(x + 2.5) + "' cy='" + _num(y + 2.5) + "' r='0.5' fill='" + ink + "'/>"
  }

  let unit = size / (n + 2 * q)
  box(width: size, height: size, {
    _image(_svg((-q, -q, n + 2 * q, n + 2 * q), body), size)
    if show-logo {
      let w = span * unit
      // ロゴの地（紙の色）と、少し内側にモチーフ
      place(top + left, dx: (q + start) * unit, dy: (q + start) * unit,
        box(width: w, height: w, radius: unit * 0.8, fill: p.paper, inset: w * 0.08, _logo-content(logo, w * 0.84, p)))
    }
  })
}
