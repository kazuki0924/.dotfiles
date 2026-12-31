-- 今いる画面に表示中のウィンドウを、左右の画面のものとまるごと入れ替える。
-- デスクトップ(Space)自体を別の画面へ移す手段が Hammerspoon にはないため、ウィンドウを動かす。
local M = {}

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

-- direction: 'toWest'(左)か 'toEast'(右)
function M.swap(direction)
  local here = hs.screen.mainScreen() -- フォーカスのあるウィンドウの画面
  local there = here[direction](here)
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

  -- 大きさの違う画面へ動かしても、位置とサイズの比率がずれないようにする
  local correctness = hs.window.setFrameCorrectness
  hs.window.setFrameCorrectness = true
  for _, m in ipairs(moves) do m.win:moveToScreen(m.to, false, true, 0) end
  hs.window.setFrameCorrectness = correctness
end

return M
