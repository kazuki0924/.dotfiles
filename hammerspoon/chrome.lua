-- どのアプリからでも Chrome を操作する。
-- ページの中の操作は Surfingkeys に任せ、ここには、ほかのアプリを使っているときや、
-- かな入力のとき、PDF など Surfingkeys のキーが届かないページで使うものだけを置く。
local M = {}

local CHROME = 'com.google.Chrome'
-- chrome/surfingkeys.js の STAGING と同じフォルダ。絵文字だけ、英語だけの名前でもよい
local STAGING = { '🧊 icebox', '🧊', 'icebox' }

-- AppleScript を実行し、結果を返す。初めてのときは、Chrome の操作を許可するか macOS が聞く
local function script(source)
  local ok, result, err = hs.osascript.applescript(source)
  if ok then return result end
  print(hs.inspect(err))
  hs.alert.show('Chrome を操作できませんでした。Hammerspoon の権限を確かめてください', 4)
end

-- Chrome を手前に出す。もう手前にあれば、直前に使っていたアプリに戻る
local previous
function M.toggle()
  local front = hs.application.frontmostApplication()
  if front and front:bundleID() == CHROME then
    if previous and previous:isRunning() then previous:activate() end
    return
  end
  previous = front
  if not hs.application.launchOrFocusByBundleID(CHROME) then hs.alert.show('Chrome を起動できませんでした', 4) end
end

-- url で始まるタブがあればそこへ移り、なければ新しいタブで開く。シークレットのウィンドウは見ない
function M.site(url)
  if not hs.application.applicationsForBundleID(CHROME)[1] then
    hs.urlevent.openURLWithBundle(url, CHROME)
    return
  end
  local result = script(([[
    tell application id "com.google.Chrome"
      repeat with w in windows
        if mode of w is "normal" then
          set n to 0
          repeat with u in (get URL of tabs of w)
            set n to n + 1
            if (u as text) starts with "%s" then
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
  ]]):format(url))
  if result == 'none' then hs.urlevent.openURLWithBundle(url, CHROME) end
end

-- 一番手前の Chrome のページを icebox に入れる。Surfingkeys の aa と違い、タブグループは見分けられない
local STASH = ([[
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
        if {%s} contains (title of f) then
          make new bookmark item at end of bookmark items of f with properties {title:t, URL:u}
          return (title of f) & " に追加しました: " & t
        end if
      end repeat
    end repeat
    return "icebox フォルダがありません"
  end tell
]]):format('"' .. table.concat(STAGING, '", "') .. '"')

function M.stash()
  if not hs.application.applicationsForBundleID(CHROME)[1] then
    hs.alert.show('Chrome が起動していません')
    return
  end
  local message = script(STASH)
  if message then hs.alert.show(message) end
end

return M
