"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.run = run;
// 開いているアプリをすべて終了してから、作業用のアプリを起動して配置する。
//   外部モニターが3枚: 左に Slack、真ん中に Claude、右に Chrome を画面いっぱいに広げる
//   それ以外: Claude を起動するだけ
// Mac 本体の画面は数えない。画面の名前や機種には依存しない。
// 起動や配置ができないと先にわかったときは、何も終了せずに理由を知らせる。
const guard = require("./guard.js");
const SLACK = { id: 'com.tinyspeck.slackmacgap', name: 'Slack' };
const CLAUDE = { id: 'com.anthropic.claudefordesktop', name: 'Claude' };
const CHROME = { id: 'com.google.Chrome', name: 'Chrome' };
// 終了させないアプリ。メニューバーだけに出るアプリ(Raycast、Karabiner、DisplayLink など)は
// 別に除いているが、設定で Dock にも表示していることがあるので、止まると困るものはここにも書く
const KEEP = new Set([
    'com.apple.finder',
    'net.tenshu.Hammerspoon-2',
    'com.raycast.macos',
    'com.displaylink.DisplayLinkUserAgent', // 終了すると外部モニターが消える
    'com.benq.DisplayPilot2',
]);
const INTERVAL = 0.5; // 確認する間隔(秒)
const QUIT_NOTICE = 5; // この秒数で終わらないアプリがあれば、名前を知らせる
const QUIT_TIMEOUT = 60; // この秒数を過ぎたら、残ったアプリは開いたままにして進む
const PLACE_TIMEOUT = 40; // ウィンドウが出て配置が終わるまで待つ秒数
const STABLE_TICKS = 4; // 起動直後にアプリが自分で位置を戻すことがあるので、続けて確認する回数
const TOLERANCE = 5; // 配置できたとみなすずれ(ピクセル)
// Mac 本体の画面を除いた画面を、左から順に返す。見分けられなければ null
function externalScreens() {
    const screens = hs.screen.all();
    const answer = hs.osascript.javascriptSync(`ObjC.import('CoreGraphics'); ${JSON.stringify(screens.map(s => s.id))}.map(id => $.CGDisplayIsBuiltin(id) ? 1 : 0).join('')`);
    if (!answer?.success || String(answer.raw).length !== screens.length) {
        console.error(`画面の種類を調べられません: ${answer?.raw}`);
        return null;
    }
    const centerX = (screen) => screen.fullFrame.x + screen.fullFrame.w / 2;
    return screens
        .filter((_, i) => String(answer.raw)[i] === '0')
        .sort((a, b) => centerX(a) - centerX(b));
}
// 起動するアプリと、広げる画面。画面を見分けられなければ null
function plan() {
    const externals = externalScreens();
    if (!externals)
        return null;
    if (externals.length !== 3)
        return [{ app: CLAUDE }];
    const [left, center, right] = externals;
    return [
        { app: SLACK, screen: left },
        { app: CHROME, screen: right },
        { app: CLAUDE, screen: center }, // 最後に起動して、手前に出す
    ];
}
// このまま進めると起動か配置に失敗するなら、その理由を返す。問題がなければ null
function problem() {
    const items = plan();
    if (!items)
        return '画面の種類を調べられませんでした';
    const missing = items.find(({ app }) => !hs.application.pathForBundleID(app.id));
    if (missing)
        return `${missing.app.name} が入っていません`;
    return items.some(item => item.screen) ? guard.windowProblem() : null; // 起動するだけなら、ウィンドウは読めなくてよい
}
// 終了させるアプリ。Dock に出るアプリだけを対象にする
function appsToQuit() {
    return hs.application.runningApplications().filter(app => app.kind === 'standard' && !KEEP.has(app.bundleID ?? ''));
}
// kill は ⌘Q と同じ通常の終了。保存の確認が出たアプリは、返事があるまで開いたまま残る。
// 強制終了の kill9 は使わない
async function quitAll() {
    const apps = appsToQuit();
    for (const app of apps) {
        // 1 つが失敗しても続ける。残ったアプリは下で知らせる
        try {
            app.kill();
        }
        catch (err) {
            guard.logError('アプリの終了', err);
        }
    }
    let noticed = false;
    for (let elapsed = INTERVAL;; elapsed += INTERVAL) {
        await guard.sleep(INTERVAL);
        const names = apps.filter(app => app.isRunning).map(app => app.name ?? '名前のわからないアプリ').join('、');
        if (!names)
            return;
        if (elapsed >= QUIT_TIMEOUT)
            return guard.notify(`終了していないアプリを残して進みます: ${names}`, 5);
        if (elapsed >= QUIT_NOTICE && !noticed) {
            noticed = true;
            guard.notify(`終了を待っています。保存の確認が出ていれば答えてください: ${names}`, 8);
        }
    }
}
const fits = (a, b) => a !== null && ['x', 'y', 'w', 'h'].every(k => Math.abs(a[k] - b[k]) <= TOLERANCE);
// アプリのウィンドウをすべて screen いっぱいに広げる。もう広がっていれば true
function place(id, screen) {
    const wins = (hs.application.matchingBundleID(id)?.allWindows ?? []).filter(win => win.isStandard && !win.isMinimized);
    let ready = wins.length > 0;
    for (const win of wins) {
        if (win.isFullscreen) {
            win.isFullscreen = false; // 前回フルスクリーンのまま終了した場合。解除の動きが終わってから広げる
            ready = false;
        }
        else if (!fits(win.frame, screen.frame)) {
            win.moveAndResize(screen.frame, 0);
            ready = false;
        }
    }
    return ready;
}
async function launch(items) {
    const waiting = items.map(({ app, screen }) => {
        const item = { app, screen, stable: 0, failed: false };
        hs.application.launchOrFocus(app.id).catch(() => false).then(ok => {
            if (ok)
                return;
            item.failed = true;
            guard.notify(`起動できませんでした: ${app.name}`);
        });
        return item;
    }).filter(item => item.screen);
    if (waiting.length === 0)
        return;
    const unplaced = () => waiting.filter(item => !item.failed && item.stable < STABLE_TICKS);
    for (let elapsed = INTERVAL;; elapsed += INTERVAL) {
        await guard.sleep(INTERVAL);
        for (const item of waiting) {
            // 起動の途中は読み取りに失敗することがあるので、エラーでも時間まで繰り返す
            let placed = false;
            try {
                placed = place(item.app.id, item.screen);
            }
            catch (err) {
                guard.logError(`${item.app.name} の配置`, err);
            }
            item.stable = placed ? item.stable + 1 : 0;
        }
        if (unplaced().length === 0)
            break;
        if (elapsed >= PLACE_TIMEOUT) {
            guard.notify(`配置できませんでした: ${unplaced().map(item => item.app.name).join('、')}。${guard.windowProblem() ?? ''}`, 8);
            break;
        }
    }
    await hs.application.launchOrFocus(CLAUDE.id);
}
let running = false;
async function run() {
    if (running)
        return guard.notify('作業の準備の途中です', 2);
    running = true;
    try {
        const reason = problem();
        if (reason)
            return guard.notify(`何も終了せずに中止しました。${reason}`, 8);
        guard.notify('アプリを終了して、作業の準備をします', 2);
        await quitAll();
        const items = plan(); // 終了を待つ間にモニターの数が変わることがあるので、もう一度調べる
        if (!items)
            guard.notify('画面の種類を調べられなかったので、Claude だけを起動します');
        await launch(items ?? [{ app: CLAUDE }]);
    }
    finally {
        running = false; // エラーで止まっても、次に押したときにまた動くようにする
    }
}
