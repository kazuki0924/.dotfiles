# .dotfiles

新しい Mac を 1 から設定するための手順書です。2 台目、3 台目も同じ手順で同じ状態になります。

対象は Apple シリコンの Mac です(macOS 26 で作成)。

## 1. Mac の初期設定

1. 画面の案内に沿って設定する。言語は English、地域は Japan を選び、日本語を追加する。
2. Apple Account でサインインする。

## 2. このリポジトリを取得する

Terminal.app を開いて実行します。

```bash
git clone https://github.com/kazuki0924/.dotfiles.git ~/.dotfiles
```

初回は開発者ツールのインストールを求められます。インストールが終わったら、もう一度同じコマンドを実行してください。

## 3. セットアップを実行する

```bash
~/.dotfiles/setup.sh
```

次の順に進みます。途中で Mac のパスワードを求められることがあります。

| 順番 | 手順 | 内容 |
| --- | --- | --- |
| 1 | `macos` | キーボード、トラックパッド、Dock、Finder などの設定とショートカット |
| 2 | `brew` | Homebrew |
| 3 | `apps` | [Brewfile](Brewfile) のアプリ、フォント、CLI |
| 4 | `link` | zsh、git、Karabiner、Hammerspoon、VS Code Insiders の設定ファイル |
| 5 | `vscode` | VS Code Insiders の拡張機能 |
| 6 | `dock` | Dock に並べるアプリ |

失敗した手順は最後に表示されます。`~/.dotfiles/setup.sh apps` のように、手順の名前を付けるとそこだけやり直せます。

終わったら、一度ログアウトしてログインし直します。

## 4. 手動の設定

### 入力ソース

システム設定 > Keyboard > Input Sources で、次の 2 つだけにします。

- Japanese – Romaji
- Unicode Hex Input(Others の中。Hammerspoon がこの入力ソースを使います)

### アプリの許可

起動して、表示される案内に沿って許可します。

- **Karabiner-Elements**: 入力監視、バックグラウンド実行、ドライバの機能拡張。左の ⌘ 単押しで英数、右の ⌘ 単押しでかな、Caps Lock が Control になります。
- **Hammerspoon**: アクセシビリティ。Launch Hammerspoon at login もオンにします。
- **DisplayLink Manager**: 画面収録。ログイン時の起動もオンにします。

### KensingtonWorks

Homebrew にないため、[公式サイト](https://www.kensington.com/software/kensingtonworks/)から入れます。アクセシビリティなどの許可が必要です。

以前の設定の控え(2021 年): ポインタ速度 30、加速オン、慣性スクロールオン、追加ボタンは文字サイズの拡大と縮小。

### Raycast

- 起動キー: ⌥ Space
- Navigation Bindings: Vim
- 拡張機能: GitHub、Bitwarden、Brew、Folder Search

### Warp

- Vim モード: オン
- 専用ウィンドウのホットキー: ⌃⌥⇧⌘ T、画面の上端に表示
- 不透明度: 80、文字サイズ: 13、テーマ: OS に合わせる

### Chrome

ログインして同期をオンにし、既定のブラウザにします。

### Git と GitHub

名前とメールアドレスは公開しないため、リポジトリの外の `~/.gitconfig.user` に保存します。

```bash
git config --file ~/.gitconfig.user user.name "名前"
```

```bash
git config --file ~/.gitconfig.user user.email "メールアドレス"
```

GitHub にログインします。SSH を選ぶと、新しい鍵の作成と登録もできます。

```bash
gh auth login
```

### 言語のバージョン

必要になったら `fnm install --lts`(Node.js)、`goenv install <version>`(Go)、`tenv tf install`(Terraform)で入れます。

## 5. Parallels Desktop と Windows 11

キーは公開リポジトリに書かず、Bitwarden などに保存します。

### リセット前に控えるもの

- **Parallels Desktop のキー**: [Parallels アカウント](https://my.parallels.com/)の Active subscriptions and permanent licenses で確認できます。ない場合は Legacy licenses か購入時のメールを見ます([公式の説明](https://kb.parallels.com/115424))。`prlsrvctl info --license` で表示されるのはキーの一部だけです。
- **Windows 11**: Windows の Settings > System > Activation を開きます。
  - プロダクトキーで認証した場合は、購入時のメールや Microsoft の注文履歴にあるキーを控えます。この画面にキーの全体は表示されません。
  - デジタルライセンスの場合は、控えるキーがありません。Microsoft アカウントに紐付いているかと、エディション(Home か Pro)を確認します。

### 新しい Mac での手順

1. 持っているキーのバージョンに合う Parallels Desktop を入れる。最新版は別のキーが必要になることがあるため、Brewfile には入れていません。
   - バージョン 18: [旧バージョンのダウンロード](https://kb.parallels.com/en/5802)
   - 最新版: [ダウンロード](https://www.parallels.com/products/desktop/download/)
2. キーを登録した Parallels アカウントでサインインし、一覧からライセンスを選ぶ([公式の説明](https://kb.parallels.com/114585))。
3. Windows 11 を、以前と同じエディションで新しくインストールする。
4. Settings > System > Activation で認証する。
   - キーがある場合は Change product key に入力する。
   - デジタルライセンスの場合は、同じ Microsoft アカウントでサインインし、Troubleshoot から再認証する([公式の説明](https://support.microsoft.com/help/20530))。

## 設定を変えたとき

今の Mac とこのリポジトリの Mac 設定の差は、次のコマンドで確認できます。何も変更しません。

```bash
~/.dotfiles/scripts/macos.sh --check
```

VS Code Insiders、Karabiner、zsh などの設定はリンクなので、変更はそのままこのリポジトリに反映されます。commit して push し、他の Mac では `git pull` します。

その Mac だけの zsh 設定は `~/.zshrc.local` に書きます。鍵やトークンはこのリポジトリに入れません。

以前の設定は [.dotfiles-bk](https://github.com/kazuki0924/.dotfiles-bk) にあります。
