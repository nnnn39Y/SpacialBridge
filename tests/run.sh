#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p build
clang -std=c11 -Wall -Werror tests/recovery.c -o build/test-recovery
build/test-recovery
test -f build/SpotifyModule.o || bash spotify/compile.sh
bash link-bridge.sh tests/relay.m build/test-relay
build/test-relay
