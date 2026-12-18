#!/bin/bash
set -eu
cd "$(dirname "$0")"
bash prepare.sh
swiftc -target arm64-apple-macosx15.0 -module-cache-path "$TMPDIR/spb-swift-cache" -O -parse-as-library -whole-module-optimization -module-name SpotifyModule -emit-objc-header-path ../build/SpotifyModule.h -import-objc-header ../reference/SpatialRelay/AudioCaptureBridge.h -emit-object ../build/relay/*.swift Route.swift SpotifyInput.swift -o ../build/SpotifyModule.o
