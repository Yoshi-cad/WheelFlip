#!/bin/zsh
# ./build.sh          ビルドとセルフテスト
# ./build.sh install  さらに /Applications へ入れて起動
# ./build.sh dmg      さらに build/ に配布用 dmg を作成
set -e
cd "${0:A:h}"
APP=build/WheelFlip.app
DEST=/Applications/WheelFlip.app
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
if [[ ! -f AppIcon.icns || icon.swift -nt AppIcon.icns ]]; then
  swift icon.swift build/AppIcon.iconset
  iconutil -c icns build/AppIcon.iconset -o AppIcon.icns
fi
cp AppIcon.icns "$APP/Contents/Resources/"
cp Info.plist "$APP/Contents/"
swiftc -O -swift-version 5 -target "$(uname -m)-apple-macos13.0" main.swift -o "$APP/Contents/MacOS/WheelFlip"
codesign --force --sign - "$APP"
codesign --verify --strict "$APP"
"$APP/Contents/MacOS/WheelFlip" --selftest

if [[ "$1" == dmg ]]; then
  VER=$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' Info.plist)
  STAGE=build/dmg
  DMG=build/WheelFlip-$VER-$(uname -m).dmg
  rm -rf "$STAGE" "$DMG"
  mkdir -p "$STAGE"
  ditto "$APP" "$STAGE/WheelFlip.app"
  ln -s /Applications "$STAGE/Applications"
  hdiutil create -volname WheelFlip -srcfolder "$STAGE" -fs HFS+ -format UDZO "$DMG"
  rm -rf "$STAGE"
  hdiutil verify "$DMG"
  echo "作成しました: $PWD/$DMG"
fi

[[ "$1" == install ]] || exit 0
hash_of() { codesign -dvvv "$1" 2>&1 | sed -n 's/^CDHash=//p'; }
if [[ -d "$DEST" && "$(hash_of $DEST)" == "$(hash_of $APP)" ]]; then
  echo "変更なし。"
else
  if pkill -x WheelFlip; then while pgrep -x WheelFlip >/dev/null; do sleep 0.1; done; fi
  # 中身が変わると以前の許可は無効なまま残るので、このアプリの分だけ消して付け直す。
  # (アプリを消した後だと tccutil が見つけられず失敗するため、必ず先に行う)
  if [[ -d "$DEST" ]]; then tccutil reset Accessibility local.wheelflip; fi
  rm -rf "$DEST"
  ditto "$APP" "$DEST"
fi
open "$DEST"
echo "起動しました: $DEST"
