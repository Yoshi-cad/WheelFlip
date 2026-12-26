[![ライセンス: MIT](https://img.shields.io/badge/%E3%83%A9%E3%82%A4%E3%82%BB%E3%83%B3%E3%82%B9-MIT-2e7d32)](LICENSE)

<img src="docs/icon.png" width="128" alt="WheelFlip のアイコン">

# WheelFlip

日本語 | [English](#english)

マウスホイールのスクロール方向だけを逆にする、Mac 用の小さなメニューバー常駐アプリです。
トラックパッドは「ナチュラルなスクロール」のまま、マウスだけを従来の方向にできます。

- **対応環境:** Apple Silicon の Mac、macOS 13 以降(動作確認は macOS 27)
- **表示言語:** 日本語

<img src="docs/menu.png" width="246" alt="メニューバーのアイコンをクリックしたときのメニュー。動作状態、マウスホイールを逆にする、横スクロールも逆にする、ログイン時に起動、終了が並ぶ">

メニューバーのアイコンをクリックすると、このメニューが開きます。

## 主な機能

- **ホイールだけを反転:** トラックパッドの操作と慣性スクロールは変えません
- **横スクロールの反転:** 必要な場合だけオンにできます
- **ログイン時に起動:** 初回の起動時に自動で登録され、メニューからオフにできます
- **再起動なしで反映:** アクセシビリティを許可すると、約 2 秒で動き始めます

## インストール

1. このリポジトリーの Releases から DMG をダウンロードして開きます。
2. `WheelFlip.app` を「アプリケーション」フォルダーへドラッグします。
3. アプリを開きます。メニューバーにマウスのアイコンが出ます。

Apple の公証を受けていないため、初回は macOS に止められることがあります。
その場合は「システム設定 > プライバシーとセキュリティ」を開き、WheelFlip の「このまま開く」を選んでください。

### 最初の設定

1. 「システム設定 > プライバシーとセキュリティ > アクセシビリティ」で WheelFlip をオンにします。
2. 「システム設定 > トラックパッド」で「ナチュラルなスクロール」をオンにします。

どちらの画面も、設定が必要なときは WheelFlip のメニューから開けます。
動き始めると、メニューバーのアイコンが塗りつぶしに変わります。

アクセシビリティの許可は、スクロールの向きを書き換えるために使います。
受け取るのはスクロールのイベントだけです。キー入力やクリックは受け取らず、通信も行いません。

## 使えないもの・困ったとき

| 状況 | 説明 |
|---|---|
| Magic Mouse が反転しない | トラックパッドと同じ形式の信号を送るため、区別できず対象外です |
| 更新したら動かなくなった | 以前の許可が無効になっています。アクセシビリティの一覧から WheelFlip を削除し、アプリを開き直して許可してください |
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
- **App language:** Japanese only

<img src="docs/menu.png" width="246" alt="Menu shown when you click the menu bar icon">

The menu shows the current status, followed by: reverse the mouse wheel, reverse horizontal scrolling too, open at login, and quit.

### Installation

1. Download the DMG from this repository's Releases and open it.
2. Drag `WheelFlip.app` to the Applications folder and open it.
3. Turn on WheelFlip in System Settings > Privacy & Security > Accessibility.
4. Turn on "Natural scrolling" in System Settings > Trackpad.

The app is not notarized by Apple, so macOS may block it the first time.
If so, go to System Settings > Privacy & Security and choose "Open Anyway" for WheelFlip.

WheelFlip registers itself to open at login on first launch. You can turn this off with 「ログイン時に起動」 in its menu.

The Accessibility permission is used to change the scroll direction. The app receives scroll events only, not key presses or clicks, and makes no network connections.

### Limitations

- Magic Mouse is not supported, because its scroll events look the same as the trackpad's.
- After an update, remove WheelFlip from the Accessibility list, reopen the app and allow it again.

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
