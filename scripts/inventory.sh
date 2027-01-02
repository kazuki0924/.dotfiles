#!/bin/bash
# shellcheck disable=SC2010
# このMacの設定と入っているアプリを書き出す。2台のMacの差分を調べるために使う。
# 読み取りだけで、設定は変えない。鍵、トークン、ファイルの中身は読まない。
#   scripts/inventory.sh [出力先]   省略するとホームの mac-inventory-<機種>.txt に書き、Finder で表示する
export LC_ALL=C LANG=C
MODEL="$(/usr/sbin/sysctl -n hw.model)"
OUT="${1:-$HOME/mac-inventory-$MODEL.txt}"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
BREW=/opt/homebrew/bin/brew; [[ -x "$BREW" ]] || BREW=/usr/local/bin/brew

lines() { sed "s/^/$1 | /"; }   # 行の先頭に分類を付ける

machine() {
  echo "name=$(scutil --get ComputerName)"
  echo "model=$MODEL"
  echo "chip=$(/usr/sbin/sysctl -n machdep.cpu.brand_string)"
  echo "memory_gb=$(( $(/usr/sbin/sysctl -n hw.memsize) / 1073741824 ))"
  echo "macos=$(sw_vers -productVersion)"
}

apps() {
  local d a v src
  for d in /Applications /Applications/Utilities "$HOME/Applications"; do
    for a in "$d"/*.app; do
      [[ -d "$a" ]] || continue
      v="$(/usr/bin/defaults read "$a/Contents/Info" CFBundleShortVersionString 2>/dev/null)"
      src=""; [[ -e "$a/Contents/_MASReceipt/receipt" ]] && src=" (App Store)"
      echo "$(basename "$a" .app) = ${v:-?}$src"
    done
  done | sort -u
}

read_keys() { # read_keys <domain> <host: any|current> <key...>
  local domain="$1" host="$2" k v; shift 2
  for k in "$@"; do
    if [[ "$host" == current ]]; then v="$(/usr/bin/defaults -currentHost read "$domain" "$k" 2>/dev/null)"
    else v="$(/usr/bin/defaults read "$domain" "$k" 2>/dev/null)"; fi
    [[ -n "$v" ]] || v="(未設定)"
    echo "$domain $k = $(printf '%s' "$v" | tr -s ' \n' '  ' | cut -c1-200)"
  done
}

settings() {
  read_keys -g any AppleInterfaceStyle AppleInterfaceStyleSwitchesAutomatically AppleAccentColor AppleHighlightColor \
    AppleLanguages AppleLocale AppleShowAllExtensions AppleShowScrollBars AppleScrollerPagingBehavior \
    InitialKeyRepeat KeyRepeat ApplePressAndHoldEnabled AppleKeyboardUIMode com.apple.keyboard.fnState \
    com.apple.swipescrolldirection com.apple.trackpad.scaling com.apple.mouse.scaling com.apple.scrollwheel.scaling \
    com.apple.trackpad.forceClick NSAutomaticCapitalizationEnabled NSAutomaticSpellingCorrectionEnabled \
    NSAutomaticPeriodSubstitutionEnabled NSAutomaticQuoteSubstitutionEnabled NSAutomaticDashSubstitutionEnabled \
    NSTableViewDefaultSizeMode NSCloseAlwaysConfirmsChanges NSQuitAlwaysKeepsWindows AppleActionOnDoubleClick \
    AppleMiniaturizeOnDoubleClick AppleSpacesSwitchOnActivate AppleWindowTabbingMode _HIHideMenuBar
  read_keys com.apple.dock any autohide orientation tilesize largesize magnification mineffect minimize-to-application \
    show-recents mru-spaces expose-group-apps launchanim wvous-tl-corner wvous-tr-corner wvous-bl-corner wvous-br-corner
  read_keys com.apple.finder any AppleShowAllFiles ShowPathbar ShowStatusBar FXPreferredViewStyle FXDefaultSearchScope \
    FXEnableExtensionChangeWarning _FXShowPosixPathInTitle _FXSortFoldersFirst NewWindowTarget FXRemoveOldTrashItems \
    ShowExternalHardDrivesOnDesktop ShowHardDrivesOnDesktop ShowRemovableMediaOnDesktop ShowMountedServersOnDesktop
  read_keys com.apple.AppleMultitouchTrackpad any Clicking Dragging TrackpadRightClick TrackpadCornerSecondaryClick \
    TrackpadThreeFingerDrag TrackpadThreeFingerTapGesture TrackpadThreeFingerHorizSwipeGesture TrackpadThreeFingerVertSwipeGesture \
    TrackpadFourFingerHorizSwipeGesture TrackpadFourFingerVertSwipeGesture TrackpadTwoFingerFromRightEdgeSwipeGesture \
    FirstClickThreshold SecondClickThreshold
  read_keys com.apple.screencapture any target location type disable-shadow show-thumbnail
  read_keys com.apple.WindowManager any GloballyEnabled AutoHide EnableStandardClickToShowDesktop EnableTilingByEdgeDrag
  read_keys com.apple.spaces any spans-displays
  read_keys com.apple.menuextra.clock any ShowSeconds ShowAMPM Show24Hour ShowDate ShowDayOfWeek FlashDateSeparators
  read_keys com.apple.HIToolbox any AppleFnUsageType
  read_keys -g current com.apple.mouse.tapBehavior
  read_keys com.apple.controlcenter current BatteryShowPercentage Sound Bluetooth WiFi StageManager FocusModes NowPlaying
  read_keys com.raycast.macos any raycastGlobalHotkey navigationCommandStyleIdentifierKey
  read_keys dev.warp.Warp-Stable any VimModeEnabled OverrideOpacity FontSize SystemTheme QuakeModeEnabled HonorPS1
}

inputs() {
  /usr/bin/defaults read com.apple.HIToolbox AppleEnabledInputSources 2>/dev/null |
    sed -nE 's/^ *"?(Input Mode|KeyboardLayout Name|Bundle ID)"? = "?([^";]*)"?;$/\1=\2/p' | sort -u
}

hotkeys() {
  local id e p
  /usr/bin/defaults export com.apple.symbolichotkeys "$TMP/h.plist" 2>/dev/null || return
  for id in $(plutil -extract AppleSymbolicHotKeys raw -o - "$TMP/h.plist" 2>/dev/null | sort -n); do
    e="$(plutil -extract "AppleSymbolicHotKeys.$id.enabled" raw -o - "$TMP/h.plist" 2>/dev/null)"
    p="$(plutil -extract "AppleSymbolicHotKeys.$id.value.parameters" json -o - "$TMP/h.plist" 2>/dev/null)" || p=""
    echo "id $id enabled=$e keys=$p"
  done
}

dock_apps() {
  /usr/bin/defaults read com.apple.dock persistent-apps 2>/dev/null | sed -nE 's/^ *"file-label" = "?([^";]*)"?;$/\1/p'
}

extensions() {
  local d
  for d in "$HOME/.vscode-insiders" "$HOME/.vscode" "$HOME/.cursor"; do
    ls "$d/extensions" 2>/dev/null | grep -v '\.json$' | sed -E 's/-[0-9]+\.[0-9].*//' | sort -u | sed "s/^/$(basename "$d") /"
  done
}

