#!/bin/bash
# この Mac にしかない作業が残っているリポジトリを表示する。Mac を消去する前に使う。
# 読み取りだけで、ファイルもリポジトリも変えない。リモートには、つながるかと、今あるブランチを確かめるために接続する。
#   scripts/check-repos.sh [調べるフォルダ]   省略するとホームフォルダ。外付けディスクなどは場所を書いて別に調べる
# 終了コード: 0 は残っている作業なし、1 は残っている作業か調べられなかった場所がある、2 は調べること自体に失敗した
set -uo pipefail
export LC_ALL=C GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1
# パスワードなどの入力は求めず、つながらなければ取得不可とする
export GIT_TERMINAL_PROMPT=0 GIT_SSH_COMMAND='ssh -o BatchMode=yes -o ConnectTimeout=5'

fail() { echo "失敗: $1。この結果で、作業が残っていないとは判断できません。" >&2; exit 2; }
count() { wc -l | tr -d ' '; }

# どのブランチ、タグ、worktree からたどれて、標準入力の ^コミット からはたどれないものを数える。stash は別に数える
only_here() { git -C "$1" rev-list --count --exclude=refs/stash --exclude='refs/remotes/*' --all --stdin 2>/dev/null; }

check() {
  local repo="$1" tmp r sha name remotes remote=取得可 bad="" changed=0 stashed unpushed total gone errors=""
  git -C "$repo" rev-parse --git-dir >/dev/null 2>&1 || { echo "$repo: Git で開けないので調べられない"; return; }
  tmp="$(mktemp -d)" || { echo "$repo: 一時フォルダを作れないので調べられない"; return; }

  if [[ "$(git -C "$repo" rev-parse --is-bare-repository 2>/dev/null)" != true ]]; then
    if git -C "$repo" -c core.fsmonitor=false status --porcelain --untracked-files=normal >"$tmp/status" 2>/dev/null; then
      changed="$(count <"$tmp/status")"
    else changed="?"; errors=1; fi
  fi
  if ! git -C "$repo" rev-parse -q --verify refs/stash >/dev/null 2>&1; then stashed=0
  elif git -C "$repo" log -g --format=%H refs/stash -- >"$tmp/stash" 2>/dev/null; then stashed="$(count <"$tmp/stash")"
  else stashed="?"; errors=1; fi

  # known: 手元の記録でリモートにあるコミット / live: そのうち、リモートに今もあると確かめられたもの
  : >"$tmp/known"; : >"$tmp/live"
  remotes="$(git -C "$repo" remote 2>/dev/null)"
  [[ -n "$remotes" ]] || remote=なし
  while IFS= read -r r; do
    [[ -n "$r" ]] || continue
    git -C "$repo" for-each-ref --format='%(objectname) %(refname)' "refs/remotes/$r/" 2>/dev/null |
      grep -v "/HEAD\$" >"$tmp/tracking"
    sed 's/^\([0-9a-f]*\) .*/^\1/' "$tmp/tracking" >>"$tmp/known"
    if git -C "$repo" ls-remote "$r" >"$tmp/refs" 2>/dev/null </dev/null; then
      # 手元にもあるコミットだけを使う。無いものを渡すと数えられない
      cut -f1 "$tmp/refs" | sort -u | git -C "$repo" cat-file --batch-check='%(objectname) %(objecttype)' 2>/dev/null |
        sed -nE 's/^([0-9a-f]+) (commit|tag)$/^\1/p' >"$tmp/found"
      cat "$tmp/found" >>"$tmp/known"; cat "$tmp/found" >>"$tmp/live"
      # 手元の記録は、同じ名前のブランチがリモートに今もあるときだけ信じる
      while read -r sha name; do
        name="${name#refs/remotes/}"; name="${name#"$r"/}"
        if cut -f2 "$tmp/refs" | grep -Fx "refs/heads/$name" >/dev/null; then echo "^$sha"; fi
      done <"$tmp/tracking" >>"$tmp/live"
    else
      bad="$bad $r"
      sed 's/^\([0-9a-f]*\) .*/^\1/' "$tmp/tracking" >>"$tmp/live"
    fi
  done <<<"$remotes"
  [[ -z "$bad" ]] || remote="取得不可(${bad# })"

  if unpushed="$(only_here "$repo" <"$tmp/known")" && total="$(only_here "$repo" <"$tmp/live")"; then gone=$((total - unpushed))
  else unpushed="?"; gone="?"; errors=1; fi
  rm -rf "$tmp"

  if [[ -n "$errors" || "$changed/$stashed/$unpushed/$gone/$remote" != "0/0/0/0/取得可" ]]; then
    echo "$repo: 未コミット $changed / stash $stashed / 未push $unpushed / リモートで消えたブランチだけにある $gone / リモート $remote${errors:+ / ?は調べられなかった}"
  fi
}

if [[ "${1:-}" == --one ]]; then check "$2"; exit 0; fi

git --version >/dev/null 2>&1 || fail "git を実行できません"
ROOT="$(cd "${1:-$HOME}" 2>/dev/null && pwd -P)" || fail "フォルダを開けません: ${1:-$HOME}"
SELF="$(cd "$(dirname "$0")" && pwd)/$(basename "$0")"
WORK="$(mktemp -d)" || fail "一時フォルダを作れません"
trap 'rm -rf "$WORK"' EXIT

# ツールが自動で取得したもの(パッケージ、プラグイン、キャッシュ)は除く。深さは制限しない
SKIP=(Library .cache .zinit .tmux .vscode .vscode-insiders .cursor .npm .Trash go .claude)
prune=(-name node_modules)
for d in "${SKIP[@]}"; do prune+=(-o -path "$ROOT/$d"); done
# .git がないリポジトリ(bare)は、HEAD というファイルを手がかりに探す
find "$ROOT" \( "${prune[@]}" \) -prune -o -name .git -print0 -prune -o -type f -name HEAD -print0 >"$WORK/found" 2>"$WORK/errors"

while IFS= read -r -d '' p; do
  d="$(dirname "$p")"
  if [[ "${p##*/}" == .git || ( -d "$d/objects" && -d "$d/refs" ) ]]; then printf '%s\0' "$d"; fi
done <"$WORK/found" >"$WORK/repos"
repos="$(tr -cd '\0' <"$WORK/repos" | wc -c | tr -d ' ')"

if [[ "$repos" -gt 0 ]]; then
  xargs -0 -n 1 -P 8 /bin/bash "$SELF" --one <"$WORK/repos" >"$WORK/result" || fail "リポジトリを調べる途中で止まりました"
  sort "$WORK/result"
else : >"$WORK/result"; fi

echo
echo "$ROOT の中の $repos 個のリポジトリを調べました。"
echo "調べていない場所: node_modules 、$ROOT の直下の ${SKIP[*]}"
if [[ -s "$WORK/errors" ]]; then
  echo "開けなかった場所($(count <"$WORK/errors") か所)。ここに作業が残っていても分かりません:"
  sed 's/^find: /  /' "$WORK/errors"
fi
if [[ -s "$WORK/result" ]]; then echo "上に出た $(count <"$WORK/result") 個に、この Mac にしかないかもしれない作業があります。"; exit 1; fi
if [[ -s "$WORK/errors" ]]; then echo "開けた場所の中には、この Mac にしかない作業は見つかりませんでした。"; exit 1; fi
echo "調べた範囲に、この Mac にしかない作業は見つかりませんでした。"
