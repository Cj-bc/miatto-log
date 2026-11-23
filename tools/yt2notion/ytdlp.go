package main

import (
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"os"
	"os/exec"
)

// ytdlpBatch は yt-dlp 1回の呼び出しで渡す動画数（起動コストの節約）。
const ytdlpBatch = 20

type ytdlpInfo struct {
	ID      string        `json:"id"`
	Formats []ytdlpFormat `json:"formats"`
}

type ytdlpFormat struct {
	Width  *int   `json:"width"`
	Height *int   `json:"height"`
	VCodec string `json:"vcodec"`
}

// Resolutions は yt-dlp で各動画の最大解像度（"1080p" など）を取得する。
// 取得に失敗した動画は結果に含まれない。
func Resolutions(bin string, ids []string) (map[string]string, error) {
	res := map[string]string{}
	for i := 0; i < len(ids); i += ytdlpBatch {
		end := min(i+ytdlpBatch, len(ids))
		fmt.Printf("  解像度を取得中 %d-%d/%d\n", i+1, end, len(ids))
		if err := ytdlpRun(bin, ids[i:end], res); err != nil {
			return nil, err
		}
	}
	return res, nil
}

func ytdlpRun(bin string, ids []string, res map[string]string) error {
	args := []string{"-j", "--skip-download", "--no-warnings", "--ignore-errors", "--no-playlist", "--"}
	for _, id := range ids {
		args = append(args, "https://www.youtube.com/watch?v="+id)
	}
	cmd := exec.Command(bin, args...)
	cmd.Stderr = os.Stderr
	stdout, err := cmd.StdoutPipe()
	if err != nil {
		return err
	}
	if err := cmd.Start(); err != nil {
		if errors.Is(err, exec.ErrNotFound) {
			return fmt.Errorf("yt-dlp が見つかりません（インストールするか -yt-dlp でパスを指定してください）: %w", err)
		}
		return err
	}
	dec := json.NewDecoder(stdout)
	for {
		var info ytdlpInfo
		if err := dec.Decode(&info); err == io.EOF {
			break
		} else if err != nil {
			_ = cmd.Wait()
			return fmt.Errorf("yt-dlp の出力を解析できません: %w", err)
		}
		if r := maxResolution(info.Formats); r != "" {
			res[info.ID] = r
		}
	}
	// --ignore-errors でも一部の動画が失敗すると終了コードが非0になるので、
	// 個別の失敗は呼び出し側で「取得できなかった動画」として扱い、ここではエラーにしない。
	_ = cmd.Wait()
	return nil
}

// maxResolution は映像フォーマットの中で最大の解像度を "1080p" の形で返す。
// 縦動画（ショート）でも横動画と同じ呼び方になるよう、幅と高さの短い方を使う。
func maxResolution(formats []ytdlpFormat) string {
	best := 0
	for _, f := range formats {
		if f.VCodec == "none" || f.Height == nil || *f.Height <= 0 {
			continue // 音声のみ・ストーリーボード
		}
		p := *f.Height
		if f.Width != nil && *f.Width > 0 && *f.Width < p {
			p = *f.Width
		}
		best = max(best, p)
	}
	if best == 0 {
		return ""
	}
	return fmt.Sprintf("%dp", best)
}
