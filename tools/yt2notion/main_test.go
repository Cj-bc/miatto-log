package main

import (
	"strings"
	"testing"
	"unicode/utf16"
)

func TestFormatISODuration(t *testing.T) {
	cases := map[string]string{
		"PT15M":      "00:15:00",
		"PT1H2M3S":   "01:02:03",
		"PT45S":      "00:00:45",
		"PT12H":      "12:00:00",
		"P1DT2H":     "26:00:00",
		"P0D":        "00:00:00",
		"PT10H5M59S": "10:05:59",
	}
	for in, want := range cases {
		got, err := FormatISODuration(in)
		if err != nil || got != want {
			t.Errorf("%s: got %q, %v; want %q", in, got, err, want)
		}
	}
	if _, err := FormatISODuration("garbage"); err == nil {
		t.Error("expected error")
	}
}

func TestExtractVideoID(t *testing.T) {
	cases := map[string]string{
		"https://www.youtube.com/watch?v=dQw4w9WgXcQ":            "dQw4w9WgXcQ",
		"https://www.youtube.com/watch?list=x&v=dQw4w9WgXcQ&t=1": "dQw4w9WgXcQ",
		"https://youtu.be/dQw4w9WgXcQ?si=abc":                    "dQw4w9WgXcQ",
		"https://www.youtube.com/live/dQw4w9WgXcQ?feature=share": "dQw4w9WgXcQ",
		"https://youtube.com/shorts/dQw4w9WgXcQ":                 "dQw4w9WgXcQ",
		"https://example.com/":                                   "",
	}
	for in, want := range cases {
		if got := ExtractVideoID(in); got != want {
			t.Errorf("%s: got %q want %q", in, got, want)
		}
	}
}

func TestRichTextChunks(t *testing.T) {
	s := strings.Repeat("あ", 1999) + "😀" + strings.Repeat("b", 3000)
	parts := richText(s)
	var joined strings.Builder
	for _, p := range parts {
		c := p["text"].(map[string]string)["content"]
		if n := len(utf16.Encode([]rune(c))); n > 2000 {
			t.Errorf("chunk too long: %d", n)
		}
		joined.WriteString(c)
	}
	if joined.String() != s {
		t.Error("chunks do not reassemble original")
	}
	if len(richText("")) != 0 {
		t.Error("empty string should yield no chunks")
	}
}

func TestConvertVideoLive(t *testing.T) {
	var v ytVideo
	v.ID = "abcdefghijk"
	v.Snippet.PublishedAt = "2026-01-01T00:00:00Z"
	v.ContentDetails.Duration = "PT2H"
	v.LiveStreamingDetails = &struct {
		ActualStartTime string `json:"actualStartTime"`
		ActualEndTime   string `json:"actualEndTime"`
	}{ActualStartTime: "2026-01-02T12:00:00Z"}
	got, err := convertVideo(v)
	if err != nil {
		t.Fatal(err)
	}
	if got.Type != "配信" || got.Date.Day() != 2 || got.Duration != "02:00:00" {
		t.Errorf("unexpected: %+v", got)
	}
}

func TestMaxResolution(t *testing.T) {
	i := func(n int) *int { return &n }
	formats := []ytdlpFormat{
		{Width: i(48), Height: i(27), VCodec: "none"}, // ストーリーボード
		{VCodec: "opus"}, // 音声のみ
		{Width: i(1280), Height: i(720), VCodec: "avc1"},
		{Width: i(1920), Height: i(1080), VCodec: "vp9"},
	}
	if got := maxResolution(formats); got != "1080p" {
		t.Errorf("got %q want 1080p", got)
	}
	shorts := []ytdlpFormat{{Width: i(1080), Height: i(1920), VCodec: "avc1"}}
	if got := maxResolution(shorts); got != "1080p" {
		t.Errorf("shorts: got %q want 1080p", got)
	}
	if got := maxResolution(nil); got != "" {
		t.Errorf("empty: got %q", got)
	}
}
