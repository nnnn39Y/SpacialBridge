#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p build
clang++ -DDEBUG=1 -std=c++17 -O2 -fobjc-arc tests/spotify.mm reference/SpatialRelay/AudioCaptureBridge.mm -framework CoreAudio -framework Foundation -o build/test-spotify
build/test-spotify
