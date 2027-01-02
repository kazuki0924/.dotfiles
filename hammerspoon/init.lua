-- ウィンドウを切り替えたら英字入力に戻す
hs.window.filter.default:subscribe(hs.window.filter.windowFocused, function()
  hs.keycodes.currentSourceID('com.apple.keylayout.UnicodeHexInput')
end)

-- ⌘H で隠れないように F20 へ置き換える
hs.hotkey.bind('cmd', 'h', nil, function()
  hs.eventtap.keyStroke({}, 'f20')
end)

-- meh + A / D で、今いる画面の中身を左 / 右の画面と入れ替える
-- meh は Caps Lock。Karabiner が ⌃⌥⌘ に変える。左の ⇧ と一緒に押すと hyper(⌃⌥⇧⌘)になり、別のショートカットに使える
local meh = { 'ctrl', 'alt', 'cmd' }
local swapScreens = require('swap_screens')
hs.hotkey.bind(meh, 'a', function() swapScreens.swap('toWest') end)
hs.hotkey.bind(meh, 'd', function() swapScreens.swap('toEast') end)

-- meh + Return で、アプリをすべて終了してから Slack、Claude、Chrome を起動して配置する
local startWork = require('start_work')
hs.hotkey.bind(meh, 'return', startWork.run)

-- どのアプリからでも Chrome を操作する
local chrome = require('chrome')
hs.hotkey.bind(meh, 'c', chrome.toggle)
hs.hotkey.bind(meh, 'b', chrome.stash)
hs.hotkey.bind(meh, 'g', function() chrome.site('https://github.com/') end)
hs.hotkey.bind(meh, 'e', function() chrome.site('https://mail.google.com/') end)
