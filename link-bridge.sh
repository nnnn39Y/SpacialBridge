#!/bin/bash
set -euo pipefail
export MACOSX_DEPLOYMENT_TARGET=15.0
for file in Shared Panel "$1"; do
 [[ "$file" == *.m ]] || file="$file.m"
 clang -target arm64-apple-macosx15.0 -I. -Ibuild -fmodules -fmodules-cache-path="$TMPDIR/spb-clang" -O2 -fobjc-arc -Wall -Werror -c "$file" -o "build/${file##*/}.o"
done
swiftc -target arm64-apple-macosx15.0 -module-cache-path "$TMPDIR/spb-swift-cache" build/{Integrated,capture}.o build/{Shared,Panel}.m.o "build/${1##*/}.o" -lc++ -framework AppKit -framework AVFoundation -framework CoreMedia -framework CoreAudio -o "$2"
