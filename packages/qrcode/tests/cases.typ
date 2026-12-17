// 読み取りテスト用。1 ページに 1 つずつ QR コードを置く（check.py が PNG にして読み取る）
#import "../lib.typ": qrcode, qrcode-themed

#let cases = json("cases.json")

#set page(width: 6cm, height: 6cm, margin: 0.5cm)
#for (i, c) in cases.enumerate() {
  if i > 0 { pagebreak() }
  let args = c.at("args", default: (:))
  if c.style == "plain" { qrcode(c.data, size: 5cm, ..args) } else { qrcode-themed(c.data, size: 5cm, ..args) }
}
