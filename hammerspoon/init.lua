-- ウィンドウを切り替えたら英字入力に戻す
hs.window.filter.default:subscribe(hs.window.filter.windowFocused, function()
  hs.keycodes.currentSourceID('com.apple.keylayout.UnicodeHexInput')
end)

-- ⌘H で隠れないように F20 へ置き換える
hs.hotkey.bind('cmd', 'h', nil, function()
  hs.eventtap.keyStroke({}, 'f20')
end)
