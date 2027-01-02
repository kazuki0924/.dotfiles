-- ウィンドウを切り替えたら英字入力に戻す
hs.window.filter.default:subscribe(hs.window.filter.windowFocused, function()
  hs.keycodes.currentSourceID('com.apple.keylayout.UnicodeHexInput')
end)

-- ⌘H で隠れないように F20 へ置き換える
hs.hotkey.bind('cmd', 'h', nil, function()
  hs.eventtap.keyStroke({}, 'f20')
end)

-- hyper + A / D で、今いる画面の中身を左 / 右の画面と入れ替える
-- hyper は Caps Lock。Karabiner が ⌃⌥⌘ に変える。⇧ を含めないのは、Raycast で ⇧ + hyper を別のショートカットに使うため
local hyper = { 'ctrl', 'alt', 'cmd' }
local swapScreens = require('swap_screens')
hs.hotkey.bind(hyper, 'a', function() swapScreens.swap('toWest') end)
hs.hotkey.bind(hyper, 'd', function() swapScreens.swap('toEast') end)

-- hyper + Return で、アプリをすべて終了してから Slack、Claude、Chrome を起動して配置する
local startWork = require('start_work')
hs.hotkey.bind(hyper, 'return', startWork.run)

-- どのアプリからでも Chrome を操作する
local chrome = require('chrome')
hs.hotkey.bind(hyper, 'c', chrome.toggle)
hs.hotkey.bind(hyper, 'b', chrome.stash)
hs.hotkey.bind(hyper, 'g', function() chrome.site('https://github.com/') end)
hs.hotkey.bind(hyper, 'e', function() chrome.site('https://mail.google.com/') end)
