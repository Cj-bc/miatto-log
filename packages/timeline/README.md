# miatto-timeline

みあっとろぐ！用のイベントタイムライン。魔法 × 桜 × 黒猫モチーフ。

- 年が変わったところにだけ年見出し（魔法陣＋帽子の黒猫）が入ります
- 終了日を持つイベントは「チケット」になり、左側に期間の帯が伸びます（重なると隣のレーンへ）
- 種類は 色・アイコン・帯の模様 の三つで区別するので、単色刷りでも判別できます
- `ref` にラベルを渡すと、参照先のページ番号をハンコで表示します（リンク付き）

## 使い方

```typst
#import "../packages/timeline/lib.typ": event, timeline

#timeline((
  event(datetime(year: 2019, month: 1, day: 1), "初めてのツイート"),
  event(datetime(year: 2019, month: 9, day: 23), "VTuberLand 2019 IRIAM week",
    end: datetime(year: 2019, month: 10, day: 3), kind: "real",
    desc: [会場：よみうりランド], ref: <event-vtuberland2019>),
))
```

### `event(date, title, desc: none, end: none, kind: "milestone", ref: none, major: true, marks: none)`

| 引数 | 内容 |
|---|---|
| `date` | 開始日。時刻は切り捨て |
| `title` | タイトル |
| `desc` | 説明（content） |
| `end` | 終了日。開始日と同じ日なら単発扱い |
| `kind` | `"milestone"` / `"real"` / `"online"`（`kinds` で追加可） |
| `ref` | ラベルならページ番号を自動表示。それ以外の content はそのまま表示 |
| `major` | `false` なら枠なしの短い行にする（期間イベントは常にチケット） |
| `marks` | タイトルの後ろに添えるもの（出典の番号など。content） |

### `timeline(events, palette: (:), kinds: (:), pass-label: "MAGIC PASS", legend: false)`

`legend: true` で、最初に種類（アイコン）の凡例が付きます。

色はすべて `palette` で上書きできます。指定したキーだけ差し替わります。
既定値は `src/palette.typ` の `default-palette` を参照してください。

```typst
#timeline(events, palette: (
  ink: rgb("#26244f"),      // 文字・枠・レール・半券（濃い色にすること）
  paper: white,             // ページ背景と揃える
  card: white,
  on-ink: white,            // 半券上の文字
  sakura: rgb("#ffb7cf"),
  lavender: rgb("#c3b5ff"),
  gold: rgb("#e8b931"),
  cat-eye: rgb("#e8b931"),
  hat-band: rgb("#ffb7cf"),
))
```

一色刷り用には `mono-palette` があります（全色を `ink` の濃淡で表します）。

```typst
#import "../packages/timeline/lib.typ": event, timeline, mono-palette
#timeline(events, palette: mono-palette())                       // スミ一色
#timeline(events, palette: mono-palette(ink: rgb("#26244f")))    // 特色一色
```

種類の追加・変更は `kinds` で行います。`color` は palette のキー名か色、
`icon` は `"star" | "sakura" | "paw" | "cat"`、`pattern` は `"solid" | "stripe" | "dot"`。
`tag: false` を付けた種類は、カードにタグを出しません（既定では `milestone` だけ）。

```typst
#timeline(events, kinds: (
  collab: (label: "コラボ", color: rgb("#9ad1ff"), icon: "cat", pattern: "dot"),
))
```

## プレビュー

```sh
typst compile --root ../.. --font-path ../../assets/fonts examples/sample.typ
```
