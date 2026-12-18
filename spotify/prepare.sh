#!/bin/bash
set -eu
cd "$(dirname "$0")"
src=../reference/SpatialRelay
mkdir -p ../build/relay
cp "$src"/*.swift ../build/relay/
sed -i '' 's/outputDeviceUID: output.uid/outputDeviceUID: try hardware.bridgeUID()/' ../build/relay/AudioRelayCoordinator.swift
sed -i '' 's/renderer.allowedAudioSpatializationFormats = .monoAndStereo/renderer.allowedAudioSpatializationFormats = []/' ../build/relay/SampleBufferPlayer.swift
grep -Fq 'renderer.allowedAudioSpatializationFormats = []' ../build/relay/SampleBufferPlayer.swift
sed -i '' 's/private func readObjectIDs/func readObjectIDs/;s/private func readString/func readString/;s/private func readUInt32/func readUInt32/;s/Spatial Relay — Spotify/SpotifyBridge — Spotify/' ../build/relay/AudioHardwareClient.swift
grep -q 'outputDeviceUID: try hardware.bridgeUID()' ../build/relay/AudioRelayCoordinator.swift
clang++ -target arm64-apple-macosx15.0 -O2 -std=c++17 -fobjc-arc -c "$src/AudioCaptureBridge.mm" -o ../build/relay/capture.o
