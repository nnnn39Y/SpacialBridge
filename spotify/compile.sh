#!/bin/bash
set -eu
cd "$(dirname "$0")"
bash prepare.sh
src=$(mktemp -d "${TMPDIR}spb-release.XXXXXXXX")
trap 'rm -f "$src"/*.swift; rmdir "$src"' EXIT
cp ../build/relay/*.swift "$src/"
python3 prepare.py "$src"
cp "$src"/*.swift ../build/relay/
swiftc -target arm64-apple-macosx15.0 -module-cache-path "$TMPDIR/spb-swift-cache" -O -parse-as-library -whole-module-optimization -module-name SpotifyModule -emit-objc-header-path ../build/SpotifyModule.h -import-objc-header ../reference/SpatialRelay/AudioCaptureBridge.h -emit-object "$src"/*.swift Route.swift AppInput.swift Chrome.swift -o ../build/SpotifyModule.o
