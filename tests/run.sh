#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p build
clang -std=c11 -Wall -Werror tests/recovery.c -o build/test-recovery
build/test-recovery
test -f build/SpotifyModule.o || bash spotify/compile.sh
bash link-bridge.sh tests/relay.m build/test-relay
build/test-relay
clang -std=c11 -D_DARWIN_C_SOURCE -I. -Wall -Werror tests/test_eq.c -o build/test-eq
build/test-eq
swiftc -target arm64-apple-macosx15.0 -module-cache-path "$TMPDIR/spb-swift-cache" -O -parse-as-library -whole-module-optimization -import-objc-header reference/SpatialRelay/AudioCaptureBridge.h build/relay/*.swift spotify/Route.swift spotify/Chrome.swift spotify/AppInput.swift tests/ChromeTest.swift build/relay/capture.o -lc++ -framework AVFoundation -o build/test-chrome
build/test-chrome
