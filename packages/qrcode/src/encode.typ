// QR コード（モデル 2）のエンコーダ。バイトモード（UTF-8）だけを扱う。
//
// 流れ:
//   1. 文字列を UTF-8 のバイト列にし、入る最小の型番（version）を選ぶ
//   2. データ符号語を作る（モード・文字数・データ・終端・埋め草）
//   3. ブロックに分けてリード・ソロモン符号の誤り訂正符号語を付け、交互に並べる
//   4. 機能パターン（位置検出・タイミング・位置合わせ・形式情報・型番情報）を置く
//   5. 残りのマスにジグザグに符号語を置く
//   6. 8 種類のマスクを試し、失点の最も少ないものを選ぶ
//
// マス目は 1 次元の配列（y * n + x）で持つ。x が列、y が行。

// ---------- 表 ----------

// 誤り訂正レベルの並び。表の添字と形式情報のビットで使う
#let levels = ("L", "M", "Q", "H")
#let _format-level-bits = (L: 1, M: 0, Q: 3, H: 2)

// 1 ブロックあたりの誤り訂正符号語の数（添字 0 は未使用）
#let _ecc-per-block = (
  L: (0, 7, 10, 15, 20, 26, 18, 20, 24, 30, 18, 20, 24, 26, 30, 22, 24, 28, 30, 28, 28, 28, 28, 30, 30, 26, 28, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30),
  M: (0, 10, 16, 26, 18, 24, 16, 18, 22, 22, 26, 30, 22, 22, 24, 24, 28, 28, 26, 26, 26, 26, 28, 28, 28, 28, 28, 28, 28, 28, 28, 28, 28, 28, 28, 28, 28, 28, 28, 28, 28),
  Q: (0, 13, 22, 18, 26, 18, 24, 18, 22, 20, 24, 28, 26, 24, 20, 30, 24, 28, 28, 26, 30, 28, 30, 30, 30, 30, 28, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30),
  H: (0, 17, 28, 22, 16, 22, 28, 26, 26, 24, 28, 24, 28, 22, 24, 24, 30, 28, 28, 26, 28, 30, 24, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30, 30),
)

// 誤り訂正ブロックの数（添字 0 は未使用）
#let _num-blocks = (
  L: (0, 1, 1, 1, 1, 1, 2, 2, 2, 2, 4, 4, 4, 4, 4, 6, 6, 6, 6, 7, 8, 8, 9, 9, 10, 12, 12, 12, 13, 14, 15, 16, 17, 18, 19, 19, 20, 21, 22, 24, 25),
  M: (0, 1, 1, 1, 2, 2, 4, 4, 4, 5, 5, 5, 8, 9, 9, 10, 10, 11, 13, 14, 16, 17, 17, 18, 20, 21, 23, 25, 26, 28, 29, 31, 33, 35, 37, 38, 40, 43, 45, 47, 49),
  Q: (0, 1, 1, 2, 2, 4, 4, 6, 6, 8, 8, 8, 10, 12, 16, 12, 17, 16, 18, 21, 20, 23, 23, 25, 27, 29, 34, 34, 35, 38, 40, 43, 45, 48, 51, 53, 56, 59, 62, 65, 68),
  H: (0, 1, 1, 2, 4, 4, 4, 5, 6, 8, 8, 11, 11, 16, 16, 18, 16, 19, 21, 25, 25, 25, 34, 30, 32, 35, 37, 40, 42, 45, 48, 51, 54, 57, 60, 63, 66, 70, 74, 77, 81),
)

// 型番ごとの、データと誤り訂正符号語を置けるマスの数（機能パターンを除いた数）
#let _raw-data-modules(ver) = {
  let r = (16 * ver + 128) * ver + 64
  if ver >= 2 {
    let k = calc.quo(ver, 7) + 2
    r -= (25 * k - 10) * k - 55
    if ver >= 7 { r -= 36 }
  }
  r
}

