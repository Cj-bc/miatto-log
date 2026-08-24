// notion_dump.go — Notion database -> JSON / YAML (for Typst)
//
// 依存ゼロ（標準ライブラリのみ）。go.mod なしで直接実行できます。
//
//	export NOTION_TOKEN=ntn_xxxxx
//	go run notion_dump.go -o db.json <database_id>
//	go run notion_dump.go -o db.yaml -format yaml <database_id>
//	go run notion_dump.go -o db.json -resolve-relations <database_id>
//
// バイナリにするなら:
//	go build -o notion-dump notion_dump.go
//
// 注意:
//   - Notion-Version 2025-09-03 (database -> data_source 分離後)
//   - integration をDBに接続しておくこと (DB右上 … → コネクト)
//   - -resolve-relations は関連ページを1件ずつ引くので遅い
package main

import (
	"bytes"
	"encoding/json"
	"flag"
	"fmt"
	"io"
	"log"
	"net/http"
	"os"
	"sort"
	"strconv"
	"strings"
	"time"
)

const (
	apiBase    = "https://api.notion.com/v1"
	apiVersion = "2025-09-03"
	rateDelay  = 340 * time.Millisecond // 平均 3 req/sec 制限
	maxRetries = 5
)

type client struct {
	token   string
	http    *http.Client
	limiter *time.Ticker
	// 関連ページID -> タイトル のキャッシュ
	titles map[string]string
}

func newClient(token string) *client {
	return &client{
		token:   token,
		http:    &http.Client{Timeout: 30 * time.Second},
		limiter: time.NewTicker(rateDelay),
		titles:  map[string]string{},
	}
}

// ---------- HTTP ----------

// call は out に JSON をデコードする。body が nil なら GET。
func (c *client) call(path string, body any, out any) error {
	var payload []byte
	if body != nil {
		var err error
		if payload, err = json.Marshal(body); err != nil {
			return err
		}
	}

	for attempt := 0; attempt < maxRetries; attempt++ {
		<-c.limiter.C

		method := http.MethodGet
		var rdr io.Reader
		if payload != nil {
			method, rdr = http.MethodPost, bytes.NewReader(payload)
		}
		req, err := http.NewRequest(method, apiBase+path, rdr)
		if err != nil {
			return err
		}
		req.Header.Set("Authorization", "Bearer "+c.token)
		req.Header.Set("Notion-Version", apiVersion)
		req.Header.Set("Content-Type", "application/json")

		res, err := c.http.Do(req)
		if err != nil {
			return err
		}

		switch {
		case res.StatusCode == http.StatusTooManyRequests:
			wait := 2 * time.Second
			if s := res.Header.Get("Retry-After"); s != "" {
				if n, e := strconv.Atoi(s); e == nil {
					wait = time.Duration(n) * time.Second
				}
			}
			res.Body.Close()
			time.Sleep(wait)
			continue

		case res.StatusCode >= 500:
			res.Body.Close()
			time.Sleep(time.Duration(attempt+1) * time.Second)
			continue

		case res.StatusCode >= 400:
			b, _ := io.ReadAll(res.Body)
			res.Body.Close()
			return fmt.Errorf("HTTP %d %s\n%s", res.StatusCode, path, b)
		}

		defer res.Body.Close()
		dec := json.NewDecoder(res.Body)
		dec.UseNumber() // 整数が 1.0 に化けるのを防ぐ
		return dec.Decode(out)
	}
	return fmt.Errorf("リトライ上限: %s", path)
}

// ---------- fetch ----------

type dataSource struct {
	ID   string `json:"id"`
	Name string `json:"name"`
}

func (c *client) dataSources(databaseID string) ([]dataSource, error) {
	var db struct {
		DataSources []dataSource `json:"data_sources"`
	}
	if err := c.call("/databases/"+databaseID, nil, &db); err != nil {
		return nil, err
	}
	return db.DataSources, nil
}

type page struct {
	ID         string         `json:"id"`
	URL        string         `json:"url"`
	Properties map[string]any `json:"properties"`
}

func (c *client) queryAll(dsID string) ([]page, error) {
	var all []page
	cursor := ""
	for {
		body := map[string]any{
			"page_size": 100,
			// 順序を固定しないと毎回無意味なdiffが出る
			"sorts": []any{map[string]any{
				"timestamp": "created_time",
				"direction": "ascending",
			}},
		}
		if cursor != "" {
			body["start_cursor"] = cursor
		}
		var res struct {
			Results    []page `json:"results"`
			HasMore    bool   `json:"has_more"`
			NextCursor string `json:"next_cursor"`
		}
		if err := c.call("/data_sources/"+dsID+"/query", body, &res); err != nil {
			return nil, err
		}
		all = append(all, res.Results...)
		if !res.HasMore {
			return all, nil
		}
		cursor = res.NextCursor
	}
}

