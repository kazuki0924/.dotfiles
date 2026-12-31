-- ウィンドウを切り替えたら英字入力に戻す
hs.window.filter.default:subscribe(hs.window.filter.windowFocused, function()
  hs.keycodes.currentSourceID('com.apple.keylayout.UnicodeHexInput')
end)

-- ⌘H で隠れないように F20 へ置き換える
hs.hotkey.bind('cmd', 'h', nil, function()
  hs.eventtap.keyStroke({}, 'f20')
end)

-- hyper + A / D で、今いる画面の中身を左 / 右の画面と入れ替える
-- hyper は ⌃⌥⌘ と ⌃⌥⇧⌘ のどちらでもよい(Raycast の Include Shift の設定によって変わる)
local swapScreens = require('swap_screens')
for _, hyper in ipairs({ { 'ctrl', 'alt', 'cmd' }, { 'ctrl', 'alt', 'shift', 'cmd' } }) do
  hs.hotkey.bind(hyper, 'a', function() swapScreens.swap('toWest') end)
  hs.hotkey.bind(hyper, 'd', function() swapScreens.swap('toEast') end)
end
