#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
test -f build/Integrated.o || bash build-bridge.sh
clang -std=c11 -Wall -Werror tests/recovery.c -o build/test-recovery
build/test-recovery
bash link-bridge.sh tests/relay.m build/test-relay
build/test-relay
clang -O2 -I. -Wall -Werror tests/test_eq.c -o build/test-eq
build/test-eq
clang -O2 -I. -Wall -Werror tests/Test.m Shared.m -framework CoreMedia -framework CoreFoundation -o build/test-float
build/test-float
swiftc -D MOCK_HAL -module-cache-path "$TMPDIR/spb-swift-cache" StartupPolicy.swift Direct.swift tests/StallTest.swift -o build/stall-test
build/stall-test
swiftc -D DISCOVERY_TEST -module-cache-path "$TMPDIR/spb-swift-cache" Discovery.swift tests/DiscoveryTest.swift -o build/test-discovery
build/test-discovery
