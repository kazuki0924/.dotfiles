#!/bin/bash
# README の 3-2(Mac の設定)と 3-4(Dock)のとおりになっているかを調べる。読み取りだけで、設定は変えない。
#   scripts/check-macos.sh            全部を調べる
#   scripts/check-macos.sh settings   Dock の並び以外を調べる
#   scripts/check-macos.sh dock       Dock の並びだけを調べる
# macOS の更新で設定の保存場所が変わると、画面では正しくても「差」と出ることがある。そのときは画面の表示を正とする。
set -uo pipefail
PART="${1:-all}"
case "$PART" in all|settings|dock) ;; *) echo "使い方: scripts/check-macos.sh [settings|dock]" >&2; exit 2 ;; esac
DIFFS=0
diff_() { echo "差: $1"; DIFFS=$((DIFFS + 1)); }

# want <画面での場所> <ドメイン> <キー> <正しい値> [未設定のときの値]   ドメインの先頭が @ なら、その Mac 固有の設定
want() {
  local label="$1" domain="$2" key="$3" value="$4" now
  if [[ "$domain" == @* ]]; then now="$(defaults -currentHost read "${domain#@}" "$key" 2>/dev/null)"
  else now="$(defaults read "$domain" "$key" 2>/dev/null)"; fi
  [[ -n "$now" ]] || now="${5:-未設定}"
  [[ "$now" == "$value" ]] || diff_ "$label  今=$now  正=$value"
}

check_settings() {
  # ターミナルで行う設定(scripts/keyboard.sh)
  want "scripts/keyboard.sh(長押しで文字を繰り返す)" -g ApplePressAndHoldEnabled 0
  want "scripts/keyboard.sh(繰り返しが始まるまでの時間)" -g InitialKeyRepeat 10
  want "scripts/keyboard.sh(繰り返しの間隔)" -g KeyRepeat 1

  want "Keyboard > Press globe key to" com.apple.HIToolbox AppleFnUsageType 0   # 0 は Do Nothing
  want "Keyboard > Dictation" com.apple.assistant.support "Dictation Enabled" 0 0
  want "Keyboard > Keyboard navigation" -g AppleKeyboardUIMode 2
  want "Keyboard > Keyboard Shortcuts > Function Keys" -g com.apple.keyboard.fnState 1
  local t="Keyboard > Input Sources > Edit"
  want "$t > Correct spelling automatically" -g NSAutomaticSpellingCorrectionEnabled 0
  want "$t > Capitalize words automatically" -g NSAutomaticCapitalizationEnabled 0
  want "$t > Add period with double-space" -g NSAutomaticPeriodSubstitutionEnabled 0
  want "$t > Use smart quotes and dashes(引用符)" -g NSAutomaticQuoteSubstitutionEnabled 0
  want "$t > Use smart quotes and dashes(ダッシュ)" -g NSAutomaticDashSubstitutionEnabled 0
  want "$t > Show inline predictive text" -g NSAutomaticInlinePredictionEnabled 0

  want "Trackpad > Tracking speed" -g com.apple.trackpad.scaling 3
  want "Trackpad > Click" com.apple.AppleMultitouchTrackpad FirstClickThreshold 2   # 2 は Firm
  want "Trackpad > Look up & data detectors" com.apple.AppleMultitouchTrackpad TrackpadThreeFingerTapGesture 2
  want "Trackpad > Tap to click" com.apple.AppleMultitouchTrackpad Clicking 1
  want "Trackpad > More Gestures > Notification Center" com.apple.AppleMultitouchTrackpad TrackpadTwoFingerFromRightEdgeSwipeGesture 0

  want "Appearance > Appearance" -g AppleInterfaceStyle Dark
  want "Appearance > Sidebar icon size" -g NSTableViewDefaultSizeMode 2 2
  want "Appearance > Click in the scroll bar to" -g AppleScrollerPagingBehavior 1

  want "Desktop & Dock > Automatically hide and show the Dock" com.apple.dock autohide 1
  want "Desktop & Dock > Stage Manager" com.apple.WindowManager GloballyEnabled 1
  want "Desktop & Dock > Ask to keep changes when closing documents" -g NSCloseAlwaysConfirmsChanges 1
  want "Desktop & Dock > Drag windows to left or right edge of screen to tile" com.apple.WindowManager EnableTilingByEdgeDrag 0
  want "Desktop & Dock > Drag windows to menu bar to fill screen" com.apple.WindowManager EnableTopTilingByEdgeDrag 0
  want "Desktop & Dock > Tiled windows have margins" com.apple.WindowManager EnableTiledWindowMargins 0
  want "Desktop & Dock > Group windows by application" com.apple.dock expose-group-apps 1
  want "Desktop & Dock > Hot Corners(右下)" com.apple.dock wvous-br-corner 1

  want "Menu Bar > Clock Options > Show the day of the week" com.apple.menuextra.clock ShowDayOfWeek 1 1
  want "Menu Bar > Clock Options > Flash the time separators" com.apple.menuextra.clock FlashDateSeparators 1
  want "Menu Bar > Clock Options > Display the time with seconds" com.apple.menuextra.clock ShowSeconds 1
  want "Menu Bar > Battery Options > Show Percentage" @com.apple.controlcenter BatteryShowPercentage 1
  want "Menu Bar > Sound" @com.apple.controlcenter Sound 18   # 18 は Always Show

  want "Siri > Requests(声での呼び出し)" com.apple.Siri VoiceTriggerUserEnabled 0 0

  want "Finder > General > Hard disks" com.apple.finder ShowHardDrivesOnDesktop 0 0
  want "Finder > General > External disks" com.apple.finder ShowExternalHardDrivesOnDesktop 0
  want "Finder > General > CDs, DVDs, and iPods" com.apple.finder ShowRemovableMediaOnDesktop 0
  want "Finder > General > Connected servers" com.apple.finder ShowMountedServersOnDesktop 0 0
  want "Finder > General > New Finder windows show" com.apple.finder NewWindowTarget PfDo
  want "Finder > Advanced > Show all filename extensions" -g AppleShowAllExtensions 1
  want "Finder > Advanced > Remove items from the Trash after 30 days" com.apple.finder FXRemoveOldTrashItems 1
  want "Finder > Advanced > When performing a search" com.apple.finder FXDefaultSearchScope SCcf
  want "Finder > View > as Columns" com.apple.finder FXPreferredViewStyle clmv
  want "スクリーンショット > Options > Save to" com.apple.screencapture target clipboard

  want "Accessibility > Zoom > Use trackpad gesture to zoom" com.apple.universalaccess closeViewTrackpadGestureZoomEnabled 1
  want "Accessibility > Zoom > Use scroll gesture with modifier keys to zoom" com.apple.universalaccess closeViewScrollWheelToggle 1
  want "Accessibility > Zoom > Modifier key for scroll gesture" com.apple.universalaccess closeViewScrollWheelModifiersInt 262144 262144   # 262144 は Control

  check_hotkeys
  check_capslock
}

# Keyboard > Keyboard Shortcuts。一度も変えていない項目は記録がなく、macOS の標準のままになっている
hotkey() { # hotkey <on|off|set> <番号> <画面での名前>   set は、標準でオフのものをオンにしたかを調べる
  local now
  now="$(plutil -extract "AppleSymbolicHotKeys.$2.enabled" raw -o - - <<<"$HOTKEYS" 2>/dev/null)" || now=""
  case "$1:$now" in
    set:true|set:1) ;;
    set:*) diff_ "$3  今=オフ  正=オン" ;;
    on:false|on:0) diff_ "Keyboard Shortcuts > $3  今=オフ  正=オン" ;;
    off:false|off:0|on:*) ;;
    off:*) diff_ "Keyboard Shortcuts > $3  今=オン  正=オフ" ;;
  esac
}

