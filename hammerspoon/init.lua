-- 設定は機能ごとに guard.section で読み込む。1 つが失敗しても、ほかは使える
local guard = require('guard')

-- meh は Caps Lock。Karabiner が ⌃⌥⌘ に変える。左の ⇧ と一緒に押すと hyper(⌃⌥⇧⌘)になり、別のショートカットに使える
local meh = { 'ctrl', 'alt', 'cmd' }

guard.section('権限の確認', function()
  if not hs.accessibilityState() then guard.notify(guard.windowProblem(), 10) end
end)

-- ウィンドウを切り替えたら英字入力に戻す
guard.section('英字入力への切り替え', function()
  local failed = false -- 切り替えるたびに同じ知らせが出ないように、続けて失敗したら最初だけ知らせる
  hs.window.filter.default:subscribe(hs.window.filter.windowFocused, function()
    local ok = hs.keycodes.currentSourceID('com.apple.keylayout.UnicodeHexInput')
    if not ok and not failed then
      guard.notify('英字入力に切り替えられません。入力ソースに Unicode Hex Input があるか確かめてください')
    end
    failed = not ok
  end)
end)

-- ⌘H で隠れないように F20 へ置き換える
guard.section('⌘H の置き換え', function()
  local hotkey = hs.hotkey.bind('cmd', 'h', nil, function()
    hs.eventtap.keyStroke({}, 'f20')
  end)
  assert(hotkey, 'キーを登録できませんでした')
end)

-- meh + A / D で、今いる画面の中身を左 / 右の画面と入れ替える
guard.section('画面の入れ替え(meh + A / D)', function()
  local swapScreens = require('swap_screens')
  guard.bind('左の画面との入れ替え', meh, 'a', function() swapScreens.swap('toWest') end)
  guard.bind('右の画面との入れ替え', meh, 'd', function() swapScreens.swap('toEast') end)
end)

-- meh + Return で、アプリをすべて終了してから Slack、Claude、Chrome を起動して配置する
guard.section('作業の準備(meh + Return)', function()
  guard.bind('作業の準備', meh, 'return', require('start_work').run)
end)

-- どのアプリからでも Chrome を操作する
guard.section('Chrome の操作(meh + C / B / G / E)', function()
  local chrome = require('chrome')
  guard.bind('Chrome の切り替え', meh, 'c', chrome.toggle)
  guard.bind('icebox への追加', meh, 'b', chrome.stash)
  guard.bind('GitHub を開く操作', meh, 'g', function() chrome.site('https://github.com/') end)
  guard.bind('Gmail を開く操作', meh, 'e', function() chrome.site('https://mail.google.com/') end)
end)
