#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
export MACOSX_DEPLOYMENT_TARGET=15.0
pub=.
src=$pub/reference/SpatialRelay
d=.
b=build
app=build/SpacialBridge.app
test "$(uname -m)" = arm64
tmp=$(mktemp -d "${TMPDIR}spbu.XXXXXXXX")
trap 'rm -f "$tmp"/*.swift; rmdir "$tmp"' EXIT
mkdir -p "$b" "$app/Contents/"{MacOS,Resources}
cp "$src"/*.swift "$pub"/spotify/{Route,AppInput}.swift Discovery.swift "$d/StartupPolicy.swift" "$d/Direct.swift" "$tmp/"
python3 "$d/prepare.py" "$tmp"
clang++ -target arm64-apple-macosx15.0 -std=c++17 -O2 -fobjc-arc -c "$src/AudioCaptureBridge.mm" -o "$b/capture.o"
swiftc -target arm64-apple-macosx15.0 -module-cache-path "$TMPDIR/spb-swift-cache" -O -parse-as-library -whole-module-optimization -module-name Integrated -emit-objc-header-path "$b/Integrated.h" -I "$src" -import-objc-header "$d/BridgeHeader.h" "$tmp"/*.swift -emit-object -o "$b/Integrated.o"
cp "$src/LICENSE" "$app/Contents/Resources/SpatialRelay-LICENSE.txt"
cp -R en.lproj "$app/Contents/Resources/"
cp LICENSE THIRD_PARTY.md "$app/Contents/Resources/"
cp "$pub/assets/SpacialBridge.icns" "$app/Contents/Resources/"
cp "$d/Info.plist" "$app/Contents/"
bash link-bridge.sh bridge.m "$app/Contents/MacOS/SpacialBridge"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