check_hotkeys() {
  HOTKEYS="$(defaults export com.apple.symbolichotkeys - 2>/dev/null)"
  hotkey off 52 "Dock > Turn Dock hiding on/off"
  hotkey off 53 "Display > Decrease display brightness"
  hotkey off 54 "Display > Increase display brightness"
  hotkey off 33 "Mission Control > Application windows"
  hotkey off 36 "Mission Control > Show Desktop"
  hotkey off 190 "Mission Control > Quick Note"
  hotkey on 79 "Mission Control > Move left a Space"
  hotkey on 81 "Mission Control > Move right a Space"
  hotkey off 13 "Keyboard > Change the way Tab moves focus"
  hotkey off 12 "Keyboard > Turn keyboard access on or off"
  hotkey on 60 "Input Sources > Select the previous input source"
  hotkey on 61 "Input Sources > Select next source in Input menu"
  hotkey off 64 "Spotlight > Show Spotlight search"
  hotkey off 65 "Spotlight > Show Finder search window"
  hotkey off 162 "Accessibility > Show Accessibility controls"
  hotkey off 59 "Accessibility > Turn VoiceOver on or off"
  hotkey off 98 "App Shortcuts > All Applications > Show Help menu"
  hotkey set 15 "Accessibility > Zoom > Use keyboard shortcuts to zoom"
}

