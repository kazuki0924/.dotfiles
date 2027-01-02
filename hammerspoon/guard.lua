-- 失敗を画面で知らせ、1 つの失敗でほかのキーまで使えなくならないようにする。
-- 詳しいエラーは Hammerspoon の Console に残す。
local M = {}

function M.notify(text, seconds)
  print(text)
  hs.alert.show(text, seconds or 6)
end

-- fn を実行し、成功したかどうかと、fn の結果を返す。エラーが起きたら知らせる
function M.try(name, fn, ...)
  local ok, result = xpcall(fn, debug.traceback, ...)
  if not ok then
    print(result)
    M.notify(name .. 'でエラーが起きました。詳しくは Hammerspoon の Console にあります')
  end
  return ok, result
end

-- 設定の一部を読み込む。失敗しても、残りの設定の読み込みは続ける
function M.section(name, fn)
  local ok, err = xpcall(fn, debug.traceback)
  if ok then return end
  print(err)
  M.notify(name .. 'を読み込めなかったので、使えません。詳しくは Hammerspoon の Console にあります', 10)
end

-- キーを割り当てる
function M.bind(name, mods, key, fn)
  local hotkey = hs.hotkey.bind(mods, key, function() M.try(name, fn) end)
  if not hotkey then M.notify(name .. 'のキーを登録できませんでした。ほかのアプリが使っていないか確かめてください', 10) end
end

-- 画面上に、アプリのふつうのウィンドウがあるか。アクセシビリティを使わずに調べる
local function anyOnScreen(pids)
  for _, win in ipairs(hs.window.list(false) or {}) do
    local b = win.kCGWindowBounds
    if win.kCGWindowLayer == 0 and pids[win.kCGWindowOwnerPID] and b and b.Width > 100 and b.Height > 100 then
      return true
    end
  end
  return false
end

-- ウィンドウを動かせない状態なら、その理由を返す。問題がなければ nil
function M.windowProblem()
  if not hs.accessibilityState() then
    return 'Hammerspoon にアクセシビリティの許可がありません。System Settings > Privacy & Security で許可してください'
  end
  local pids, broken = {}, false
  for _, app in ipairs(hs.application.runningApplications()) do
    if app:kind() == 1 and app:bundleID() ~= 'com.apple.finder' then
      pids[app:pid()] = true
      for _, win in ipairs(app:allWindows()) do
        if win:role() == 'AXWindow' then return nil end
        broken = true -- macOS 27 では、許可があっても、ウィンドウの代わりにアプリ自体が返ることがある
      end
    end
  end
  if broken or anyOnScreen(pids) then
    return 'ウィンドウを読み取れません。Mac を再起動しても直らなければ、Hammerspoon の許可を入れ直してください'
  end
end

return M