// fullRelation は25件で切り捨てられた relation を全件取得する。
func (c *client) fullRelation(pageID, propID string) ([]string, error) {
	var ids []string
	cursor := ""
	for {
		q := "?page_size=100"
		if cursor != "" {
			q += "&start_cursor=" + cursor
		}
		var res struct {
			Results []struct {
				Relation struct {
					ID string `json:"id"`
				} `json:"relation"`
			} `json:"results"`
			HasMore    bool   `json:"has_more"`
			NextCursor string `json:"next_cursor"`
		}
		if err := c.call("/pages/"+pageID+"/properties/"+propID+q, nil, &res); err != nil {
			return nil, err
		}
		for _, r := range res.Results {
			ids = append(ids, r.Relation.ID)
		}
		if !res.HasMore {
			return ids, nil
		}
		cursor = res.NextCursor
	}
}

func (c *client) pageTitle(pageID string) string {
	if t, ok := c.titles[pageID]; ok {
		return t
	}
	var p page
	title := ""
	if err := c.call("/pages/"+pageID, nil, &p); err != nil {
		log.Printf("警告: %s のタイトル取得に失敗: %v", pageID, err)
	} else {
		for _, prop := range p.Properties {
			m, ok := prop.(map[string]any)
			if !ok || str(m["type"]) != "title" {
				continue
			}
			title = plain(m["title"])
			break
		}
	}
	c.titles[pageID] = title
	return title
}

// ---------- flatten ----------

func str(v any) string {
	s, _ := v.(string)
	return s
}

func arr(v any) []any {
	a, _ := v.([]any)
	return a
}

func obj(v any) map[string]any {
	m, _ := v.(map[string]any)
	return m
}

// plain は rich_text 配列を素のテキストに潰す。
func plain(v any) string {
	var b strings.Builder
	for _, t := range arr(v) {
		b.WriteString(str(obj(t)["plain_text"]))
	}
	return b.String()
}

// names は [{name: ...}, ...] から name を抜き出す。
func names(v any, key string) []any {
	out := []any{}
	for _, o := range arr(v) {
		out = append(out, obj(o)[key])
	}
	return out
}

func (c *client) flatten(prop map[string]any, pageID string, resolve bool) any {
	t := str(prop["type"])
	v := prop[t]

	switch t {
	case "title", "rich_text":
		return plain(v)

	case "number", "checkbox", "url", "email", "phone_number",
		"created_time", "last_edited_time":
		return v

	case "select", "status":
		if m := obj(v); m != nil {
			return m["name"]
		}
		return nil

	case "multi_select":
		return names(v, "name")

	case "people":
		return names(v, "name")

	case "date":
		m := obj(v)
		if m == nil {
			return nil
		}
		if m["end"] == nil {
			return m["start"]
		}
		return map[string]any{"start": m["start"], "end": m["end"]}

	case "files":
		out := []any{}
		for _, f := range arr(v) {
			fm := obj(f)
			if ext := obj(fm["external"]); ext != nil {
				out = append(out, ext["url"])
			} else if in := obj(fm["file"]); in != nil {
				out = append(out, in["url"])
			}
		}
		return out

	case "unique_id":
		m := obj(v)
		if m == nil {
			return nil
		}
		return fmt.Sprintf("%s%v", str(m["prefix"]), m["number"])

	case "formula":
		m := obj(v)
		return m[str(m["type"])]

	case "relation":
		var ids []string
		for _, r := range arr(v) {
			ids = append(ids, str(obj(r)["id"]))
		}
		if b, _ := prop["has_more"].(bool); b { // 25件で切られている
			if full, err := c.fullRelation(pageID, str(prop["id"])); err == nil {
				ids = full
			} else {
				log.Printf("警告: relation の全件取得に失敗: %v", err)
			}
		}
		out := []any{}
		for _, id := range ids {
			if resolve {
				out = append(out, c.pageTitle(id))
			} else {
				out = append(out, id)
			}
		}
		return out

	case "rollup":
		m := obj(v)
		rt := str(m["type"])
		if rt != "array" {
			return m[rt]
		}
		out := []any{}
		for _, x := range arr(m["array"]) {
			xm := obj(x)
			out = append(out, c.flatten(map[string]any{
				"type":         xm["type"],
				str(xm["type"]): xm[str(xm["type"])],
				"id":           "",
			}, pageID, resolve))
		}
		return out
	}

	return v // 未知の型は生のまま
}