# Caps Lock を hyper にするのは Karabiner なので、macOS 側では別の役割を割り当てない
check_capslock() {
  local caps=30064771129 key json   # 0x700000039
  for key in $(defaults -currentHost read -g 2>/dev/null | grep -o 'com\.apple\.keyboard\.modifiermapping\.[0-9-]*'); do
    json="$(defaults -currentHost export -g - | plutil -extract "${key//./\\.}" json -o - -)"
    if jq -e --argjson c "$caps" 'any(.[]; .HIDKeyboardModifierMappingSrc == $c and .HIDKeyboardModifierMappingDst != $c)' <<<"$json" >/dev/null; then
      diff_ "Keyboard Shortcuts > Modifier Keys  Caps Lock に別の役割があります(キーボード ${key##*.})"
    fi
  done
}

# 名前は Mac の言語で変わるので、アプリは識別子で比べる。左から Apps、System Settings、Slack、Claude、Google Chrome
check_dock() {
  local want="com.apple.apps.launcher, com.apple.systempreferences, com.tinyspeck.slackmacgap, com.anthropic.claudefordesktop, com.google.Chrome"
  local now others folders
  now="$(defaults read com.apple.dock persistent-apps 2>/dev/null |
    sed -nE 's/^ *"?bundle-identifier"? = "?([^";]*)"?;$/\1/p' | paste -sd '|' - | sed 's/|/, /g')"
  [[ "$now" == "$want" ]] || diff_ "Dock のアプリ  今=${now:-なし}  正=$want"

  others="$(defaults read com.apple.dock persistent-others 2>/dev/null)"
  folders="$(sed -nE 's/^ *"?_CFURLString"? = "?([^";]*)"?;$/\1/p' <<<"$others" | paste -sd ' ' -)"
  if [[ "$folders" != "file://$HOME/Downloads/" ]]; then
    diff_ "Dock の右側のフォルダ  今=${folders:-なし}  正=Downloads だけ"
  else
    grep -qE '^ *displayas = 1;$' <<<"$others" || diff_ "Dock の Downloads > Display as  正=Folder"
    grep -qE '^ *arrangement = 1;$' <<<"$others" || diff_ "Dock の Downloads > Sort by  正=Name"
    grep -qE '^ *showas = 0;$' <<<"$others" || diff_ "Dock の Downloads > View content as  正=Automatic"
  fi
}

[[ "$PART" == dock ]] || check_settings
[[ "$PART" == settings ]] || check_dock
echo "差は ${DIFFS} 件です"
[[ "$DIFFS" -eq 0 ]]
