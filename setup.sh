#!/bin/bash
# 新しい Mac のセットアップ。何度実行しても問題ない。
#   ./setup.sh               全部を順に実行する
#   ./setup.sh link vscode   指定した手順だけを実行する
# brew と apps は Mac のパスワードを求めるので、本人がターミナルで実行する。
# 手順: keyboard brew apps link vscode chrome(それぞれの内容は README の「スクリプトがすること」)
# Mac の設定と Dock は、README の 3-2 と 3-4 に沿って画面から行う。
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
BREW=/opt/homebrew/bin/brew
CODE="/Applications/Visual Studio Code - Insiders.app/Contents/Resources/app/bin/code"
FAILED=()

step_keyboard() { "$DIR/scripts/keyboard.sh"; }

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

# own <ファイル> <読み込む設定ファイル>  ファイルを、リポジトリの設定を読み込むだけの普通のファイルにする。
# アプリや git config --global が書き足す内容が、公開リポジトリに入らないようにするため、リンクにはしない。
# すでに読み込んでいれば、書き足された内容ごとそのまま残す
own() {
  local dst="$1" src="$DIR/$2" kind="$2"
  mkdir -p "$(dirname "$dst")"
  if [[ -f "$dst" && ! -L "$dst" ]] && loads "$dst" "$src" "$kind"; then return; fi
  if [[ "$(readlink "$dst" 2>/dev/null)" == "$src" ]]; then rm "$dst"   # 以前の setup.sh が作ったリンク
  elif [[ -e "$dst" || -L "$dst" ]]; then mv "$dst" "$dst.bak.$(date +%Y%m%d%H%M%S)"; fi
  local note="この Mac だけの設定を書くファイル。公開リポジトリには入らない。共通の設定は次で読み込む"
  case "$kind" in *.js) echo "// $note" ;; *) echo "# $note" ;; esac > "$dst"
  case "$kind" in
    git/config) git config --file "$dst" include.path "$src" ;;
    *.js) printf 'require("%s")\n' "$src" >> "$dst" ;;
    *) printf 'source %q\n' "$src" >> "$dst" ;;
  esac
  echo "作成: $dst"
}

loads() {
  case "$3" in
    git/config) git config --file "$1" --get-all include.path | grep -Fx -- "$2" >/dev/null ;;
    *.js) grep -Fx -- "require(\"$2\")" "$1" >/dev/null ;;
    *) grep -Fx -- "$(printf 'source %q' "$2")" "$1" >/dev/null ;;
  esac
}

step_link() {
  local user="$HOME/Library/Application Support/Code - Insiders/User"
  own "$HOME/.zshrc" zsh/zshrc
  own "$HOME/.gitconfig" git/config
  link git/ignore "$HOME/.gitignore_global"
  link karabiner "$HOME/.config/karabiner"      # Karabiner はフォルダごとリンクする必要がある
  own "$HOME/.config/Hammerspoon2/init.js" hammerspoon/compiled/init.js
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

# Chrome が起動時に読むフォルダに、拡張機能の ID を書いたファイルを置く。Chrome がストアから取得し、
# 本人が画面で有効にするまでは動かない。ファイルを消すと、Chrome はその拡張機能もアンインストールする。
# そのため、一覧にないファイルは消さずに、名前だけを表示する
step_chrome() {
  local dir="$HOME/Library/Application Support/Google/Chrome/External Extensions"
  local json='{"external_update_url":"https://clients2.google.com/service/update2/crx"}'
  local list="$DIR/chrome/extensions.txt" id name file
  mkdir -p "$dir"
  while read -r id name; do
    [[ -n "$id" ]] || continue
    if [[ ! "$id" =~ ^[a-p]{32}$ ]]; then echo "ID の形が違います: $id $name" >&2; return 1; fi
    if [[ -L "$dir/$id.json" && ! -e "$dir/$id.json" ]]; then rm "$dir/$id.json"; fi   # リンク先のないリンク
    if [[ -e "$dir/$id.json" ]]; then echo "指定済み: $name"; continue; fi
    printf '%s\n' "$json" > "$dir/$id.json"
    echo "追加: $name"
  done < "$list"
  for file in "$dir"/*.json; do
    id="$(basename "$file" .json)"
    grep -q "^$id " "$list" || echo "一覧にない指定(そのまま残します): https://chromewebstore.google.com/detail/$id"
  done
  echo "Chrome を終了して開き直し、確認の画面で拡張機能を有効にしてください。"
}

[[ $# -gt 0 ]] || set -- keyboard brew apps link vscode chrome
for s in "$@"; do
  case "$s" in keyboard|brew|apps|link|vscode|chrome) ;; *) echo "知らない手順です: $s" >&2; exit 2 ;; esac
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
