"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
// Hammerspoon 2 の設定。~/.config/Hammerspoon2/init.js が、変換後の compiled/init.js を読み込む。
// 直したら README の「Hammerspoon のスクリプト」のコマンドで変換する。
// 機能ごとに guard.section で読み込むので、1 つが失敗しても、ほかは使える
const chrome = require("./chrome.js");
const guard = require("./guard.js");
const startWork = require("./start_work.js");
const swapScreens = require("./swap_screens.js");
// meh は Caps Lock。Karabiner が ⌃⌥⌘ に変える。左の ⇧ と一緒に押すと hyper(⌃⌥⇧⌘)になり、別のショートカットに使える
const meh = ['ctrl', 'alt', 'cmd'];
function load() {
    guard.section('権限の確認', () => {
        const problem = hs.permissions.checkAccessibility() ? null : guard.windowProblem();
        if (problem)
            guard.notify(problem, 10);
    });
    // ウィンドウを切り替えたら英字入力に戻す
    guard.section('英字入力への切り替え', () => {
        let failed = false; // 切り替えるたびに同じ知らせが出ないように、続けて失敗したら最初だけ知らせる
        hs.windowfilter.defaultFilter.on('windowFocused', () => {
            const ok = hs.keycodes.setSourceID('com.apple.keylayout.UnicodeHexInput');
            if (!ok && !failed) {
                guard.notify('英字入力に切り替えられません。入力ソースに Unicode Hex Input があるか確かめてください');
            }
            failed = !ok;
        });
    });
    // ⌘H で隠れないように F20 へ置き換える
    guard.section('⌘H の置き換え', () => {
        const hotkey = hs.hotkey.bind(['cmd'], 'h', null, () => hs.eventtap.keyStroke([], 'f20'));
        if (!hotkey)
            throw new Error('キーを登録できませんでした');
    });
    // meh + A / D で、今いる画面の中身を左 / 右の画面と入れ替える
    guard.section('画面の入れ替え(meh + A / D)', () => {
        guard.bind('左の画面との入れ替え', meh, 'a', () => swapScreens.swap('toWest'));
        guard.bind('右の画面との入れ替え', meh, 'd', () => swapScreens.swap('toEast'));
    });
    // meh + Return で、アプリをすべて終了してから Slack、Claude、Chrome を起動して配置する
    guard.section('作業の準備(meh + Return)', () => {
        guard.bind('作業の準備', meh, 'return', startWork.run);
    });
    // どのアプリからでも Chrome を操作する
    guard.section('Chrome の操作(meh + C / B / G / E)', () => {
        guard.bind('Chrome の切り替え', meh, 'c', chrome.toggle);
        guard.bind('icebox への追加', meh, 'b', chrome.stash);
        guard.bind('GitHub を開く操作', meh, 'g', () => chrome.site('https://github.com/'));
        guard.bind('Gmail を開く操作', meh, 'e', () => chrome.site('https://mail.google.com/'));
    });
}
// 1 系と同時に動かすと、同じキーを取り合う
if (hs.application.matchingBundleID('org.hammerspoon.Hammerspoon')) {
    guard.notify('以前の Hammerspoon が動いているので、キーを登録しませんでした。以前のほうを終了してから、Hammerspoon 2 の Reload Config を選んでください', 15);
}
else {
    load();
}
