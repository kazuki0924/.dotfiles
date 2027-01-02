#!/bin/bash
# システム設定の画面では変えられない、キーボードの設定だけを行う。主に VS Code の Vim 拡張機能のため。
# ほかの Mac の設定は README の 3-2 に沿って画面から行う。
#   scripts/keyboard.sh          設定する(ログインし直すと反映される)
#   scripts/keyboard.sh --undo   macOS の標準に戻す
set -euo pipefail

case "${1:-}" in
  "")
    # キーを長押ししたとき、アクセント付き文字の候補を出さずに、同じ文字を繰り返す(Vim で j や k を押し続けるため)
    defaults write -g ApplePressAndHoldEnabled -bool false
    # 長押ししてから繰り返しが始まるまでの時間。画面で選べる最短は 15
    defaults write -g InitialKeyRepeat -int 10
    # 繰り返しの間隔。画面で選べる最速は 2
    defaults write -g KeyRepeat -int 1
    echo "キーボードの設定をしました。ログアウトしてログインし直すと反映されます。" ;;
  --undo)
    for key in ApplePressAndHoldEnabled InitialKeyRepeat KeyRepeat; do
      defaults delete -g "$key" 2>/dev/null || true
    done
    echo "macOS の標準に戻しました。ログアウトしてログインし直すと反映されます。" ;;
  *) echo "使い方: scripts/keyboard.sh [--undo]" >&2; exit 2 ;;
esac
