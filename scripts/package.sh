#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
export APP=build/SpacialBridge.app
test "$(uname -m)" = arm64
sh build-bridge.sh
sh tests/run.sh
sh tests/spotify.sh
exe="$APP/Contents/MacOS/SpacialBridge"
test "$(lipo -archs "$exe")" = arm64
test "$(otool -l "$exe" | awk '/minos /{print $2}')" = 15.0
plutil -lint "$APP/Contents/Info.plist"
test "$(plutil -extract CFBundleShortVersionString raw "$APP/Contents/Info.plist")" = 0.6.0
cmp reference/SpatialRelay/LICENSE "$APP/Contents/Resources/SpatialRelay-LICENSE.txt"
codesign --verify --strict "$APP"
mkdir -p dist
file=SpacialBridge-v0.6.0-beta-arm64.zip
tmp=$(mktemp -d)
ditto -c -k --norsrc --noextattr --noqtn --keepParent "$APP" "$tmp/$file"
ditto -x -k "$tmp/$file" "$tmp/unpack"
codesign --verify --strict "$tmp/unpack/SpacialBridge.app"
mv "$tmp/$file" "dist/$file"
cd dist
shasum -a 256 "$file" > "$file.sha256"
shasum -a 256 -c "$file.sha256"
