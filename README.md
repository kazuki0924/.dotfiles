# .dotfiles

新しい Mac を 1 から設定するための手順書です。Claude がこの手順書を読み、コマンドと computer use(画面を見て Mac を操作する機能)で設定を進めます。2 台目、3 台目も同じ手順で同じ状態になります。

対象は、macOS 27.3 以降の Apple シリコンの Mac です。

## 0. 引き継ぎ前の Mac でする作業

今の Mac をリセットしたり手放したりする前に行います。computer use を使うので、まだなら先に 1 の手順 3 と 4 を済ませます。そのあと、今の Mac で Claude に次の文を送ります。

```text
https://github.com/kazuki0924/.dotfiles の README を読み、「2. Claude への決まり」を守って「0. 引き継ぎ前の Mac でする作業」を進めてください。
```

0-1 は MacBook Air で、0-2 は Parallels を使っている Mac で、0-3 と 0-4 は工場出荷状態に戻す Mac で行います。

### 0-1. MacBook Air の Raycast の設定を書き出す

Raycast は **MacBook Air の設定を正**とし、ほかの Mac の設定は引き継ぎません。Air のショートカット、エイリアス、拡張機能などを 1 つのファイル(`.rayconfig`)にまとめ、iCloud Drive を通してほかの Mac で読み込みます([公式の説明](https://manual.raycast.com/import-export))。画面の操作は Claude が computer use で行い、本人はパスフレーズを決めて入力します。

1. 【Claude】Raycast の Settings > About でバージョンを確認する。1 系なら、Raycast の **Check for Updates** で 2 系に更新する。
   - 1 系のデータを 2 系へ移すには、1.104.16 以降から更新する必要がある。**Check for Updates** を繰り返すと、1 系の最新版、2 系の順に更新される(1.104.7 → 1.104.39 → 2.18.1 で確認済み)。
   - 2 系の最初の画面は利用規約への同意を兼ねるので、**Get Started** は【本人】が押す。
   - 更新中に移すデータを選ぶ画面では、**Settings, Aliases & Hotkeys** を含める。
   - 先に更新するのは、新しい Mac には 2 系が入るため。1 系のファイルも 2 系で読み込めるが、公式の説明では、その場合ショートカットは手動で設定し直す前提になっている。
2. 【本人】更新後に権限を求められたら許可する。【Claude】Settings > Shortcuts の絞り込みで **Hotkey Set** と **Alias Set** を選び、ショートカットとエイリアスが移ったことを本人と確かめる。
3. 【Claude】iCloud Drive が使えることを確かめ、置き場所のフォルダを作る。1 つ目のコマンドが失敗したら、【本人】System Settings で iCloud Drive をオンにする。

```bash
ls -d ~/Library/Mobile\ Documents/com~apple~CloudDocs
```

```bash
mkdir -p ~/Library/Mobile\ Documents/com~apple~CloudDocs/Raycast
```

4. 【Claude】computer use で Raycast の **Export Settings & Data** を開き、パスフレーズの入力欄まで進める。
5. 【本人】8 文字以上のパスフレーズを決めて入力し、Bitwarden に保存する。前に設定したパスフレーズを Raycast が覚えていて入力欄が出ないときは、それが Bitwarden にあることを確かめる。
6. 【Claude】書き出しを終え、ファイルを iCloud Drive の `Raycast` フォルダに保存する。別の場所に保存されたら、そこへ移す。
7. 【Claude】Finder で `Raycast` フォルダを開き、ファイルのアップロードが終わるまで待つ。

`.rayconfig` には、クリップボードの履歴、メモ、AI とのチャットなど個人的な内容も入ります。暗号化されていますが、このリポジトリを含め、公開される場所には置きません。iCloud Drive の `Raycast` フォルダも共有しません。

確認: 【Claude】iCloud Drive の `Raycast` フォルダに今日の日付の `.rayconfig` があり、アップロードが終わっている。【本人】パスフレーズが Bitwarden にある。

computer use で Raycast の使用許可を求めるときに「見つからない」と出たら、Raycast のウィンドウを開いてからもう一度求める(`open -a Raycast`)。

**未確認**: 2 系への更新と、Claude が computer use で Raycast の設定画面を操作できることは確かめた。書き出し、iCloud Drive での受け渡し、読み込みは、まだ実際には試していない。操作できないところは、開く場所と選ぶものを本人に伝えて任せる。

### 0-2. Parallels と Windows のライセンスを確認する

Parallels を使っている Mac では、4 の「リセット前に【本人】が確認すること」を済ませます。

### 0-3. 消去する前に確認する

消去すると元に戻せません。1 つでも確認できないものがあれば、0-4 に進みません。

1. 【Claude】その Mac にしかないファイルを、読み取りだけで調べて本人に伝える。中身は開かず、場所、量、種類だけを見る。
   - デスクトップ、書類、ダウンロード、ホームフォルダの直下、外付けディスク、仮想マシン、Docker のボリューム
   - iCloud Drive にアップロード待ちのファイルがないか
2. 【Claude】リポジトリに、ここにしかない作業がないかを調べる。次のスクリプトは読み取りだけで、残っているものを表示する。`~/.dotfiles` がなければ、先に 3-1 で取得する。

```bash
~/.dotfiles/scripts/check-repos.sh
```

   - 「リモート 取得不可」は、GitHub から取り直せない。この Mac のコピーが最後の 1 つかもしれないので、消してよいかを本人に聞く。
   - Git で管理していないフォルダと、`.env` のように Git に入れないファイルも調べる。
3. 【本人】ほかの端末で、写真、メモ、保存したパスワード、ブラウザのブックマークの新しいものが見えることを確かめる。同期の状態は、macOS の制限で Claude から読めないことがある。
4. 【本人】この Mac を使わずに、Apple Account、Google、GitHub、Bitwarden にサインインできることを確かめる。2 段階認証のコードも、ほかの端末で受け取れるようにする。
5. 【本人】買い切りのアプリのライセンスキーが、ほかの端末の Bitwarden で見えることを確かめる。Parallels と Windows を使っている Mac では、その 2 つを必ず確かめる。
6. 【Claude】このリポジトリに未コミット、未 push の変更がないことを確かめる。

リポジトリ名やファイル名などの調べた結果は、このリポジトリに書きません。

### 0-4. 工場出荷状態に戻す

**2027 年 1 月 2 日時点、macOS 27.3.1(Apple シリコン)の手順です。** バージョンは実機で、手順は [Apple の公式の説明](https://support.apple.com/ja-jp/102664)で確かめました。macOS が新しくなると、画面の名前や手順が変わることがあります。行う前に公式の説明を開き、違うところがあれば公式の説明に従います。

すべて【本人】が行います。

1. 0-3 がすべて終わっていることを確かめ、Mac を電源につなぐ。
2. 修理に出したことがある Mac、または分からない Mac では、[修理アシスタント](https://support.apple.com/ja-jp/123128)で未完了の修理がないかを確かめる(Apple シリコンで macOS 26 以降の場合)。
3. Apple メニュー > System Settings > General > **Transfer or Reset** > **Erase All Content and Settings** を選ぶ。
4. 画面の案内に沿って、Mac のログインパスワードと Apple Account のパスワードを入力する。
5. 消えるものを確かめ、最後の **Erase All Content & Settings** を押す。ここから先は元に戻せない。途中で Apple Account や iCloud にもう一度サインインするか聞かれても、サインインせずに進む。
6. Mac が再起動したら、Wi-Fi につなぐ。アクティベートのあと、もう一度再起動して初期設定の画面が出る。
   - 自分で使い続けるなら、1 に進む。
   - 売る、譲る、下取りに出すなら、初期設定を進めずに、電源ボタンを長押しして電源を切る。

Erase All Content and Settings が表示されない場合は、[公式の別の手順](https://support.apple.com/ja-jp/102773)を使います。

**未確認**: この手順書に沿った実際の消去は、まだ試していない。

## 1. 本人がすること: Claude を使えるようにする

1. Mac の初期設定を済ませる。言語は English、地域は Japan を選び、日本語を追加する。Apple Account にもサインインする。
2. [Claude のデスクトップアプリ](https://claude.com/download)を入れて、サインインする。
3. Claude の Settings > Capabilities > Computer use で **Enable computer use** をオンにする。
4. 各権限の横の **Open System Settings** を押し、macOS の **Accessibility** と **Screen Recording** を Claude に許可する。反映されない場合は、Claude を開き直す。
   - macOS 27.3 で、以前の Accessibility は **System & App Protection Override** と **Accessibility** の 2 つに[分かれた](https://developer.apple.com/news/?id=oqng0zjk)。Claude の画面の案内と違うときは、画面の案内を優先する。
   - **未確認**: デスクトップアプリでどちらの許可が必要かは、公式の案内に書かれていない。[ターミナル版の案内](https://code.claude.com/docs/en/computer-use)では、System Settings > Privacy & Security > System & App Protection Override で **+** から追加し、**Override System Protections** を選ぶ。**Choose Apps** を選ぶと、クリックや入力が安定しないとされている。
   - Override System Protections は、Mac 全体の操作を許す強い権限。設定が終わって computer use を使わないなら、オフに戻す。
5. Code タブを開き、フォルダにホームフォルダを選ぶ。権限モードは、コマンドの前に確認が入る **Manual** にする。
6. 次の文を貼り付けて送る。

```text
https://github.com/kazuki0924/.dotfiles の README を読み、「2. Claude への決まり」を守って「3. 設定の手順」を上から順に進めてください。【本人】の手順に来たら、することを具体的に伝えて、私の返事を待ってください。
```

設定が終わるまで、Mac をスリープやロックにせず、Claude を開いたままにします。

## 2. Claude への決まり

- コマンドやファイルでできることは computer use を使わず、コマンドで行う。
- 次のことは【本人】に任せ、代わりに行わない。
  - パスワード、認証コード、ライセンスキーの入力
  - アカウントへのサインイン
  - macOS の権限の許可、利用規約への同意、購入
  - Mac の消去(0-4)。Claude は消去の画面を開かず、消去するコマンドも実行しない
- `sudo` が必要なコマンドは、本人にターミナルで実行してもらう。
- computer use では、ブラウザは見るだけ、ターミナルとエディタはクリックだけができる。Web ページの操作にはブラウザ用のツールを使い、文字の入力が必要なら本人に頼む。
- アプリの使用許可は、その手順に必要なものだけを求める。
- 画面の表示がこの手順書と違うときは、推測で進めずに本人に確認する。
- 鍵、トークン、メールアドレスをこのリポジトリに書かない。
- 各手順のあとに「確認」を行い、失敗したら次へ進む前に本人に伝える。

## 3. 設定の手順

### 3-1. リポジトリを取得する

1. 【Claude】`xcode-select -p` を実行する。失敗したら `xcode-select --install` を実行する。
2. 【本人】開発者ツールの画面が出たら Install を押し、終わるまで待つ。
3. 【Claude】リポジトリを取得する。

```bash
git clone https://github.com/kazuki0924/.dotfiles.git ~/.dotfiles
```

### 3-2. Mac の設定とショートカット

【Claude】キーボード、トラックパッド、Dock、Finder、ショートカットなどを設定する。

```bash
~/.dotfiles/setup.sh macos
```

確認: `~/.dotfiles/scripts/macos.sh --check` の差が 0 件。

### 3-3. Homebrew とアプリ

【本人】Claude の Code タブでターミナルを開き(⌃`)、次を実行する。Mac のパスワードを求められたら入力する。

```bash
~/.dotfiles/setup.sh brew apps
```

[Brewfile](Brewfile) のアプリ、フォント、CLI が入ります。

確認: 【Claude】`/opt/homebrew/bin/brew bundle check --verbose --file ~/.dotfiles/Brewfile` で不足がない。

### 3-4. 設定ファイル、拡張機能、Dock

【Claude】zsh、git、Karabiner、Hammerspoon、VS Code Insiders の設定をリンクし、拡張機能と Dock を設定する。元からあるファイルは `.bak` を付けて残る。

```bash
~/.dotfiles/setup.sh link vscode dock
```

確認: `ls -l ~/.zshrc ~/.gitconfig ~/.hammerspoon ~/.config/karabiner` のリンク先が `~/.dotfiles` になっている。

### 3-5. ログインし直す

1. 【本人】一度ログアウトしてログインし、Claude を開いて同じ会話で「続けて」と送る。
2. 【Claude】3-2 の確認をもう一度行う。

### 3-6. 入力ソース

【Claude】System Settings > Keyboard > Input Sources を開き、次の 2 つだけにする。

- Japanese – Romaji
- Unicode Hex Input(Others の中。Hammerspoon がこの入力ソースを使う)

確認: ⌃ Space で 2 つが切り替わる。

### 3-7. アプリの許可

【Claude】アプリを 1 つずつ開き、許可する場所を案内する。【本人】許可する。

macOS 27.3 以降は、「アクセシビリティ」の許可が System & App Protection Override の側に表示されることがある。**未確認**: 下の各アプリがどちらを求めるかは、新しい Mac で確かめていない。アプリの案内に従い、動作は右の列で確認する。

| アプリ | 本人が許可するもの | 【Claude】設定と確認 |
| --- | --- | --- |
| Karabiner-Elements | 入力監視、バックグラウンド実行、ドライバの機能拡張 | 左の ⌘ 単押しで英数、右の ⌘ 単押しでかな、Caps Lock が hyper(⌃⌥⇧⌘)、右の Shift が Caps Lock になる |
| Hammerspoon | アクセシビリティ | Launch Hammerspoon at login をオンにする。ウィンドウを切り替えると英字入力に戻る。複数の画面があれば、hyper + A / D で左 / 右の画面と中身が入れ替わる |
| DisplayLink Manager | 画面収録 | ログイン時の起動をオンにする。外部モニターが映る |
| Display Pilot 2 | 求められたもの | モニターが認識される |
| Keymapp | 求められたもの | ZSA のキーボードをつなぐと、今のキー配置が表示される。配置はキーボード本体に保存されているので、書き込み直しは不要 |
| NordVPN | VPN 構成の追加など、求められたもの | 本人がサインインしたあと、接続できる |

### 3-8. KensingtonWorks

1. 【Claude】[公式サイト](https://www.kensington.com/software/kensingtonworks/)を開き、本人の了承を得て Mac 版をダウンロードし、インストーラを開く。
2. 【本人】インストーラでパスワードを入力し、求められた権限を許可する。
3. 【Claude】ポインタ速度 30、加速オン、慣性スクロールオンにする。追加ボタンには文字サイズの拡大と縮小を割り当てる(2021 年の設定の控えなので、本人に確認する)。

### 3-9. Raycast

0-1 で MacBook Air から書き出し、iCloud Drive に置いたファイルを読み込みます。2 台目、3 台目でも同じファイルを使えます。

1. 【Claude】iCloud Drive の `Raycast` フォルダにファイルがあることを確かめ、一番新しいものをこの Mac にダウンロードする。フォルダがなければ、【本人】MacBook Air と同じ Apple Account でサインインし、iCloud Drive をオンにする。

```bash
ls -lt ~/Library/Mobile\ Documents/com~apple~CloudDocs/Raycast
```

```bash
brctl download ~/Library/Mobile\ Documents/com~apple~CloudDocs/Raycast/"ファイル名"
```

2. 【Claude】computer use で Raycast の **Import Settings & Data** を開く。
3. 【Claude】読み込む項目は、**Settings, Aliases & Hotkeys**、**Extensions**、**Quicklinks**、**Snippets**、**Window Management Layouts** にする。クリップボードの履歴やチャットなどのデータは外す。
4. 【Claude】iCloud Drive の `Raycast` フォルダのファイルを選び、パスフレーズの入力欄まで進める。
5. 【本人】Bitwarden に保存したパスフレーズを入力する。
6. 【Claude】読み込みを終える。Settings > Keyboard > Hyper Key が None 以外なら、None にする。
7. 【本人】求められた macOS の権限を許可し、各拡張機能にサインインする。

確認: 【Claude】次のとおりになっている。違うものがあれば本人に伝える。

- 起動キー、Navigation Bindings、拡張機能、Settings > Shortcuts のショートカットとエイリアスが、MacBook Air と同じ
- hyper + A / D と hyper + Return に、Raycast のショートカットが割り当たっていない。Hammerspoon で使うので、あれば Raycast 側を外す
- Hyper Key: 設定しない。Caps Lock を hyper にするのは Karabiner なので、両方で設定するとぶつかる

**未確定**: MacBook Air の起動キーや拡張機能などの具体的な値は、Air の設定を確かめてからここに書く。

### 3-10. Warp

1. 【本人】サインインする。
2. 【Claude】Settings で Vim モードをオン、不透明度を 80、文字サイズを 13、テーマを OS に合わせる設定にする。
3. 【本人】専用ウィンドウのホットキーに ⌃⌥⇧⌘ T を入力する。位置は画面の上端にする(Claude は Warp に文字を入力できない)。

### 3-11. サインイン

1. 【本人】Chrome、Slack、Notion、Bitwarden、Steam、Discord、NordVPN にサインインする。Chrome は同期をオンにし、既定のブラウザにする。
2. 【本人】ターミナルで GitHub にログインする。SSH を選ぶと、鍵の作成と登録もできる。

```bash
gh auth login
```

3. 【本人】ターミナルで git の名前とメールアドレスを設定する。公開しないため、リポジトリの外の `~/.gitconfig.user` に保存する。

```bash
git config --file ~/.gitconfig.user user.name "名前"
```

```bash
git config --file ~/.gitconfig.user user.email "メールアドレス"
```

### 3-12. ディスクの暗号化(FileVault)

Mac をなくしたり盗まれたりしても、中身を読まれないようにします。

1. 【Claude】今の状態を調べる。`FileVault is On.` と出たら、この手順は終わり。

```bash
fdesetup status
```

2. 【本人】オフなら、System Settings > Privacy & Security > FileVault でオンにする([公式の説明](https://support.apple.com/guide/mac-help/mh11785/mac))。復旧キーが表示されたら、Bitwarden に保存する。

ログインのパスワードと復旧の手段を両方なくすと、ディスクの中身は取り出せなくなります。復旧キーは、このリポジトリにも Claude との会話にも書きません。

確認: 【Claude】`fdesetup status` が `FileVault is On.` になっている。暗号化の途中なら、そのことを本人に伝える。

### 3-13. 仕上げ

【Claude】各手順の「確認」をまとめて行い、終わったこと、失敗したこと、本人に残っていることを一覧で伝える。

## 4. Parallels Desktop と Windows 11(使う Mac だけ)

キーの値はこのリポジトリに書かず、Bitwarden に保存します。どちらのライセンスも 1 本で同時に使えるのは 1 台なので、複数の Mac で使うには台数分が必要です。

### リセット前に【本人】が確認すること

- [Parallels アカウント](https://my.parallels.com/)で、ライセンスとキー全体が見える([探し方](https://kb.parallels.com/115424))。
- Parallels のライセンスがフル版かアップグレード版か。アップグレード版の認証には、[以前のバージョンのキーも必要](https://kb.parallels.com/en/124225)なので、そのキーも保存しておく。【Claude】次のコマンドで調べる。`False` ならフル版、`True` ならアップグレード版。キーは表示されない。

```bash
/usr/bin/python3 -c "import json; d=json.load(open('/Library/Preferences/Parallels/licenses.json'))['license']; d=json.loads(d) if isinstance(d,str) else d; print(d['is_upgrade'])"
```

- Windows のプロダクトキーが、Microsoft の注文メールか[注文履歴](https://account.microsoft.com/billing/orders/)で見える。
- 今の macOS(リセット後に使うのと同じバージョン)で Parallels と Windows が起動する。
- Windows の Settings > System > Activation で、認証済みであることとエディションを確認し、Microsoft アカウントを紐付けている。

確認できないものがあれば、リセットしません。

### 新しい Mac での手順

1. 【Claude】本人の了承を得て、ライセンスと同じバージョンの Parallels Desktop を入れる。バージョン 18 は[旧バージョンのページ](https://kb.parallels.com/en/5802)にある。
   - 永続ライセンスは購入したバージョンだけが対象なので、最新版は入れない。アップグレードや試用の案内も選ばない。
   - バージョン 18 は macOS 26 以降に[正式対応していない](https://kb.parallels.com/114381)。
2. 【本人】ライセンスを登録した Parallels アカウントでサインインし、一覧からライセンスを選ぶ。使用中と表示されたら [Activate on This Mac](https://kb.parallels.com/123461) を選ぶ。
3. 【Claude】Windows 11 を、購入したものと同じエディション(Pro)で新しく入れる。
4. 【本人】Windows の Settings > System > Activation > Change product key にキーを入力する。
   - 拒否されたら、Troubleshoot から[再認証](https://support.microsoft.com/help/20530)する。それでも通らなければ、買い直す前に注文メールを添えて Microsoft サポートに連絡する。

## 作業を始めるとき(hyper + Return)

hyper(Caps Lock)+ Return を押すと、Hammerspoon が次を続けて行います。処理は [start_work.lua](hammerspoon/start_work.lua) にあります。

1. 開いているアプリをすべて終了する。Claude やターミナルも終了するので、実行中の作業は止まる。
   - 強制終了はしない。保存の確認が出たアプリは返事を待ち、60 秒たっても終わらなければ開いたまま残して進む。
   - Finder と、Raycast や DisplayLink Manager などメニューバーだけに出るアプリは終了しない。
2. 外部モニターの枚数に合わせてアプリを起動する。Mac 本体の画面は、開いていても数えない。

| 外部モニター | 起動するアプリ |
| --- | --- |
| 3 枚 | 左に Slack、真ん中に Claude、右に Chrome。それぞれ画面いっぱいに広げる(macOS のフルスクリーンにはしない) |
| それ以外 | Claude だけ。広げない |

左右の順は、System Settings > Displays の並びで決まります。

確認: 【本人】開いている書類を保存してから hyper + Return を押す。Claude も終了するので、Claude は代わりに試さない。

**未確認**: 実際のアプリの終了と、3 枚の外部モニターへの配置は、まだ試していない。

## 設定を変えたとき

VS Code Insiders、Karabiner、zsh などの設定はリンクなので、変更はそのままこのリポジトリに反映されます。commit して push し、他の Mac では `git pull` します。

Mac 本体の設定を変えたときは、`scripts/macos.sh` も直します。その Mac だけの zsh 設定は `~/.zshrc.local` に書きます。

Raycast の設定は MacBook Air で変え、0-1 の手順 3 から書き出し直し、iCloud Drive の `Raycast` フォルダに置きます。読み込みは今の設定に追加する形で、[上書きはされない](https://manual.raycast.com/import-export)ため、設定済みの Mac で変わらない項目は手で直します。

以前の設定は [.dotfiles-bk](https://github.com/kazuki0924/.dotfiles-bk)(非公開)にあります。

## 2 台の Mac の違いを調べるとき

それぞれの Mac で次を実行すると、設定とアプリの一覧がホームの `mac-inventory-<機種>.txt` に書き出されます。読み取るだけで、設定は変えません。2 つのファイルを Claude に渡すと、違いをまとめます。

```bash
curl -fsSL https://raw.githubusercontent.com/kazuki0924/.dotfiles/main/scripts/inventory.sh | bash
```
