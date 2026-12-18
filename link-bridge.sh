#!/bin/bash
set -eu
clang -target arm64-apple-macosx15.0 -fmodules -fmodules-cache-path="$TMPDIR/spb-clang" -O2 -fobjc-arc -Wall -Werror -c "$1" -o build/main.o
clang -target arm64-apple-macosx15.0 -O2 -fobjc-arc -Wall -Werror -c Panel.m -o build/panel.o
swiftc -target arm64-apple-macosx15.0 -module-cache-path "$TMPDIR/spb-swift-cache" build/main.o build/panel.o build/SpotifyModule.o build/relay/capture.o -lc++ -framework AppKit -framework AVFoundation -framework CoreMedia -framework CoreAudio -o "$2"
