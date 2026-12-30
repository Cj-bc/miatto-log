// 冊子に載せるバージョン名とコミットハッシュ。どちらもコンパイル時の --input で渡す
//
//   typst compile --font-path assets/fonts \
//     --input version=$(git describe --tags --abbrev=0) --input commit=$(git rev-parse --short HEAD) master.typ

#let _tag = sys.inputs.at("version", default: "")

// 表紙・本扉・奥付のバージョン名。Git のタグ（v0.1.1 など）の先頭の v を取って「vol. 0.1.1」にする
#let volume = if _tag == "" { "開発版" } else { "vol. " + _tag.trim("v", at: start, repeat: false) }

// 奥付に載せる、ビルドした原稿のコミットハッシュ
#let commit = sys.inputs.at("commit", default: "未指定")
