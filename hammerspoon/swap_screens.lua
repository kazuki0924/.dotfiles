-- 今いる画面に表示中のウィンドウを、左右の画面のものとまるごと入れ替える。
-- デスクトップ(Space)自体を別の画面へ移す手段が Hammerspoon にはないため、ウィンドウを動かす。
local guard = require('guard')
local M = {}

local checkTimer -- 変数に持っておかないと途中で回収されて止まる

-- ステージマネージャの端に並ぶ、控えのウィンドウの ID。動かすと前に出てきてしまうので除く
local function stageStripIDs()
  local ids = {}
  local wm = hs.application.applicationsForBundleID('com.apple.WindowManager')[1]
  if not wm then return ids end
  local function collect(element, depth)
    for _, id in ipairs(element:attributeValue('AXWindowsIDs') or {}) do ids[id] = true end
    if depth == 0 then return end
    for _, child in ipairs(element:attributeValue('AXChildren') or {}) do collect(child, depth - 1) end
  end
  collect(hs.axuielement.applicationElement(wm), 3)
  return ids
end

-- 少し待ってから、動かなかったウィンドウのアプリ名を知らせる。途中で閉じたウィンドウは数えない
local function reportStuck(moves)
  checkTimer = hs.timer.doAfter(0.5, function()
    guard.try('画面の入れ替え', function()
      local names, seen = {}, {}
      for _, m in ipairs(moves) do
        if m.win:role() == 'AXWindow' and m.win:screen() ~= m.to then
          local app = m.win:application()
          local name = app and app:name() or '名前のわからないアプリ'
          if not seen[name] then names[#names + 1] = name end
          seen[name] = true
        end
      end
      if #names > 0 then guard.notify('動かせなかったウィンドウがあります: ' .. table.concat(names, '、')) end
    end)
  end)
end

-- direction: 'toWest'(左)か 'toEast'(右)
function M.swap(direction)
  if checkTimer then checkTimer:stop() end -- 続けて押されたら、前の確認はしない
  local problem = guard.windowProblem()
  if problem then
    guard.notify('入れ替えられません。' .. problem)
    return
  end

  local here = hs.screen.mainScreen() -- フォーカスのあるウィンドウの画面
  local there = here and here[direction](here)
  if not there then
    hs.alert.show('その方向に画面がありません')
    return
  end

  local strip = stageStripIDs()
  local moves = {}
  for _, win in ipairs(hs.window.orderedWindows()) do
    local screen = win:screen()
    local to = (screen == here and there) or (screen == there and here) or nil
    if to and win:isFullScreen() then
      hs.alert.show('フルスクリーンの画面は入れ替えられません')
      return
    end
    local movable = win:isStandard() or win:subrole() == 'AXDialog'
    if to and movable and not strip[win:id()] then
      moves[#moves + 1] = { win = win, to = to }
    end
  end

  if #moves == 0 then
    hs.alert.show('入れ替えるウィンドウがありません')
    return
  end

  -- 大きさの違う画面へ動かしても、位置とサイズの比率がずれないようにする
  local correctness = hs.window.setFrameCorrectness
  hs.window.setFrameCorrectness = true
  for _, m in ipairs(moves) do
    -- 1 つが失敗しても残りは動かす。動かなかったものは reportStuck が知らせる
    local ok, err = pcall(m.win.moveToScreen, m.win, m.to, false, true, 0)
    if not ok then print(err) end
  end
  hs.window.setFrameCorrectness = correctness
  reportStuck(moves)
end

return M
