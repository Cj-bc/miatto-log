package main

import (
	"encoding/json"
	"fmt"
	"net/http"
	"net/url"
	"regexp"
	"strconv"
	"strings"
	"time"
)

const ytBase = "https://www.googleapis.com/youtube/v3/"

// Video はYouTubeから取得した1本分の情報。fetch の出力 JSON にもこの形で保存する。
type Video struct {
	ID          string    `json:"id"`
	Title       string    `json:"title"`
	URL         string    `json:"url"`
	Date        time.Time `json:"date"`     // 配信なら実際の開始時刻、動画なら公開時刻
	Duration    string    `json:"duration"` // HH:MM:SS
	Description string    `json:"description"`
	Type        string    `json:"type"`                 // "配信" or "動画"
	Resolution  string    `json:"resolution,omitempty"` // 最大解像度 "1080p" など（yt-dlp で取得）
}

type YouTube struct {
	APIKey string
	Client *http.Client
}

func (y *YouTube) get(endpoint string, q url.Values, out any) error {
	q.Set("key", y.APIKey)
	resp, err := y.Client.Get(ytBase + endpoint + "?" + q.Encode())
	if err != nil {
		return err
	}
	defer resp.Body.Close()
	if resp.StatusCode != http.StatusOK {
		var e struct {
			Error struct {
				Message string `json:"message"`
			} `json:"error"`
		}
		_ = json.NewDecoder(resp.Body).Decode(&e)
		return fmt.Errorf("YouTube API %s: %s %s", endpoint, resp.Status, e.Error.Message)
	}
	return json.NewDecoder(resp.Body).Decode(out)
}

// UploadsPlaylist はチャンネルID(UC...)または @ハンドル から「アップロード」プレイリストIDを得る。
// 配信アーカイブもこのプレイリストに含まれる。
func (y *YouTube) UploadsPlaylist(channel string) (string, error) {
	q := url.Values{"part": {"contentDetails"}}
	switch {
	case strings.HasPrefix(channel, "UC"):
		q.Set("id", channel)
	case strings.HasPrefix(channel, "@"):
		q.Set("forHandle", channel)
	default:
		return "", fmt.Errorf("チャンネルは UC... のIDか @ハンドル で指定してください: %q", channel)
	}
	var r struct {
		Items []struct {
			ContentDetails struct {
				RelatedPlaylists struct {
					Uploads string `json:"uploads"`
				} `json:"relatedPlaylists"`
			} `json:"contentDetails"`
		} `json:"items"`
	}
	if err := y.get("channels", q, &r); err != nil {
		return "", err
	}
	if len(r.Items) == 0 {
		return "", fmt.Errorf("チャンネルが見つかりません: %s", channel)
	}
	return r.Items[0].ContentDetails.RelatedPlaylists.Uploads, nil
}

func (y *YouTube) PlaylistVideoIDs(playlistID string) ([]string, error) {
	var ids []string
	token := ""
	for {
		q := url.Values{"part": {"contentDetails"}, "playlistId": {playlistID}, "maxResults": {"50"}}
		if token != "" {
			q.Set("pageToken", token)
		}
		var r struct {
			NextPageToken string `json:"nextPageToken"`
			Items         []struct {
				ContentDetails struct {
					VideoID string `json:"videoId"`
				} `json:"contentDetails"`
			} `json:"items"`
		}
		if err := y.get("playlistItems", q, &r); err != nil {
			return nil, err
		}
		for _, it := range r.Items {
			ids = append(ids, it.ContentDetails.VideoID)
		}
		if r.NextPageToken == "" {
			return ids, nil
		}
		token = r.NextPageToken
	}
}

type ytVideo struct {
	ID      string `json:"id"`
	Snippet struct {
		Title                string `json:"title"`
		Description          string `json:"description"`
		PublishedAt          string `json:"publishedAt"`
		LiveBroadcastContent string `json:"liveBroadcastContent"` // none / live / upcoming
	} `json:"snippet"`
	ContentDetails struct {
		Duration string `json:"duration"`
	} `json:"contentDetails"`
	LiveStreamingDetails *struct {
		ActualStartTime string `json:"actualStartTime"`
		ActualEndTime   string `json:"actualEndTime"`
	} `json:"liveStreamingDetails"`
}

// Videos は動画の詳細を取得する。配信予定・配信中のものはまだアーカイブではないので skipped に入れて返す。
func (y *YouTube) Videos(ids []string) (videos []Video, skipped []string, err error) {
	for i := 0; i < len(ids); i += 50 {
		end := min(i+50, len(ids))
		q := url.Values{
			"part": {"snippet,contentDetails,liveStreamingDetails"},
			"id":   {strings.Join(ids[i:end], ",")},
		}
		var r struct {
			Items []ytVideo `json:"items"`
		}
		if err := y.get("videos", q, &r); err != nil {
			return nil, nil, err
		}
		for _, v := range r.Items {
			if v.Snippet.LiveBroadcastContent != "none" {
				skipped = append(skipped, fmt.Sprintf("%s (%s) %s", v.ID, v.Snippet.LiveBroadcastContent, v.Snippet.Title))
				continue
			}
			vid, err := convertVideo(v)
			if err != nil {
				return nil, nil, fmt.Errorf("%s: %w", v.ID, err)
			}
			videos = append(videos, vid)
		}
	}
	return videos, skipped, nil
}

func convertVideo(v ytVideo) (Video, error) {
	dateStr := v.Snippet.PublishedAt
	typ := "動画"
	if l := v.LiveStreamingDetails; l != nil {
		typ = "配信"
		if l.ActualStartTime != "" {
			dateStr = l.ActualStartTime
		}
	}
	date, err := time.Parse(time.RFC3339, dateStr)
	if err != nil {
		return Video{}, fmt.Errorf("日付の解析に失敗: %w", err)
	}
	dur, err := FormatISODuration(v.ContentDetails.Duration)
	if err != nil {
		return Video{}, err
	}
	return Video{
		ID:          v.ID,
		Title:       v.Snippet.Title,
		URL:         "https://www.youtube.com/watch?v=" + v.ID,
		Date:        date,
		Duration:    dur,
		Description: v.Snippet.Description,
		Type:        typ,
	}, nil
}

var isoDurRe = regexp.MustCompile(`^P(?:(\d+)D)?(?:T(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?)?$`)

// FormatISODuration は "PT1H2M3S" のような ISO 8601 の尺を "01:02:03" に変換する。
func FormatISODuration(s string) (string, error) {
	m := isoDurRe.FindStringSubmatch(s)
	if m == nil {
		return "", fmt.Errorf("尺の形式を解析できません: %q", s)
	}
	n := func(x string) int {
		if x == "" {
			return 0
		}
		v, _ := strconv.Atoi(x)
		return v
	}
	total := n(m[1])*86400 + n(m[2])*3600 + n(m[3])*60 + n(m[4])
	return fmt.Sprintf("%02d:%02d:%02d", total/3600, total%3600/60, total%60), nil
}

var videoIDRes = []*regexp.Regexp{
	regexp.MustCompile(`[?&]v=([A-Za-z0-9_-]{11})`),
	regexp.MustCompile(`youtu\.be/([A-Za-z0-9_-]{11})`),
	regexp.MustCompile(`/(?:live|shorts|embed)/([A-Za-z0-9_-]{11})`),
}

// ExtractVideoID はさまざまな表記のYouTube URLから動画IDを取り出す。
func ExtractVideoID(u string) string {
	for _, re := range videoIDRes {
		if m := re.FindStringSubmatch(u); m != nil {
			return m[1]
		}
	}
	return ""
}