// データ符号語の数
#let _num-data-codewords(ver, ecl) = (
  calc.quo(_raw-data-modules(ver), 8) - _ecc-per-block.at(ecl).at(ver) * _num-blocks.at(ecl).at(ver)
)

// 位置合わせパターンの中心座標（x・y 共通）。型番 1 にはない
#let _alignment-positions(ver) = {
  if ver == 1 { return () }
  let n = ver * 4 + 17
  let k = calc.quo(ver, 7) + 2
  let step = calc.quo(ver * 8 + k * 3 + 5, k * 4 - 4) * 2
  let rest = range(k - 1).map(i => n - 7 - i * step).rev()
  (6,) + rest
}

// ---------- ガロア体 GF(256) とリード・ソロモン符号 ----------

// 原始多項式 x^8 + x^4 + x^3 + x^2 + 1（0x11D）による指数表・対数表
#let _gf = {
  let exp = ()
  let x = 1
  for _ in range(255) {
    exp.push(x)
    x = x.bit-lshift(1)
    if x >= 256 { x = x.bit-xor(0x11D) }
  }
  let log = range(256).map(_ => 0)
  for (i, v) in exp.enumerate() { log.at(v) = i }
  (exp: exp, log: log)
}

#let _gf-mul(a, b) = if a == 0 or b == 0 { 0 } else {
  _gf.exp.at(calc.rem(_gf.log.at(a) + _gf.log.at(b), 255))
}

// 次数 degree の生成多項式の係数（最高次の 1 は省く）
#let _rs-divisor(degree) = {
  let result = range(degree).map(_ => 0)
  result.at(degree - 1) = 1
  let root = 1
  for _ in range(degree) {
    for j in range(degree) {
      result.at(j) = _gf-mul(result.at(j), root)
      if j + 1 < degree { result.at(j) = result.at(j).bit-xor(result.at(j + 1)) }
    }
    root = _gf-mul(root, 2)
  }
  result
}

// data を生成多項式で割った余り＝誤り訂正符号語
#let _rs-remainder(data, divisor) = {
  let result = divisor.map(_ => 0)
  for b in data {
    let factor = b.bit-xor(result.first())
    result = result.slice(1) + (0,)
    for (i, c) in divisor.enumerate() {
      result.at(i) = result.at(i).bit-xor(_gf-mul(c, factor))
    }
  }
  result
}

// ---------- 符号語 ----------

// val の下位 len ビットを上位から並べる
#let _bits(val, len) = range(len).rev().map(i => val.bit-rshift(i).bit-and(1))

// バイトモードの文字数指示子のビット数
#let _count-bits(ver) = if ver <= 9 { 8 } else { 16 }

// data（バイト列）が入る最小の型番。入らなければ none
#let _pick-version(data, ecl, min-version) = {
  for ver in range(min-version, 41) {
    let need = 4 + _count-bits(ver) + 8 * data.len()
    if need <= _num-data-codewords(ver, ecl) * 8 { return ver }
  }
  none
}

// データ符号語の列（モード指示子・文字数・データ・終端・埋め草）
#let _data-codewords(data, ver, ecl) = {
  let cap = _num-data-codewords(ver, ecl) * 8
  let bits = _bits(0b0100, 4) + _bits(data.len(), _count-bits(ver))
  for b in data { bits += _bits(b, 8) }
  // 終端パターン（最大 4 ビット）と、8 ビット境界までの 0
  bits += range(calc.min(4, cap - bits.len())).map(_ => 0)
  bits += range(calc.rem(8 - calc.rem(bits.len(), 8), 8)).map(_ => 0)
  let words = range(0, bits.len(), step: 8).map(i => bits.slice(i, i + 8).fold(0, (acc, x) => acc * 2 + x))
  // 埋め草符号語 0xEC と 0x11 を交互に
  let pad = (0xEC, 0x11)
  for i in range(calc.quo(cap, 8) - words.len()) { words.push(pad.at(calc.rem(i, 2))) }
  words
}

