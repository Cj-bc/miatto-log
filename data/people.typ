#let TAG = "people."

#let people = json("notion_export/people.json").map(x => (x.at("名前"), (ref: x.at("名前"), ..x))).to-dict()

#let resolve(s) = if not s.starts-with(TAG) {s} else {
  let name = s.trim(TAG, at: start)
  let person = people.at(name)
  [#name (#person.ref)]
}
