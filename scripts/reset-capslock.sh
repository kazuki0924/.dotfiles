#!/bin/bash
# macOS の「修飾キー」設定で Caps Lock に割り当てた別の役割(Control など)を、すべてのキーボードで外す。
# Caps Lock を hyper にするのは Karabiner の役目なので、macOS 側は標準のままにしておく。
#   scripts/reset-capslock.sh          外す(ログインし直すと反映される)
#   scripts/reset-capslock.sh --check  変更せず、残っている割り当てだけを表示する。残っていれば終了コード 1
set -euo pipefail
CAPS=30064771129   # 0x700000039
SRC=HIDKeyboardModifierMappingSrc
DST=HIDKeyboardModifierMappingDst
found=0
keys="$(defaults -currentHost read -g 2>/dev/null | grep -o 'com\.apple\.keyboard\.modifiermapping\.[0-9-]*' || true)"
for key in $keys; do
  json="$(defaults -currentHost export -g - | plutil -extract "${key//./\\.}" json -o - -)"
  jq -e --argjson c "$CAPS" "any(.[]; .$SRC == \$c and .$DST != \$c)" <<<"$json" >/dev/null || continue
  found=$((found + 1))
  if [[ "${1:-}" == "--check" ]]; then echo "差: Caps Lock に別の割り当てがあります(${key##*.})"; continue; fi
  # Caps Lock 以外の割り当ては残す
  rest=()
  while IFS= read -r dict; do rest+=("$dict"); done < <(jq -r --argjson c "$CAPS" \
    ".[] | select(.$SRC != \$c) | \"<dict><key>$SRC</key><integer>\(.$SRC)</integer><key>$DST</key><integer>\(.$DST)</integer></dict>\"" <<<"$json")
  if [[ ${#rest[@]} -eq 0 ]]; then defaults -currentHost delete -g "$key"
  else defaults -currentHost write -g "$key" -array "${rest[@]}"; fi
  echo "Caps Lock の割り当てを外しました(${key##*.})"
done
[[ "${1:-}" != "--check" || "$found" -eq 0 ]]