// ブロックごとに誤り訂正符号語を付け、ブロックをまたいで交互に並べた最終的な符号語列
#let _final-codewords(data, ver, ecl) = {
  let num-blocks = _num-blocks.at(ecl).at(ver)
  let ecc-len = _ecc-per-block.at(ecl).at(ver)
  let raw = calc.quo(_raw-data-modules(ver), 8)
  let num-short = num-blocks - calc.rem(raw, num-blocks)
  let short-len = calc.quo(raw, num-blocks)
  let divisor = _rs-divisor(ecc-len)

  // 短いブロックは長いブロックとそろえるため、データの末尾に穴（none）を入れる
  let blocks = ()
  let k = 0
  for i in range(num-blocks) {
    let len = short-len - ecc-len + if i < num-short { 0 } else { 1 }
    let dat = data.slice(k, k + len)
    k += len
    let ecc = _rs-remainder(dat, divisor)
    if i < num-short { dat.push(none) }
    blocks.push(dat + ecc)
  }

  let result = ()
  for i in range(short-len + 1) {
    for (j, b) in blocks.enumerate() {
      if i != short-len - ecc-len or j >= num-short { result.push(b.at(i)) }
    }
  }
  result
}

// ---------- マス目 ----------

// 形式情報の 15 ビット（誤り訂正レベル 2 ビット＋マスク 3 ビット＋BCH 10 ビット）
#let _format-bits(ecl, mask) = {
  let data = _format-level-bits.at(ecl).bit-lshift(3).bit-or(mask)
  let rem = data
  for _ in range(10) { rem = rem.bit-lshift(1).bit-xor(rem.bit-rshift(9) * 0x537) }
  data.bit-lshift(10).bit-or(rem).bit-xor(0x5412)
}

// 型番情報の 18 ビット（型番 6 ビット＋BCH 12 ビット）
#let _version-bits(ver) = {
  let rem = ver
  for _ in range(12) { rem = rem.bit-lshift(1).bit-xor(rem.bit-rshift(11) * 0x1F25) }
  ver.bit-lshift(12).bit-or(rem)
}

// 機能パターンを置いたマス目と、機能パターンかどうかの印
#let _function-patterns(ver) = {
  let n = ver * 4 + 17
  let mods = range(n * n).map(_ => false)
  let func = range(n * n).map(_ => false)

  // タイミングパターン
  for i in range(n) {
    mods.at(6 * n + i) = calc.even(i)
    func.at(6 * n + i) = true
    mods.at(i * n + 6) = calc.even(i)
    func.at(i * n + 6) = true
  }

  // 位置検出パターン（分離パターンを含めた 9×9）
  for (cx, cy) in ((3, 3), (n - 4, 3), (3, n - 4)) {
    for dy in range(-4, 5) {
      for dx in range(-4, 5) {
        let (x, y) = (cx + dx, cy + dy)
        if 0 <= x and x < n and 0 <= y and y < n {
          let d = calc.max(calc.abs(dx), calc.abs(dy))
          mods.at(y * n + x) = d != 2 and d != 4
          func.at(y * n + x) = true
        }
      }
    }
  }

  // 位置合わせパターン（位置検出パターンと重なる 3 か所は除く）
  let pos = _alignment-positions(ver)
  let k = pos.len()
  for i in range(k) {
    for j in range(k) {
      if (i == 0 and j == 0) or (i == 0 and j == k - 1) or (i == k - 1 and j == 0) { continue }
      for dy in range(-2, 3) {
        for dx in range(-2, 3) {
          let idx = (pos.at(j) + dy) * n + pos.at(i) + dx
          mods.at(idx) = calc.max(calc.abs(dx), calc.abs(dy)) != 1
          func.at(idx) = true
        }
      }
    }
  }

  // 形式情報の場所を確保（中身はマスクを決めてから書く）と、常に暗いモジュール
  for i in range(9) {
    func.at(i * n + 8) = true
    func.at(8 * n + i) = true
  }
  for i in range(8) {
    func.at(8 * n + n - 1 - i) = true
    func.at((n - 1 - i) * n + 8) = true
  }
  mods.at((n - 8) * n + 8) = true

  // 型番情報（型番 7 以上）
  if ver >= 7 {
    let bits = _version-bits(ver)
    for i in range(18) {
      let bit = bits.bit-rshift(i).bit-and(1) == 1
      let (a, b) = (n - 11 + calc.rem(i, 3), calc.quo(i, 3))
      mods.at(b * n + a) = bit
      func.at(b * n + a) = true
      mods.at(a * n + b) = bit
      func.at(a * n + b) = true
    }
  }

  (mods: mods, func: func)
}

