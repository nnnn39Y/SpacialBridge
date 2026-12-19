#!/bin/sh
set -eu
cd "$(dirname "$0")"
export MACOSX_DEPLOYMENT_TARGET=15.0
app=${APP:-build/SpacialBridge.app}
mkdir -p "$app/Contents/MacOS"
mkdir -p "$app/Contents/Resources"
cp assets/SpacialBridge.icns LICENSE THIRD_PARTY.md "$app/Contents/Resources/"
cp reference/SpatialRelay/LICENSE "$app/Contents/Resources/SpatialRelay-LICENSE.txt"
bash spotify/compile.sh
cat > "$app/Contents/Info.plist" <<'PLIST'
<plist version="1.0"><dict>
<key>NSAudioCaptureUsageDescription</key><string>接続時に選択したアプリの音声（Chromeは全タブや通話を含む）を取得してBlackHoleへ送ります。音声は保存しません。</string>
<key>NSMicrophoneUsageDescription</key><string>BlackHole 2ch の音声をBluetooth出力へ中継します。録音は保存しません。</string>
<key>CFBundleExecutable</key><string>SpacialBridge</string>
<key>CFBundleIdentifier</key><string>io.github.nnnn39y.SpacialBridge</string>
<key>CFBundleName</key><string>SpacialBridge</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>LSUIElement</key><true/>
<key>CFBundleIconFile</key><string>SpacialBridge.icns</string>
<key>LSMinimumSystemVersion</key><string>15.0</string>
<key>CFBundleShortVersionString</key><string>0.6.0</string>
<key>NSHumanReadableCopyright</key><string>Copyright © 2026 @nnnn39y</string>
<key>CFBundleVersion</key><string>6</string>
</dict></plist>
PLIST
bash link-bridge.sh bridge.m "$app/Contents/MacOS/SpacialBridge"
codesign --force --sign - "$app"
codesign --verify "$app"
