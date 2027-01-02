# ショートカットのチートシート

[手順書](README.md)のとおりに設定した Mac で使えるキーの一覧です。2027 年 1 月 2 日時点の設定ファイルと手順書から作りました。

2 種類の修飾キーを、分けて使います。

| 名前 | 押すもの | 中身 |
| --- | --- | --- |
| **meh** | Caps Lock | ⌃⌥⌘ |
| **hyper** | 左の ⇧ + Caps Lock | ⌃⌥⇧⌘ |

普段は meh に割り当てます。同じ文字に 2 つ目の操作を割り当てるときなど、meh と分けたいものに hyper を使います。右の Shift は Caps Lock として働くので、hyper には使えません。

## よく使うもの

| したいこと | キー |
| --- | --- |
| Raycast を開く | ⌥ Space |
| 作業を始める(全アプリを終了し、Slack、Claude、Chrome を 3 画面に並べる) | meh + Return |
| ウィンドウを左、下、上、右の半分にする | meh + H / J / K / L |
| ウィンドウを次、前の画面へ移す | meh + N / P |
| 画面の中身を左、右の画面とまるごと入れ替える | meh + A / D |
| Warp を出す、しまう | meh + T |
| 音声で入力する | 🌐(fn) |
| コピーの履歴を出す | ⇧⌘ V |
| 英字、かなに切り替える | 左の ⌘、右の ⌘ を単独で押す |

## meh、hyper と組み合わせるキー

| キー | すること | アプリ |
| --- | --- | --- |
| meh + A | 左の画面と中身を入れ替える | Hammerspoon |
| meh + D | 右の画面と中身を入れ替える | Hammerspoon |
| meh + Return | 全アプリを終了し、作業用のアプリを並べる | Hammerspoon |
| meh + H | 左半分。続けて押すと幅が ½、⅔、⅓ と変わる | Raycast |
| meh + J | 下半分 | Raycast |
| meh + K | 上半分 | Raycast |
| meh + L | 右半分 | Raycast |
| meh + M | ほぼ画面いっぱい(Almost Maximize) | Raycast |
| meh + R | ほどよい大きさ(Reasonable Size) | Raycast |
| meh + N | ウィンドウを次の画面へ | Raycast |
| meh + P | ウィンドウを前の画面へ | Raycast |
| hyper + N | ウィンドウを次のデスクトップへ | Raycast |
| hyper + P | ウィンドウを前のデスクトップへ | Raycast |
| meh + Z | 左に Chrome、右に Claude を並べる(配置「Main」)。**ほかのウィンドウは閉じる** | Raycast |
| meh + Q | **全アプリを終了する** | Raycast |
| meh + T | 専用ウィンドウを画面の上端に出す | Warp |
| meh + C | Chrome を手前に出す。もう一度押すと、直前のアプリに戻る | Hammerspoon |
| meh + B | Chrome で見ているページを icebox に入れる。かな入力のときや PDF でも使える | Hammerspoon |
| meh + G / E | GitHub、Gmail のタブへ移る。なければ開く | Hammerspoon |
| meh + F | 全部のウィンドウから Chrome のタブを探す | Raycast |

meh で空いている文字: I、O、S、U、V、W、X、Y。hyper は N と P のほかはすべて空いています。数字はどちらも空いています。

## 文字の入力

