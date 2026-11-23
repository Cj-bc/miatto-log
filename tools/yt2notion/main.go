// yt2notion: YouTubeチャンネルの動画一覧を取得し、NotionのDBに未登録分だけ追加する。
//
//	yt2notion fetch -channel @handle [-file videos.json] [-yt-dlp yt-dlp]
//	yt2notion sync  [-file videos.json] [-dry-run] [-with-time] [-tz Asia/Tokyo]
//	yt2notion run   -channel @handle [-dry-run] ...   (fetch + sync)
//
// 環境変数: YOUTUBE_API_KEY, NOTION_TOKEN, NOTION_DATABASE_ID
package main

import (
	"encoding/json"
	"flag"
	"fmt"
	"net/http"
	"os"
	"sort"
	"time"
	_ "time/tzdata" // Windows等でもタイムゾーンを解決できるように埋め込む
)

func main() {
	if len(os.Args) < 2 {
		usage()
	}
	cmd, args := os.Args[1], os.Args[2:]
	fs := flag.NewFlagSet(cmd, flag.ExitOnError)
	channel := fs.String("channel", "", "チャンネルID (UC...) または @ハンドル")
	file := fs.String("file", "videos.json", "取得結果のJSONファイル")
	dryRun := fs.Bool("dry-run", false, "Notionに書き込まず、追加予定の一覧だけ表示する")
	withTime := fs.Bool("with-time", false, "配信日に時刻も入れる（既定は日付のみ）")
	tz := fs.String("tz", "Asia/Tokyo", "配信日のタイムゾーン")
	ytdlp := fs.String("yt-dlp", "yt-dlp", "最大解像度の取得に使う yt-dlp のパス（空文字で取得しない）")
	_ = fs.Parse(args)

	client := &http.Client{Timeout: 60 * time.Second}
	var err error
	switch cmd {
	case "fetch":
		err = fetch(client, *channel, *file, *ytdlp)
	case "sync":
		err = sync(client, *file, *dryRun, *withTime, *tz)
	case "run":
		if err = fetch(client, *channel, *file, *ytdlp); err == nil {
			err = sync(client, *file, *dryRun, *withTime, *tz)
		}
	default:
		usage()
	}
	if err != nil {
		fmt.Fprintln(os.Stderr, "エラー:", err)
		os.Exit(1)
	}
}

func usage() {
	fmt.Fprintln(os.Stderr, `使い方:
  yt2notion fetch -channel @handle [-file videos.json] [-yt-dlp yt-dlp]
  yt2notion sync  [-file videos.json] [-dry-run] [-with-time] [-tz Asia/Tokyo]
  yt2notion run   -channel @handle [-dry-run] ...   (fetch + sync)

環境変数: YOUTUBE_API_KEY, NOTION_TOKEN, NOTION_DATABASE_ID`)
	os.Exit(2)
}

func mustEnv(name string) string {
	v := os.Getenv(name)
	if v == "" {
		fmt.Fprintf(os.Stderr, "環境変数 %s が設定されていません\n", name)
		os.Exit(2)
	}
	return v
}

func fetch(client *http.Client, channel, out, ytdlp string) error {
	if channel == "" {
		return fmt.Errorf("-channel を指定してください")
	}
	yt := &YouTube{APIKey: mustEnv("YOUTUBE_API_KEY"), Client: client}
	pl, err := yt.UploadsPlaylist(channel)
	if err != nil {
		return err
	}
	ids, err := yt.PlaylistVideoIDs(pl)
	if err != nil {
		return err
	}
	videos, skipped, err := yt.Videos(ids)
	if err != nil {
		return err
	}
	sort.Slice(videos, func(i, j int) bool { return videos[i].Date.Before(videos[j].Date) })
	if ytdlp != "" {
		if err := fillResolutions(videos, out, ytdlp); err != nil {
			return err
		}
	}

	data, err := json.MarshalIndent(videos, "", "  ")
	if err != nil {
		return err
	}
	if err := os.WriteFile(out, data, 0o644); err != nil {
		return err
	}
	fmt.Printf("%d 件を取得して %s に保存しました\n", len(videos), out)
	for _, s := range skipped {
		fmt.Println("  スキップ（配信予定・配信中）:", s)
	}
	return nil
}

// fillResolutions は yt-dlp で最大解像度を埋める。前回の出力ファイルに解像度があればそれを再利用し、
// 新しい動画だけ yt-dlp に問い合わせる（数千本を毎回取り直すと時間がかかるため）。
func fillResolutions(videos []Video, prevFile, ytdlp string) error {
	cache := map[string]string{}
	if data, err := os.ReadFile(prevFile); err == nil {
		var prev []Video
		if json.Unmarshal(data, &prev) == nil {
			for _, v := range prev {
				if v.Resolution != "" {
					cache[v.ID] = v.Resolution
				}
			}
		}
	}
	var need []string
	for _, v := range videos {
		if cache[v.ID] == "" {
			need = append(need, v.ID)
		}
	}
	if len(need) > 0 {
		fmt.Printf("yt-dlp で %d 件の最大解像度を取得します\n", len(need))
		got, err := Resolutions(ytdlp, need)
		if err != nil {
			return err
		}
		for id, r := range got {
			cache[id] = r
		}
	}
	for i := range videos {
		videos[i].Resolution = cache[videos[i].ID]
		if videos[i].Resolution == "" {
			fmt.Println("  解像度を取得できませんでした:", videos[i].URL, videos[i].Title)
		}
	}
	return nil
}

func sync(client *http.Client, in string, dryRun, withTime bool, tz string) error {
	loc, err := time.LoadLocation(tz)
	if err != nil {
		return err
	}
	data, err := os.ReadFile(in)
	if err != nil {
		return err
	}
	var videos []Video
	if err := json.Unmarshal(data, &videos); err != nil {
		return fmt.Errorf("%s の読み込みに失敗: %w", in, err)
	}

	nt := &Notion{Token: mustEnv("NOTION_TOKEN"), DBID: mustEnv("NOTION_DATABASE_ID"), Client: client}
	missing, err := nt.CheckSchema(!dryRun)
	if err != nil {
		return err
	}
	for _, name := range missing {
		fmt.Printf("（%q プロパティは未作成です。本実行時に選択プロパティとして追加します）\n", name)
	}
	existing, err := nt.ExistingVideoIDs()
	if err != nil {
		return err
	}

	var todo []Video
	for _, v := range videos {
		if !existing[v.ID] {
			todo = append(todo, v)
		}
	}
	fmt.Printf("取得 %d 件 / Notion登録済み %d 件 / 新規 %d 件\n", len(videos), len(videos)-len(todo), len(todo))

	for i, v := range todo {
		line := fmt.Sprintf("[%d/%d] %s %s %s %s %s", i+1, len(todo),
			v.Date.In(loc).Format("2006-01-02"), v.Type, v.Duration, v.Resolution, v.Title)
		if dryRun {
			fmt.Println("  追加予定", line)
			continue
		}
		if err := nt.CreatePage(v, loc, withTime); err != nil {
			return fmt.Errorf("%s の追加に失敗: %w", v.URL, err)
		}
		fmt.Println("  追加", line)
		time.Sleep(350 * time.Millisecond) // Notionのレート制限（平均3req/s）対策
	}
	return nil
}
