#!/bin/bash
# この Mac にしかない作業が残っているリポジトリを表示する。Mac を消去する前に使う。
# 読み取りだけで、ファイルもリポジトリも変えない。リモートには接続できるかだけを確かめる。
#   scripts/check-repos.sh [調べるフォルダ]   省略するとホームフォルダ
set -uo pipefail
ROOT="${1:-$HOME}"

check() {
  local repo="$1" changed stashed unpushed remote=取得可
  changed=$(git -C "$repo" --no-optional-locks status --porcelain 2>/dev/null | wc -l | tr -d ' ')
  stashed=$(git -C "$repo" stash list 2>/dev/null | wc -l | tr -d ' ')
  unpushed=$(git -C "$repo" log --branches --not --remotes --oneline 2>/dev/null | wc -l | tr -d ' ')
  # パスワードなどの入力は求めず、つながらなければ取得不可とする
  GIT_TERMINAL_PROMPT=0 GIT_SSH_COMMAND='ssh -o BatchMode=yes -o ConnectTimeout=5' \
    git -C "$repo" ls-remote origin HEAD >/dev/null 2>&1 </dev/null || remote=取得不可
  if [[ "$changed$stashed$unpushed$remote" != "000取得可" ]]; then
    echo "$repo: 未コミット $changed / stash $stashed / 未push $unpushed / リモート $remote"
  fi
}

if [[ "${CHECK_ONE:-}" == 1 ]]; then check "$1"; exit 0; fi

# ツールが自動で取得したもの(プラグイン、パッケージ、キャッシュ)は除く
find "$ROOT" -maxdepth 7 \( -name Library -o -name node_modules -o -name .cache -o -name .zinit -o -name .tmux \
  -o -name .vscode -o -name .vscode-insiders -o -name .cursor -o -name .npm -o -name .Trash \
  -o -path "$ROOT/go" -o -path "$ROOT/.claude" \) -prune \
  -o -name .git -print0 -prune 2>/dev/null |
  while IFS= read -r -d '' g; do printf '%s\0' "${g%/.git}"; done |
  CHECK_ONE=1 xargs -0 -n 1 -P 8 "$0" | sort
echo "調べ終わりました。上に何も出ていなければ、調べた範囲に、ここにしかない作業はありません。"