func (c *client) toRow(p page, resolve bool) map[string]any {
	row := map[string]any{"_id": p.ID, "_url": p.URL}
	for name, prop := range p.Properties {
		if m := obj(prop); m != nil {
			row[name] = c.flatten(m, p.ID, resolve)
		}
	}
	return row
}

// ---------- YAML ----------

func yamlScalar(v any) string {
	switch t := v.(type) {
	case nil:
		return "null"
	case bool:
		return strconv.FormatBool(t)
	case json.Number:
		return t.String()
	case string:
		return strconv.Quote(t) // 常にクォートして曖昧さを消す
	default:
		return strconv.Quote(fmt.Sprint(t))
	}
}

func writeVal(b *strings.Builder, v any, ind int) {
	switch t := v.(type) {
	case map[string]any:
		if len(t) == 0 {
			b.WriteString(" {}\n")
			return
		}
		b.WriteString("\n")
		writeMap(b, t, ind+1)
	case []any:
		if len(t) == 0 {
			b.WriteString(" []\n")
			return
		}
		b.WriteString("\n")
		writeSeq(b, t, ind+1)
	default:
		b.WriteString(" " + yamlScalar(v) + "\n")
	}
}

func writeMap(b *strings.Builder, m map[string]any, ind int) {
	keys := make([]string, 0, len(m))
	for k := range m {
		keys = append(keys, k)
	}
	sort.Strings(keys)
	for _, k := range keys {
		b.WriteString(strings.Repeat("  ", ind) + strconv.Quote(k) + ":")
		writeVal(b, m[k], ind)
	}
}

func writeSeq(b *strings.Builder, s []any, ind int) {
	for _, item := range s {
		b.WriteString(strings.Repeat("  ", ind) + "-")
		writeVal(b, item, ind)
	}
}

func toYAML(payload any) string {
	var b strings.Builder
	switch t := payload.(type) {
	case []any:
		writeSeq(&b, t, 0)
	case map[string]any:
		writeMap(&b, t, 0)
	default:
		b.WriteString(yamlScalar(payload) + "\n")
	}
	return b.String()
}

// ---------- main ----------

func main() {
	out := flag.String("o", "-", "出力先ファイル (- で標準出力)")
	format := flag.String("format", "json", "json | yaml")
	resolve := flag.Bool("resolve-relations", false, "関連ページIDをタイトルに置き換える（遅い）")
	flag.Parse()

	if flag.NArg() != 1 {
		fmt.Fprintln(os.Stderr, "usage: notion_dump [options] <database_id>")
		flag.PrintDefaults()
		os.Exit(2)
	}
	databaseID := flag.Arg(0)

	token := os.Getenv("NOTION_TOKEN")
	if token == "" {
		log.Fatal("NOTION_TOKEN が未設定です")
	}

	c := newClient(token)
	defer c.limiter.Stop()

	sources, err := c.dataSources(databaseID)
	if err != nil {
		log.Fatal(err)
	}
	if len(sources) == 0 {
		log.Fatal("data_source が見つかりません（integrationを接続済みか確認）")
	}

	result := map[string]any{}
	order := make([]string, 0, len(sources))
	total := 0
	for _, ds := range sources {
		pages, err := c.queryAll(ds.ID)
		if err != nil {
			log.Fatal(err)
		}
		rows := make([]any, 0, len(pages))
		for _, p := range pages {
			rows = append(rows, c.toRow(p, *resolve))
		}
		name := ds.Name
		if name == "" {
			name = ds.ID
		}
		result[name] = rows
		order = append(order, name)
		total += len(rows)
	}

	// data source が1つだけなら配列をそのまま出す（Typstで扱いやすい）
	var payload any = result
	if len(order) == 1 {
		payload = result[order[0]]
	}

	var text string
	switch *format {
	case "yaml":
		text = toYAML(payload)
	case "json":
		var buf bytes.Buffer
		enc := json.NewEncoder(&buf)
		enc.SetEscapeHTML(false)
		enc.SetIndent("", "  ")
		if err := enc.Encode(payload); err != nil {
			log.Fatal(err)
		}
		text = buf.String()
	default:
		log.Fatalf("未知のフォーマット: %s", *format)
	}

	if *out == "-" {
		fmt.Print(text)
		return
	}
	if err := os.WriteFile(*out, []byte(text), 0o644); err != nil {
		log.Fatal(err)
	}
	fmt.Fprintf(os.Stderr, "%s に書き出しました（%d 行）\n", *out, total)
}
