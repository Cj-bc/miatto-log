package main

import (
	"bytes"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"strconv"
	"time"
	"unicode/utf16"
)

const (
	notionBase    = "https://api.notion.com/v1/"
	notionVersion = "2022-06-28"

	propTitle = "名前"
	propURL   = "URL"
	propDate  = "配信日"
	propDur   = "時間"
	propDesc  = "概要欄"
	propType  = "動画タイプ"
	propRes   = "最大解像度"
)

// selectProps はDBに無ければ自動作成する選択プロパティと、その初期オプション。
var selectProps = []struct {
	Name    string
	Options []map[string]string
}{
	{propType, []map[string]string{{"name": "配信", "color": "red"}, {"name": "動画", "color": "blue"}}},
	{propRes, []map[string]string{}}, // オプションはページ作成時に自動で追加される
}

type Notion struct {
	Token  string
	DBID   string
	Client *http.Client
	// 書き込み前に GET database で判定した各プロパティの型（title / rich_text など）
	types map[string]string
}

func (n *Notion) do(method, path string, body, out any) error {
	var payload []byte
	if body != nil {
		var err error
		if payload, err = json.Marshal(body); err != nil {
			return err
		}
	}
	for attempt := 0; ; attempt++ {
		req, err := http.NewRequest(method, notionBase+path, bytes.NewReader(payload))
		if err != nil {
			return err
		}
		req.Header.Set("Authorization", "Bearer "+n.Token)
		req.Header.Set("Notion-Version", notionVersion)
		req.Header.Set("Content-Type", "application/json")
		resp, err := n.Client.Do(req)
		if err != nil {
			return err
		}
		data, _ := io.ReadAll(resp.Body)
		resp.Body.Close()

		// レート制限(平均3req/s)・一時的なエラーは待って再試行
		if (resp.StatusCode == http.StatusTooManyRequests || resp.StatusCode >= 500) && attempt < 5 {
			wait := time.Duration(attempt+1) * 2 * time.Second
			if s, err := strconv.Atoi(resp.Header.Get("Retry-After")); err == nil {
				wait = time.Duration(s) * time.Second
			}
			time.Sleep(wait)
			continue
		}
		if resp.StatusCode != http.StatusOK {
			return fmt.Errorf("Notion API %s %s: %s %s", method, path, resp.Status, data)
		}
		if out != nil {
			return json.Unmarshal(data, out)
		}
		return nil
	}
}

// CheckSchema はDBのプロパティの存在と型を確認する。
// selectProps のプロパティが無い場合、createMissing が true なら選択プロパティとして追加し、
// false なら未作成のプロパティ名を返す。
func (n *Notion) CheckSchema(createMissing bool) (missing []string, err error) {
	var db struct {
		Properties map[string]struct {
			Type string `json:"type"`
		} `json:"properties"`
	}
	if err := n.do("GET", "databases/"+n.DBID, nil, &db); err != nil {
		return nil, err
	}
	n.types = map[string]string{}
	for name, p := range db.Properties {
		n.types[name] = p.Type
	}

	want := map[string][]string{
		propTitle: {"title", "rich_text"},
		propURL:   {"url"},
		propDate:  {"date"},
		propDur:   {"rich_text"},
		propDesc:  {"rich_text"},
	}
	for name, ok := range want {
		t, exists := n.types[name]
		if !exists {
			return nil, fmt.Errorf("プロパティ %q がDBにありません", name)
		}
		if !contains(ok, t) {
			return nil, fmt.Errorf("プロパティ %q の型が %s です（想定: %v）", name, t, ok)
		}
	}

	add := map[string]any{}
	for _, sp := range selectProps {
		if t, exists := n.types[sp.Name]; exists {
			if t != "select" {
				return nil, fmt.Errorf("プロパティ %q の型が %s です（想定: select）", sp.Name, t)
			}
			continue
		}
		missing = append(missing, sp.Name)
		add[sp.Name] = map[string]any{"select": map[string]any{"options": sp.Options}}
	}
	if len(missing) == 0 || !createMissing {
		return missing, nil
	}
	if err := n.do("PATCH", "databases/"+n.DBID, map[string]any{"properties": add}, nil); err != nil {
		return nil, fmt.Errorf("%q プロパティの追加に失敗: %w", missing, err)
	}
	for _, name := range missing {
		n.types[name] = "select"
	}
	return nil, nil
}

// ExistingVideoIDs はDBの全ページの URL プロパティから動画IDを集める。
func (n *Notion) ExistingVideoIDs() (map[string]bool, error) {
	ids := map[string]bool{}
	cursor := ""
	for {
		body := map[string]any{"page_size": 100}
		if cursor != "" {
			body["start_cursor"] = cursor
		}
		var r struct {
			Results []struct {
				Properties map[string]struct {
					URL *string `json:"url"`
				} `json:"properties"`
			} `json:"results"`
			HasMore    bool   `json:"has_more"`
			NextCursor string `json:"next_cursor"`
		}
		if err := n.do("POST", "databases/"+n.DBID+"/query", body, &r); err != nil {
			return nil, err
		}
		for _, page := range r.Results {
			if u := page.Properties[propURL].URL; u != nil {
				if id := ExtractVideoID(*u); id != "" {
					ids[id] = true
				}
			}
		}
		if !r.HasMore {
			return ids, nil
		}
		cursor = r.NextCursor
	}
}

func (n *Notion) CreatePage(v Video, loc *time.Location, withTime bool) error {
	date := v.Date.In(loc)
	dateProp := map[string]any{"start": date.Format("2006-01-02")}
	if withTime {
		dateProp["start"] = date.Format(time.RFC3339)
	}
	props := map[string]any{
		propTitle: map[string]any{n.types[propTitle]: richText(v.Title)},
		propURL:   map[string]any{"url": v.URL},
		propDate:  map[string]any{"date": dateProp},
		propDur:   map[string]any{"rich_text": richText(v.Duration)},
		propDesc:  map[string]any{"rich_text": richText(v.Description)},
		propType:  map[string]any{"select": map[string]string{"name": v.Type}},
	}
	if v.Resolution != "" {
		props[propRes] = map[string]any{"select": map[string]string{"name": v.Resolution}}
	}
	body := map[string]any{
		"parent":     map[string]string{"database_id": n.DBID},
		"properties": props,
	}
	return n.do("POST", "pages", body, nil)
}

// richText はNotionの制限（1要素2000文字・最大100要素）に合わせて文字列を分割する。
// 文字数はUTF-16単位で数える（絵文字などで上限を超えないように）。
func richText(s string) []map[string]any {
	const limit = 2000
	var out []map[string]any
	var buf []rune
	n := 0
	flush := func() {
		if len(buf) > 0 {
			out = append(out, map[string]any{"type": "text", "text": map[string]string{"content": string(buf)}})
			buf, n = nil, 0
		}
	}
	for _, r := range s {
		w := len(utf16.Encode([]rune{r}))
		if n+w > limit {
			flush()
		}
		buf = append(buf, r)
		n += w
	}
	flush()
	if len(out) > 100 {
		out = out[:100]
	}
	if out == nil {
		out = []map[string]any{}
	}
	return out
}

func contains(xs []string, x string) bool {
	for _, v := range xs {
		if v == x {
			return true
		}
	}
	return false
}
