#let TAG = "people."

#let people = json("notion_export/people.json").map(x => (x.at("名前"), (ref: x.at("名前"), ..x))).to-dict()
