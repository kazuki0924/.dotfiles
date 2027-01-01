#!/bin/bash
# 新しい Mac のセットアップ。何度実行しても問題ない。
#   ./setup.sh             全部を順に実行する
#   ./setup.sh link dock   指定した手順だけを実行する
# brew と apps は Mac のパスワードを求めるので、本人がターミナルで実行する。
# 手順: macos brew apps link vscode dock
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
BREW=/opt/homebrew/bin/brew
CODE="/Applications/Visual Studio Code - Insiders.app/Contents/Resources/app/bin/code"
FAILED=()

step_macos() { "$DIR/scripts/macos.sh"; }

step_brew() {
  if [[ -x "$BREW" ]]; then echo "Homebrew は導入済みです"; return; fi
  local script
  script="$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  /bin/bash -c "$script"
}

step_apps() { "$BREW" bundle --file="$DIR/Brewfile"; }

# link <リポジトリ内のパス> <リンクを置く場所>  既存のファイルは消さずに .bak を付けて残す
link() {
  local src="$DIR/$1" dst="$2"
  if [[ "$(readlink "$dst" 2>/dev/null)" == "$src" ]]; then return; fi
  mkdir -p "$(dirname "$dst")"
  if [[ -e "$dst" || -L "$dst" ]]; then mv "$dst" "$dst.bak.$(date +%Y%m%d%H%M%S)"; fi
  ln -s "$src" "$dst"
  echo "リンク: $dst"
}

step_link() {
  local user="$HOME/Library/Application Support/Code - Insiders/User"
  link zsh/zshrc "$HOME/.zshrc"
  link git/config "$HOME/.gitconfig"
  link git/ignore "$HOME/.gitignore_global"
  link karabiner "$HOME/.config/karabiner"      # Karabiner はフォルダごとリンクする必要がある
  link hammerspoon "$HOME/.hammerspoon"
  link vscode/settings.json "$user/settings.json"
  link vscode/keybindings.json "$user/keybindings.json"
  link vscode/snippets "$user/snippets"
}

step_vscode() {
  local ext rc=0
  while IFS= read -r ext; do
    "$CODE" --install-extension "$ext" </dev/null || { echo "入らなかった拡張機能: $ext" >&2; rc=1; }
  done < "$DIR/vscode/extensions.txt"
  return $rc
}

# Dock を下の4つだけにする。今の並びと、右側のフォルダ(ダウンロードなど)は外れる
step_dock() {
  local domain="${DOCK_DOMAIN:-com.apple.dock}" app path rc=0 tiles=()
  for app in "Google Chrome" "Visual Studio Code - Insiders" "Warp" "Slack"; do
    path="/Applications/$app.app"
    [[ -d "$path" ]] || { echo "アプリがないので Dock に入れません: $app" >&2; rc=1; continue; }
    tiles+=("<dict><key>tile-type</key><string>file-tile</string><key>tile-data</key><dict><key>file-label</key><string>$app</string><key>file-data</key><dict><key>_CFURLString</key><string>file://${path// /%20}/</string><key>_CFURLStringType</key><integer>15</integer></dict></dict></dict>")
  done
  [[ ${#tiles[@]} -gt 0 ]] || return 1
  /usr/bin/defaults write "$domain" persistent-apps -array "${tiles[@]}"
  /usr/bin/defaults write "$domain" persistent-others -array
  if [[ "$domain" == com.apple.dock ]]; then killall Dock; fi
  return $rc
}

[[ $# -gt 0 ]] || set -- macos brew apps link vscode dock
for s in "$@"; do
  case "$s" in macos|brew|apps|link|vscode|dock) ;; *) echo "知らない手順です: $s" >&2; exit 2 ;; esac
done
for s in "$@"; do
  echo "==> $s"
  # 1つ失敗しても次へ進み、最後にまとめて知らせる
  set +e; ( set -e; "step_$s" ); rc=$?; set -e
  if [[ $rc -ne 0 ]]; then FAILED+=("$s"); fi
done
if [[ ${#FAILED[@]} -gt 0 ]]; then
  echo "失敗した手順: ${FAILED[*]}(./setup.sh ${FAILED[*]} でやり直せます)" >&2; exit 1
fi
echo "完了しました。README の次の手順へ進んでください。"
