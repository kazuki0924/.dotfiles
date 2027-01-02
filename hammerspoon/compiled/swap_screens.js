"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.swap = swap;
// 今いる画面に表示中のウィンドウを、左右の画面のものとまるごと入れ替える。
// デスクトップ(Space)自体を別の画面へ移す手段が Hammerspoon にはないため、ウィンドウを動かす。
const guard = require("./guard.js");
// ステージマネージャの端に並ぶ、控えのウィンドウの ID。動かすと前に出てきてしまうので除く
function stageStripIDs() {
    const ids = new Set();
    const collect = (element, depth) => {
        const found = element.attributeValue('AXWindowsIDs') ?? [];
        for (const id of found)
            ids.add(id);
        if (depth > 0)
            element.children().forEach(child => collect(child, depth - 1));
    };
    const root = hs.application.matchingBundleID('com.apple.WindowManager')?.axElement();
    if (root)
        collect(root, 3);
    return ids;
}
let latest = 0; // 何回目の入れ替えか。続けて押されたら、前の確認はしない
// toWest は左、toEast は右の画面と入れ替える
async function swap(direction) {
    const turn = ++latest;
    const problem = guard.windowProblem();
    if (problem)
        return guard.notify(`入れ替えられません。${problem}`);
    const here = hs.screen.main(); // フォーカスのあるウィンドウの画面
    const there = here?.[direction]();
    if (!here || !there)
        return guard.notify('その方向に画面がありません', 2);
    const strip = stageStripIDs();
    const moves = [];
    for (const win of hs.window.orderedWindows()) {
        const id = win.screen?.id;
        const to = id === here.id ? there : id === there.id ? here : null;
        if (!to)
            continue;
        if (win.isFullscreen)
            return guard.notify('フルスクリーンの画面は入れ替えられません', 2);
        const movable = win.isStandard || win.subrole === 'AXDialog';
        if (movable && !strip.has(win.id))
            moves.push({ win, to });
    }
    if (moves.length === 0)
        return guard.notify('入れ替えるウィンドウがありません', 2);
    for (const { win, to } of moves) {
        // 1 つが失敗しても残りは動かす。動かなかったものは下で知らせる
        try {
            win.moveToScreen(to, { ensureInBounds: true, duration: 0 });
        }
        catch (err) {
            guard.logError('ウィンドウの移動', err);
        }
    }
    await guard.sleep(0.5);
    if (turn !== latest)
        return;
    // 途中で閉じたウィンドウは数えない
    const stuck = moves.filter(({ win, to }) => win.role === 'AXWindow' && win.screen?.id !== to.id);
    const names = new Set(stuck.map(({ win }) => win.application?.name ?? '名前のわからないアプリ'));
    if (names.size > 0)
        guard.notify(`動かせなかったウィンドウがあります: ${[...names].join('、')}`);
}
