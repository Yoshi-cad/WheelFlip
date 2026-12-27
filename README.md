[![ライセンス: MIT](https://img.shields.io/badge/%E3%83%A9%E3%82%A4%E3%82%BB%E3%83%B3%E3%82%B9-MIT-2e7d32)](LICENSE)

<img src="docs/icon.png" width="128" alt="WheelFlip のアイコン">

# WheelFlip

日本語 | [English](#english)

マウスホイールのスクロール方向だけを逆にする、Mac 用の小さなメニューバー常駐アプリです。
トラックパッドは「ナチュラルなスクロール」のまま、マウスだけを従来の方向にできます。

- **対応環境:** Apple Silicon の Mac、macOS 13 以降(動作確認は macOS 27)
- **表示言語:** 日本語、英語(macOS の言語に合わせて切り替わります)

<img src="docs/menu.png" width="246" alt="メニューバーのアイコンをクリックしたときのメニュー。動作状態、マウスホイールを逆にする、横スクロールも逆にする、ログイン時に起動、終了が並ぶ">

メニューバーのアイコンをクリックすると、このメニューが開きます。

## 主な機能

- **ホイールだけを反転:** トラックパッドの操作と慣性スクロールは変えません
- **横スクロールの反転:** 必要な場合だけオンにできます
- **ログイン時に起動:** 初回の起動時に自動で登録され、メニューからオフにできます
- **再起動なしで反映:** アクセシビリティを許可すると、約 2 秒で動き始めます

## インストール

1. このリポジトリーの Releases から DMG をダウンロードして開きます。
2. `WheelFlip.app` を `Applications`(アプリケーション)フォルダーへドラッグします。

   <img src="docs/install-1-dmg.png" width="380" alt="DMG を開いた画面。WheelFlip.app から Applications フォルダーへの矢印">

3. 「アプリケーション」フォルダーの WheelFlip を開きます。初回は警告が出るので、次の手順で許可します。

### 初回に「開いていません」と出たら

WheelFlip は Apple の公証を受けていないため、初回は macOS に止められます。
ダウンロード元がこのリポジトリーの Releases であることを確かめてから進めてください。

**①** 警告が出たら「**完了**」を押します。青い「ゴミ箱に入れる」を押すと、アプリが削除されるので注意してください。

<img src="docs/install-2-warning.png" width="296" alt="「WheelFlip.app は開いていません」という警告。「完了」に 1 の印">

**②**「システム設定 > プライバシーとセキュリティ」を一番下までスクロールし、「"WheelFlip.app" がブロックされました」の横にある「**このまま開く**」を押します。

<img src="docs/install-3-open-anyway.png" width="482" alt="「プライバシーとセキュリティ」のセキュリティ欄。「このまま開く」に 2 の印">

この表示は、①で「完了」を押したあとに出ます。見当たらないときは、もう一度 WheelFlip を開いて①からやり直してください。

**③** もう一度確認画面が出たら、開くほうを選びます。パスワードや Touch ID を求められたら、画面の案内に従ってください。

メニューバーにマウスのアイコンが出れば起動は完了です。この操作は初回だけですが、更新版を入れたときは再び必要になることがあります。

### 最初の設定

#### 1. アクセシビリティを許可する

macOS 27.3 では、設定画面の名前が「アクセシビリティ」から「**システムとアプリの保護の上書き**」に変わっています。
許可を求めるダイアログが出ないこともあるため、次の手順で追加してください。

**①** メニューバーのマウスのアイコンをクリックし、「許可の設定画面を開く…」を選びます。

<img src="docs/permission-1-menu.png" width="330" alt="WheelFlip のメニュー。「許可の設定画面を開く…」に 1 の印">

**②** 開いた画面で「+」を押し、**③**「最近の要求」にある「WheelFlip.app」を選びます。
確認やパスワードの入力を求められたら、画面の案内に従ってください。

<img src="docs/permission-2-add.png" width="492" alt="「システムとアプリの保護の上書き」の画面。「+」に 2、最近の要求の WheelFlip.app に 3 の印">

「最近の要求」に出ないときは、「アプリを選択…」から「アプリケーション」フォルダーの WheelFlip を選びます。

**④** 一覧に WheelFlip.app が加われば完了です。約 2 秒で動き始め、メニューバーのアイコンが塗りつぶしに変わります。アプリの再起動は不要です。

<img src="docs/permission-3-done.png" width="468" alt="一覧に加わった WheelFlip.app。「この Mac 全体とすべてのアプリを制御します」と表示されている">

<details>
<summary>設定画面を自分で開く場合</summary>

「システム設定 > プライバシーとセキュリティ」を下へスクロールし、「システムとアプリの保護の上書き」を開きます。

<img src="docs/permission-settings.png" width="492" alt="「プライバシーとセキュリティ」の一覧。「システムとアプリの保護の上書き」に印">

</details>

<details>
<summary>画面の名前が「アクセシビリティ」の macOS の場合</summary>

「システム設定 > プライバシーとセキュリティ > アクセシビリティ」を開き、WheelFlip のスイッチをオンにします。

</details>

#### 2. 「ナチュラルなスクロール」をオンにする

「システム設定 > トラックパッド」で「ナチュラルなスクロール」をオンにします。
オフのときは、WheelFlip のメニューに設定画面を開く項目が出ます。

#### この許可で行うこと

「この Mac 全体とすべてのアプリを制御します」と表示されるのは、macOS がこの許可をまとめて扱うためです。
WheelFlip はスクロールの向きを書き換えるためだけに使います。
受け取るのはスクロールのイベントだけで、キー入力やクリックは受け取らず、通信も行いません。

## 使えないもの・困ったとき

| 状況 | 説明 |
|---|---|
| Magic Mouse が反転しない | トラックパッドと同じ形式の信号を送るため、区別できず対象外です |
| 更新したら動かなくなった | 以前の許可が無効になっています。許可の設定画面で WheelFlip を選んで「−」で削除し、アプリを開き直してから、もう一度追加してください |
| メニューバーに「キーボードとマウスにアクセス中」と出る | 許可を使っているアプリを macOS が知らせる表示で、異常ではありません |
| マウスとトラックパッドの向きが両方とも逆 | 「ナチュラルなスクロール」がオフになっています |

### アンインストール

メニューの「ログイン時に起動」をオフにして WheelFlip を終了し、`WheelFlip.app` をごみ箱に入れます。

## 開発者向け

Swift 5.9 以降(Xcode 15 以降)が必要です。

```bash
./build.sh          # build/ にアプリを作成し、セルフテストを実行
./build.sh dmg      # さらに配布用の DMG を作成
./build.sh install  # さらに /Applications へ入れて起動
```

署名はアドホック署名です。中身が変わるとアクセシビリティの許可が無効になるため、`install` は以前の許可を消します。インストール後にもう一度オンにしてください。

| ファイル | 内容 |
|---|---|
| `main.swift` | アプリ本体とセルフテスト |
| `Info.plist` | アプリの情報とバージョン番号 |
| `icon.swift` | アプリのアイコンの作成 |
| `build.sh` | ビルド、DMG の作成、インストール |

## 変更履歴

[CHANGELOG.md](CHANGELOG.md) を参照してください。

## ライセンス

[MIT License](LICENSE) です。著作権表示とライセンス文を残せば、商用も含めて自由に使用・改変・再配布できます。
外部のライブラリや素材は同梱していません。アプリのアイコンは `icon.swift` で描いた自作のものです。

Mac、macOS、Magic Mouse は Apple の商標です。本アプリは同社と関係のない非公式のものです。

---

## English

WheelFlip is a small menu bar app for Mac that reverses the scroll direction of the mouse wheel only.
Keep natural scrolling on the trackpad while the mouse scrolls the traditional way.

- **Requirements:** Apple Silicon Mac, macOS 13 or later (tested on macOS 27)
- **App language:** English and Japanese (follows the macOS language)

<img src="docs/en-menu.png" width="290" alt="Menu shown when you click the menu bar icon">

### Installation

1. Download the DMG from this repository's Releases and open it.
2. Drag `WheelFlip.app` to the Applications folder and open it.
3. Allow WheelFlip to control your Mac (see below).
4. Turn on "Natural scrolling" in System Settings > Trackpad.

#### If macOS says the app was not opened

The app is not notarized by Apple, so macOS blocks it the first time. Make sure you downloaded it from this repository's Releases, then:

1. In the warning, click "Done" (「完了」 in the image, which shows the warning in Japanese). Do not click the blue button, which moves the app to the Trash.
2. Go to System Settings > Privacy & Security, scroll to the bottom and click "Open Anyway" next to the message about WheelFlip.app.
3. If macOS asks again, choose to open the app and follow the instructions for your password or Touch ID.

<img src="docs/install-2-warning.png" width="296" alt="Step 1: click Done in the warning">

<img src="docs/en-install-3-open-anyway.png" width="504" alt="Step 2: click Open Anyway in Privacy & Security">

#### Allowing WheelFlip

On macOS 27.3 the Accessibility page is called "System & App Protection Override" and a "+" button instead of switches. macOS may not show a prompt, so add the app yourself:

1. Click the mouse icon in the menu bar and choose "Open Permission Settings…".
2. Click "+" on the page that opens.
3. Choose WheelFlip.app under the recent requests, or from the Applications folder if a file window opens. If macOS asks for confirmation or a password, follow the instructions on screen.

WheelFlip starts working in about two seconds. No restart is needed.

<img src="docs/en-permission-1-menu.png" width="330" alt="Step 1: open the permission settings from the WheelFlip menu">

<img src="docs/en-permission-2-add.png" width="504" alt="Step 2: click + on the System &amp; App Protection Override page">

When WheelFlip.app appears in the list, you are done:

<img src="docs/en-permission-3-done.png" width="468" alt="WheelFlip.app in the list with the note Control your entire Mac and all apps">

If your macOS still shows "Accessibility", go to System Settings > Privacy & Security > Accessibility and turn on WheelFlip.

WheelFlip registers itself to open at login on first launch. You can turn this off with "Open at Login" in its menu.

This permission is used to change the scroll direction. The app receives scroll events only, not key presses or clicks, and makes no network connections.

### Limitations

- Magic Mouse is not supported, because its scroll events look the same as the trackpad's.
- After an update, remove WheelFlip from the permission list with "−", reopen the app and add it again.

### Building

Swift 5.9 or later (Xcode 15 or later) is required.

```bash
./build.sh          # builds the app in build/ and runs the self-test
./build.sh dmg      # also creates the DMG
./build.sh install  # also installs to /Applications and launches it
```

### License

Released under the [MIT License](LICENSE). No third-party libraries or assets are included.

Mac, macOS and Magic Mouse are trademarks of Apple. This is an unofficial app, not affiliated with Apple.
