-- 開いているアプリをすべて終了してから、作業用のアプリを起動して配置する。
--   外部モニターが3枚: 左に Slack、真ん中に Claude、右に Chrome を画面いっぱいに広げる
--   それ以外: Claude を起動するだけ
-- Mac 本体の画面は数えない。画面の名前や機種には依存しない。
local M = {}

local SLACK = 'com.tinyspeck.slackmacgap'
local CLAUDE = 'com.anthropic.claudefordesktop'
local CHROME = 'com.google.Chrome'

-- 終了させないアプリ。メニューバーだけに出るアプリ(Raycast、Karabiner、DisplayLink など)は
-- 別に除いているが、設定で Dock にも表示していることがあるので、止まると困るものはここにも書く
local KEEP = {
  ['com.apple.finder'] = true,
  ['org.hammerspoon.Hammerspoon'] = true,
  ['com.raycast.macos'] = true,
  ['com.displaylink.DisplayLinkUserAgent'] = true, -- 終了すると外部モニターが消える
  ['com.benq.DisplayPilot2'] = true,
}

local INTERVAL = 0.5       -- 確認する間隔(秒)
local QUIT_NOTICE = 5      -- この秒数で終わらないアプリがあれば、名前を知らせる
local QUIT_TIMEOUT = 60    -- この秒数を過ぎたら、残ったアプリは開いたままにして進む
local PLACE_TIMEOUT = 40   -- ウィンドウが出て配置が終わるまで待つ秒数
local STABLE_TICKS = 4     -- 起動直後にアプリが自分で位置を戻すことがあるので、続けて確認する回数
local TOLERANCE = 5        -- 配置できたとみなすずれ(ピクセル)

local timer -- 動作中のタイマー。変数に持っておかないと途中で回収されて止まる

-- check が true を返すまで繰り返す。check には経過秒数を渡す
local function poll(check, done)
  local elapsed = 0
  timer = hs.timer.doEvery(INTERVAL, function()
    elapsed = elapsed + INTERVAL
    if not check(elapsed) then return end
    timer:stop()
    timer = nil
    done()
  end)
end

-- Mac 本体の画面を除いた画面を、左から順に返す。見分けられなければ nil
function M.externalScreens()
  local screens, ids = hs.screen.allScreens(), {}
  for i, screen in ipairs(screens) do ids[i] = tostring(math.tointeger(screen:id())) end
  local ok, result = hs.osascript.javascript(
    "ObjC.import('CoreGraphics'); [" .. table.concat(ids, ',') .. "].map(id => $.CGDisplayIsBuiltin(id) ? 1 : 0).join('')")
  if not ok or type(result) ~= 'string' or #result ~= #screens then return nil end

  local externals = {}
  for i, screen in ipairs(screens) do
    if result:sub(i, i) == '0' then externals[#externals + 1] = screen end
  end
  local function centerX(screen)
    local f = screen:fullFrame()
    return f.x + f.w / 2
  end
  table.sort(externals, function(a, b) return centerX(a) < centerX(b) end)
  return externals
end

-- 起動するアプリと、広げる画面(screen がなければ起動するだけ)
function M.plan()
  local externals = M.externalScreens()
  if not externals then hs.alert.show('画面の種類を調べられなかったので、Claude だけを起動します', 5) end
  if externals and #externals == 3 then
    return {
      { id = SLACK, screen = externals[1] },
      { id = CHROME, screen = externals[3] },
      { id = CLAUDE, screen = externals[2] }, -- 最後に起動して、手前に出す
    }
  end
  return { { id = CLAUDE } }
end

-- 終了させるアプリ。Dock に出るアプリだけを対象にする
function M.appsToQuit()
  local apps = {}
  for _, app in ipairs(hs.application.runningApplications()) do
    if app:kind() == 1 and not KEEP[app:bundleID() or ''] then apps[#apps + 1] = app end
  end
  return apps
end

local function stillRunning(apps)
  local rest, names = {}, {}
  for _, app in ipairs(apps) do
    if app:isRunning() then
      rest[#rest + 1] = app
      names[#names + 1] = app:name() or '名前のわからないアプリ'
    end
  end
  return rest, table.concat(names, '、')
end

-- kill は ⌘Q と同じ通常の終了。保存の確認が出たアプリは、返事があるまで開いたまま残る。
-- 強制終了の kill9 は使わない
local function quitAll(done)
  local apps = M.appsToQuit()
  for _, app in ipairs(apps) do app:kill() end
  local noticed = false
  poll(function(elapsed)
    local rest, names = stillRunning(apps)
    if #rest == 0 then return true end
    if elapsed >= QUIT_TIMEOUT then
      hs.alert.show('終了していないアプリを残して進みます: ' .. names, 5)
      return true
    end
    if elapsed >= QUIT_NOTICE and not noticed then
      noticed = true
      hs.alert.show('終了を待っています。保存の確認が出ていれば答えてください: ' .. names, 8)
    end
    return false
  end, done)
end

local function fits(a, b)
  for _, k in ipairs({ 'x', 'y', 'w', 'h' }) do
    if math.abs(a[k] - b[k]) > TOLERANCE then return false end
  end
  return true
end

-- アプリのウィンドウをすべて screen いっぱいに広げる。もう広がっていれば true
function M.place(id, screen)
  local app = hs.application.applicationsForBundleID(id)[1]
  if not app then return false end
  local target, count, ready = screen:frame(), 0, true
  for _, win in ipairs(app:allWindows()) do
    if win:isStandard() and not win:isMinimized() then
      count = count + 1
      if win:isFullScreen() then
        win:setFullScreen(false) -- 前回フルスクリーンのまま終了した場合。解除の動きが終わってから広げる
        ready = false
      elseif not fits(win:frame(), target) then
        win:setFrame(target, 0)
        ready = false
      end
    end
  end
  return ready and count > 0
end

local function launch(plan)
  local waiting = {}
  for _, item in ipairs(plan) do
    if not hs.application.launchOrFocusByBundleID(item.id) then
      hs.alert.show('起動できませんでした: ' .. item.id, 5)
    elseif item.screen then
      waiting[#waiting + 1] = { id = item.id, screen = item.screen, stable = 0 }
    end
  end
  if #waiting == 0 then return end

  poll(function(elapsed)
    local left = {}
    for _, item in ipairs(waiting) do
      item.stable = M.place(item.id, item.screen) and item.stable + 1 or 0
      if item.stable < STABLE_TICKS then left[#left + 1] = item.id end
    end
    if #left > 0 and elapsed >= PLACE_TIMEOUT then
      hs.alert.show('配置できませんでした: ' .. table.concat(left, '、'), 5)
      return true
    end
    return #left == 0
  end, function() hs.application.launchOrFocusByBundleID(CLAUDE) end)
end

function M.run()
  if timer then return end -- 続けて押されても、動作中なら何もしない
  hs.alert.show('アプリを終了して、作業の準備をします')
  quitAll(function() launch(M.plan()) end)
end

return M