// 符号語を右下から 2 列ずつ、上下にジグザグに置く
#let _place-codewords(mods, func, n, words) = {
  let total = words.len() * 8
  let i = 0
  let right = n - 1
  while right >= 1 {
    // 縦のタイミングパターンの列は飛ばす
    if right == 6 { right = 5 }
    let upward = (right + 1).bit-and(2) == 0
    for vert in range(n) {
      let y = if upward { n - 1 - vert } else { vert }
      for j in range(2) {
        let idx = y * n + right - j
        if not func.at(idx) and i < total {
          mods.at(idx) = words.at(calc.quo(i, 8)).bit-rshift(7 - calc.rem(i, 8)).bit-and(1) == 1
          i += 1
        }
      }
    }
    right -= 2
  }
  mods
}

#let _mask-fn = (
  (x, y) => calc.rem(x + y, 2) == 0,
  (x, y) => calc.rem(y, 2) == 0,
  (x, y) => calc.rem(x, 3) == 0,
  (x, y) => calc.rem(x + y, 3) == 0,
  (x, y) => calc.rem(calc.quo(x, 3) + calc.quo(y, 2), 2) == 0,
  (x, y) => calc.rem(x * y, 2) + calc.rem(x * y, 3) == 0,
  (x, y) => calc.rem(calc.rem(x * y, 2) + calc.rem(x * y, 3), 2) == 0,
  (x, y) => calc.rem(calc.rem(x + y, 2) + calc.rem(x * y, 3), 2) == 0,
)

// マスクをかけ、形式情報を書き込む
#let _apply-mask(mods, func, n, ecl, mask) = {
  let f = _mask-fn.at(mask)
  for y in range(n) {
    for x in range(n) {
      let idx = y * n + x
      if not func.at(idx) and f(x, y) { mods.at(idx) = not mods.at(idx) }
    }
  }
  let bits = _format-bits(ecl, mask)
  let bit(i) = bits.bit-rshift(i).bit-and(1) == 1
  // 左上
  for i in range(6) { mods.at(i * n + 8) = bit(i) }
  mods.at(7 * n + 8) = bit(6)
  mods.at(8 * n + 8) = bit(7)
  mods.at(8 * n + 7) = bit(8)
  for i in range(9, 15) { mods.at(8 * n + 14 - i) = bit(i) }
  // 右上と左下
  for i in range(8) { mods.at(8 * n + n - 1 - i) = bit(i) }
  for i in range(8, 15) { mods.at((n - 15 + i) * n + 8) = bit(i) }
  mods
}

