"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.toggle = toggle;
exports.site = site;
exports.stash = stash;
// どのアプリからでも Chrome を操作する。
// ページの中の操作は Surfingkeys に任せ、ここには、ほかのアプリを使っているときや、
// かな入力のとき、PDF など Surfingkeys のキーが届かないページで使うものだけを置く。
const guard = require("./guard.js");
const CHROME = 'com.google.Chrome';
// chrome/surfingkeys.js の STAGING と同じフォルダ。絵文字だけ、英語だけの名前でもよい
const STAGING = ['🧊 icebox', '🧊', 'icebox'];
// AppleScript を実行し、結果を返す。失敗したら null。初めてのときは、Chrome の操作を許可するか macOS が聞く
async function script(source) {
    const { success, raw } = await hs.osascript.applescript(source);
    if (success)
        return raw;
    console.error(raw);
    guard.notify('Chrome を操作できませんでした。Hammerspoon 2 の権限を確かめてください', 4);
    return null;
}
// Chrome を手前に出す。もう手前にあれば、直前に使っていたアプリに戻る
let previous = null;
async function toggle() {
    const front = hs.application.frontmost();
    if (front?.bundleID === CHROME) {
        if (previous?.isRunning)
            previous.activate(false);
        return;
    }
    previous = front;
    if (!await hs.application.launchOrFocus(CHROME))
        guard.notify('Chrome を起動できませんでした', 4);
}
function open(url) {
    if (!hs.urlevent.openURLWithBundle(url, CHROME))
        guard.notify('Chrome で開けませんでした', 4);
}
// url で始まるタブがあればそこへ移り、なければ新しいタブで開く。シークレットのウィンドウは見ない
async function site(url) {
    if (!hs.application.matchingBundleID(CHROME))
        return open(url);
    const result = await script(`
    tell application id "com.google.Chrome"
      repeat with w in windows
        if mode of w is "normal" then
          set n to 0
          repeat with u in (get URL of tabs of w)
            set n to n + 1
            if (u as text) starts with "${url}" then
              set active tab index of w to n
              if minimized of w then set minimized of w to false
              set index of w to 1
              activate
              return "found"
            end if
          end repeat
        end if
      end repeat
      return "none"
    end tell
  `);
    if (result === 'none')
        open(url);
}
// 一番手前の Chrome のページを icebox に入れる。Surfingkeys の aa と違い、タブグループは見分けられない
const STASH = `
  on has(f, u)
    tell application id "com.google.Chrome"
      if (URL of bookmark items of f) contains u then return true
      repeat with c in bookmark folders of f
        if my has(c, u) then return true
      end repeat
    end tell
    return false
  end has

  tell application id "com.google.Chrome"
    if (count of windows) is 0 then return "Chrome のウィンドウがありません"
    if mode of front window is not "normal" then return "シークレットのページは入れません"
    set u to URL of active tab of front window
    set t to title of active tab of front window
    if u does not start with "http" then return "このページは入れられません"
    if my has(bookmarks bar, u) or my has(other bookmarks, u) then return "登録済みです"
    repeat with p in {bookmarks bar, other bookmarks}
      repeat with f in bookmark folders of p
        if {${STAGING.map(name => `"${name}"`).join(', ')}} contains (title of f) then
          make new bookmark item at end of bookmark items of f with properties {title:t, URL:u}
          return (title of f) & " に追加しました: " & t
        end if
      end repeat
    end repeat
    return "icebox フォルダがありません"
  end tell
`;
async function stash() {
    if (!hs.application.matchingBundleID(CHROME))
        return guard.notify('Chrome が起動していません', 2);
    const message = await script(STASH);
    if (message)
        guard.notify(message, 2);
}
