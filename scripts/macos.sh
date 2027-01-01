#!/bin/bash
# macOS の設定とショートカット。
#   scripts/macos.sh          適用する
#   scripts/macos.sh --check  変更せず、今のMacとの差だけを表示する
set -euo pipefail
DIR="$(cd "$(dirname "$0")/.." && pwd)"
MODE="${1:-apply}"
DIFFS=0

# set_ <domain> <key> <type> <value>  (domain が @g ならそのMac固有の全体設定、@xxx ならMac固有のドメイン)
set_() {
  local domain="$1" key="$2" type="$3" value="$4" host="" want="$4" now
  if [[ "$domain" == @* ]]; then host="-currentHost"; domain="${domain#@}"; fi
  [[ "$domain" == g ]] && domain="-g"
  if [[ "$MODE" == "--check" ]]; then
    [[ "$type" == bool ]] && { [[ "$value" == true ]] && want=1 || want=0; }
    now="$(defaults $host read "$domain" "$key" 2>/dev/null || echo "(未設定)")"
    if [[ "$now" != "$want" ]]; then echo "差: $1 $key  今=$now  設定=$want"; DIFFS=$((DIFFS + 1)); fi
  else
    defaults $host write "$domain" "$key" "-$type" "$value"
  fi
}

# --- キーボード ---
set_ g InitialKeyRepeat int 10                 # システム設定の画面で選べる最速より速い
set_ g KeyRepeat int 1
set_ g ApplePressAndHoldEnabled bool false     # 長押しで文字候補を出さない
set_ g com.apple.keyboard.fnState bool true    # F1、F2 などを標準のファンクションキーに
set_ g AppleKeyboardUIMode int 2               # Tab でボタンなども選べる
set_ com.apple.HIToolbox AppleFnUsageType int 1   # 地球儀(fn)キーで入力切替
set_ g NSAutomaticSpellingCorrectionEnabled bool false
set_ g NSAutomaticCapitalizationEnabled bool false
set_ g NSAutomaticPeriodSubstitutionEnabled bool false
set_ g NSAutomaticQuoteSubstitutionEnabled bool false
set_ g NSAutomaticDashSubstitutionEnabled bool false

# Caps Lock は Karabiner で hyper にするので、macOS 側の割り当ては外しておく
if [[ "$MODE" == "--check" ]]; then "$DIR/scripts/reset-capslock.sh" --check || DIFFS=$((DIFFS + 1))
else "$DIR/scripts/reset-capslock.sh"; fi

# --- トラックパッド、マウス ---
set_ g com.apple.trackpad.scaling float 3
set_ g com.apple.scrollwheel.scaling float 1.7
set_ g com.apple.trackpad.forceClick bool false
set_ com.apple.AppleMultitouchTrackpad Clicking bool true
set_ com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking bool true
set_ @g com.apple.mouse.tapBehavior int 1

# --- 見た目、Dock、メニューバー ---
set_ g AppleInterfaceStyle string Dark
set_ g AppleScrollerPagingBehavior bool true   # スクロールバーのクリック位置へ移動
set_ g NSTableViewDefaultSizeMode int 2
set_ g NSCloseAlwaysConfirmsChanges bool true
set_ com.apple.dock autohide bool true
set_ com.apple.dock wvous-br-corner int 1      # 右下のホットコーナーを無効に
set_ com.apple.WindowManager GloballyEnabled bool true   # ステージマネージャ
set_ com.apple.menuextra.clock ShowSeconds bool true
set_ com.apple.menuextra.clock ShowAMPM bool true
set_ com.apple.menuextra.clock ShowDayOfWeek bool true
set_ com.apple.menuextra.clock FlashDateSeparators bool true
set_ com.apple.menuextra.clock ShowDate int 0
set_ @com.apple.controlcenter BatteryShowPercentage bool true
set_ @com.apple.controlcenter Sound int 18     # 音量を常にメニューバーに表示

# --- Finder、スクリーンショット ---
set_ g AppleShowAllExtensions bool true
set_ com.apple.finder FXPreferredViewStyle string clmv   # カラム表示
set_ com.apple.finder FXDefaultSearchScope string SCcf   # 今のフォルダを検索
set_ com.apple.finder NewWindowTarget string PfDo        # 新規ウィンドウは書類フォルダ
set_ com.apple.finder NewWindowTargetPath string "file://$HOME/Documents/"
set_ com.apple.finder ShowHardDrivesOnDesktop bool false
set_ com.apple.finder ShowExternalHardDrivesOnDesktop bool false
set_ com.apple.finder ShowRemovableMediaOnDesktop bool false
set_ com.apple.finder ShowMountedServersOnDesktop bool false
set_ com.apple.finder FXRemoveOldTrashItems bool true    # 30日後にゴミ箱から削除
set_ com.apple.screencapture target string clipboard

# --- キーボードショートカット(システム設定 > キーボード > キーボードショートカット) ---
HOTKEYS="$DIR/macos/symbolichotkeys.plist"
if [[ "$MODE" == "--check" ]]; then
  if ! diff -q <(defaults export com.apple.symbolichotkeys - | plutil -extract AppleSymbolicHotKeys xml1 -o - -) \
               <(plutil -extract AppleSymbolicHotKeys xml1 -o - "$HOTKEYS") >/dev/null; then
    echo "差: キーボードショートカット"; DIFFS=$((DIFFS + 1))
  fi
  echo "差は ${DIFFS} 件です"
  [[ "$DIFFS" -eq 0 ]]
else
  defaults import com.apple.symbolichotkeys "$HOTKEYS"
  killall Dock Finder SystemUIServer ControlCenter 2>/dev/null || true
  echo "Mac の設定を適用しました。ログアウトしてログインし直すと、すべて反映されます。"
fi