// マスクの失点（読み取りにくい模様ほど大きい）
#let _penalty(mods, n) = {
  let score = 0
  for axis in range(2) {
    for a in range(n) {
      let line = if axis == 0 { mods.slice(a * n, a * n + n) } else { range(n).map(b => mods.at(b * n + a)) }
      // 規則 1: 同じ色が 5 つ以上続く
      let run = 1
      for b in range(1, n) {
        if line.at(b) == line.at(b - 1) { run += 1 } else {
          if run >= 5 { score += run - 2 }
          run = 1
        }
      }
      if run >= 5 { score += run - 2 }
      // 規則 3: 位置検出パターンに似た 1:1:3:1:1 の並び（片側に明 4 つ。外側は明とみなす）
      for b in range(n - 6) {
        if (line.at(b) and not line.at(b + 1) and line.at(b + 2) and line.at(b + 3) and line.at(b + 4)
          and not line.at(b + 5) and line.at(b + 6)) {
          let before = range(calc.max(0, b - 4), b).all(i => not line.at(i))
          let after = range(b + 7, calc.min(n, b + 11)).all(i => not line.at(i))
          if before or after { score += 40 }
        }
      }
    }
  }
  // 規則 2: 2×2 の同じ色
  for y in range(n - 1) {
    for x in range(n - 1) {
      let c = mods.at(y * n + x)
      if c == mods.at(y * n + x + 1) and c == mods.at((y + 1) * n + x) and c == mods.at((y + 1) * n + x + 1) {
        score += 3
      }
    }
  }
  // 規則 4: 暗の割合が 50% から離れている
  let dark = mods.filter(m => m).len()
  let total = n * n
  let k = calc.quo(calc.abs(dark * 20 - total * 10) + total - 1, total) - 1
  score + k * 10
}

/// データを QR コードのマス目にする。
/// - data: 文字列（UTF-8 で符号化する）か bytes
/// - ecl: 誤り訂正レベル "L" | "M" | "Q" | "H"（復元できる割合はおよそ 7% / 15% / 25% / 30%）
/// - mask: 0〜7。auto なら失点の最も少ないものを選ぶ
/// - min-version: 型番の下限（1〜40）。大きくするとマス目が細かくなる
/// 戻り値: (version, ecl, mask, size, modules, function, alignments)
///   modules・function は size × size の 2 次元配列（行の配列）。modules は true が暗（黒）、
///   function は位置検出パターンなど機能パターンのマス。alignments は位置合わせパターンの中心 (x, y)
#let encode(data, ecl: "M", mask: auto, min-version: 1) = {
  assert(ecl in levels, message: "qrcode: ecl は L / M / Q / H のどれかです: " + repr(ecl))
  assert(mask == auto or (type(mask) == int and 0 <= mask and mask < 8),
    message: "qrcode: mask は auto か 0〜7 です: " + repr(mask))
  assert(1 <= min-version and min-version <= 40, message: "qrcode: min-version は 1〜40 です: " + repr(min-version))
  let bytes-data = if type(data) == bytes { array(data) } else { array(bytes(str(data))) }
  let ver = _pick-version(bytes-data, ecl, min-version)
  assert(ver != none, message: "qrcode: データが長すぎます（" + str(bytes-data.len()) + " バイト、誤り訂正レベル " + ecl + "）")

  let n = ver * 4 + 17
  let words = _final-codewords(_data-codewords(bytes-data, ver, ecl), ver, ecl)
  let base = _function-patterns(ver)
  let placed = _place-codewords(base.mods, base.func, n, words)

  let (best, best-mods) = (none, none)
  if mask == auto {
    let best-score = none
    for m in range(8) {
      let mods = _apply-mask(placed, base.func, n, ecl, m)
      let s = _penalty(mods, n)
      if best-score == none or s < best-score { (best, best-mods, best-score) = (m, mods, s) }
    }
  } else {
    (best, best-mods) = (mask, _apply-mask(placed, base.func, n, ecl, mask))
  }

  let rows(a) = range(n).map(y => a.slice(y * n, y * n + n))
  let pos = _alignment-positions(ver)
  let k = pos.len()
  let alignments = ()
  for i in range(k) {
    for j in range(k) {
      if not ((i == 0 and j == 0) or (i == 0 and j == k - 1) or (i == k - 1 and j == 0)) {
        alignments.push((pos.at(i), pos.at(j)))
      }
    }
  }
  (version: ver, ecl: ecl, mask: best, size: n, modules: rows(best-mods), function: rows(base.func),
    alignments: alignments)
}