| キー | すること | 設定している場所 |
| --- | --- | --- |
| 左の ⌘ を単独で | 英数 | Karabiner |
| 右の ⌘ を単独で | かな | Karabiner |
| ⌃ Space | 前の入力ソースに切り替える | macOS |
| ⌃⌥ Space | 次の入力ソースに切り替える | macOS |
| Esc | Esc と英数を送る(Vim 用) | Karabiner |
| ⌃ [ | ⌃ [ と英数を送る(Vim 用)。JIS 配列では ⌃ ] のキー | Karabiner |
| 右の Shift | Caps Lock | Karabiner |
| 🌐(fn) | 音声入力を始める、終える。押し続けて話すこともできる | Raycast |
| ⌃⌘ Space | 絵文字と記号を探す | Raycast |

ウィンドウを切り替えると、自動で英字入力に戻ります(Hammerspoon)。

## Raycast

⌥ Space で開き、次の 1 文字を打って Return を押します。

| 文字 | 開くもの |
| --- | --- |
| c | Claude |
| n | Raycast Notes |
| q | Quit All Apps(**全アプリを終了する**) |

一覧の中では ⌃J / ⌃K で下と上、⌃H / ⌃L で左と右へ動きます。

## 画面と Mac

| キー | すること |
| --- | --- |
| ⌃ ← / → | 左、右のデスクトップへ移る |
| ⌃ ↑ | Mission Control を開く |
| ⌃ を押しながらスクロール | 画面を拡大、縮小する |
| ⌥⌘ 8 | 拡大を切り替える |
| ⌥⌘ = / ⌥⌘ - | 拡大、縮小する |
| ⇧⌘ 5 | スクリーンショット。撮ったものはクリップボードに入る |
| ⌥ を押しながらウィンドウをドラッグ | 画面の端に寄せて並べる |

F1、F2 などは普通のファンクションキーとして働きます。明るさや音量は、🌐(fn)を一緒に押します。

## 使えなくしてあるキー

| キー | 理由 |
| --- | --- |
| ⌘ H | アプリが隠れないように、F20 に置き換えている(Hammerspoon) |
| ⌘ Space、⌥⌘ Space | Spotlight の代わりに Raycast を使う |
| ⌥⌘ D | Dock の自動表示が切り替わらないようにする |
| ⌘ F5、⌥⌘ F5 | VoiceOver と、アクセシビリティの一覧を出さない |
| ⌃ ↓、F11、🌐 Q | アプリのウィンドウ一覧、デスクトップの表示、クイックメモを使わない |
| ⇧⌘ / | ヘルプのメニューを開かない |
| ⇧⌘ O(Slack) | Slackbot を開かない。VS Code のシンボル検索と重なる |

## VS Code Insiders

| キー | すること |
| --- | --- |
| Esc(入力中) | 補完やインラインの提案を閉じ、同時に Vim のノーマルモードへ戻る |
| ⌥ Esc | 補完の候補を出す(標準の ⌃ Space は、入力ソースの切り替えに使う) |
| ⇧⌘ O | ファイルの中のシンボルを探す |

## Chrome(Surfingkeys)

Vim のようなキーで操作します。よく使うものだけを載せます。全部の一覧とおすすめの使い方は、[Surfingkeys のチートシート](chrome/CHEATSHEET.md)にあります。

| キー | すること |
| --- | --- |
| `f` | リンクを文字で選んで開く |
| `aa` / `ax` | 今のページを、ブックマークの icebox に入れる、入れてから閉じる |
| `b` | ブックマークを探して開く |
| `T` / `at` | 今のウィンドウのタブを選ぶ、全部のウィンドウのタブから探す |
| `?` | 使えるキーを全部出す |

## アプリに最初からあるキー

自分で設定したものではありませんが、よく使うものです。

| すること | Slack | Claude(Code タブ) |
| --- | --- | --- |
| 新しく始める | ⌘ N | ⌘ N |
| 次へ移る | ⌥ ↓ | ⇧⌘ ] |
| 前へ移る | ⌥ ↑ | ⇧⌘ [ |
| 次、前の未読へ移る | ⌥⇧ ↓ / ↑ | |
| 探して移る | ⌘ K | |
| 変更の差分を出す | | ⇧⌘ D |
| ターミナルを出す | | ⌃ ` |
| 権限、モデルを選ぶ | | ⇧⌘ M、⇧⌘ I |
| キーの一覧を出す | | ⌘ / |

公式の一覧: [Slack](https://slack.com/help/articles/201374536-Slack-keyboard-shortcuts)、[Claude](https://code.claude.com/docs/en/desktop)

## まだ実機で確かめていないもの

Hammerspoon のキーすべて(Hammerspoon 2 に移したあと)、meh + C / B / G / E / F での Chrome の操作、meh + Return での 3 画面への配置、Karabiner の meh で Raycast のショートカットが動くこと、🌐 での音声入力。確かめたら、ここから消します。

## 割り当てを変えるとき

割り当ての元は次の場所です。元を変えたら、この一覧も直します。

| アプリ | 元 |
| --- | --- |
| Hammerspoon | [hammerspoon/src/init.ts](hammerspoon/src/init.ts) |
| Karabiner | [karabiner/karabiner.json](karabiner/karabiner.json) |
| VS Code Insiders | [vscode/keybindings.json](vscode/keybindings.json) |
| Raycast | [手順書の 3-9](README.md#3-9-raycast) |
| Warp | [手順書の 3-10](README.md#3-10-warp) |
| Surfingkeys | [chrome/surfingkeys.js](chrome/surfingkeys.js) |
| macOS | [手順書の 3-2](README.md#3-2-mac-の設定とショートカット) |

Hammerspoon と Raycast が重なったら、Hammerspoon を優先します。