{
  machine | lines machine
  apps | lines app
  if [[ -x "$BREW" ]]; then
    export HOMEBREW_NO_AUTO_UPDATE=1
    "$BREW" leaves 2>/dev/null | lines brew
    "$BREW" list --cask -1 2>/dev/null | lines cask
  else echo "brew | (Homebrew なし)"; fi
  settings | lines setting
  hotkeys | lines hotkey
  inputs | lines input
  dock_apps | lines dock
  extensions | lines extension
  ls "$HOME/Library/Fonts" /Library/Fonts 2>/dev/null | grep -iE '\.(ttf|otf|ttc)$' | sort -u | lines font
  ls "$HOME/Library/LaunchAgents" /Library/LaunchAgents /Library/LaunchDaemons 2>/dev/null | grep '\.plist$' | sort -u | lines startup
  pmset -g custom 2>/dev/null | sed -E 's/^ +//; s/ +/ /g' | awk '/Power:$/{s=$1;next} NF{print s, $0}' | grep -v hibernatefile | lines power
  for f in .dotfiles .zshrc .gitconfig .config/karabiner .config/Hammerspoon2; do
    if [[ -L "$HOME/$f" ]]; then echo "$f = リンク"; elif [[ -e "$HOME/$f" ]]; then echo "$f = あり"; else echo "$f = なし"; fi
  done | lines config
} > "$OUT"
echo "書き出しました: $OUT($(wc -l < "$OUT" | tr -d ' ') 行)"
if [[ $# -eq 0 ]]; then open -R "$OUT"; fi
