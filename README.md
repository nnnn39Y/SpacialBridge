<img src="assets/icon.png" width="96" alt="SpacialBridge">

# SpacialBridge

**v0.6.0 Beta** · macOS · Apple silicon · [日本語](README.ja.md)

Free and open source under the [MIT License](LICENSE). Requires [BlackHole 2ch](https://github.com/ExistentialAudio/BlackHole), installed separately.

On macOS, apps like VLC, Google Chrome and Spotify normally play audio in stereo by default. SpacialBridge is a menu bar app that lets you listen to a video in VLC and music from Spotify together through your AirPods. It routes stereo audio from BlackHole 2ch through Apple’s audio playback API. On supported setups, you can choose **Fixed** or **Head Tracked** under **Spatialize Stereo** in the AirPods menu on your Mac.

<img src="assets/panel.png" width="460" alt="SpacialBridge panel showing left and right meters, Spotify and VLC as possible sources, and Spotify and Chrome connection controls">

*The panel above is rendered with sample data.*

## Quick start

1. Install [BlackHole 2ch](https://github.com/ExistentialAudio/BlackHole) separately and select your AirPods as your Mac’s audio output.
2. Open SpacialBridge. Set the audio output in VLC to BlackHole 2ch, leaving your Mac’s output set to AirPods. For Spotify or Google Chrome, click **接続** (Connect) in the corresponding row.
3. Start playback at low volume. Check the left and right meters and the AirPods menu. Audio keeps playing when you close the panel with the red button.

**出力元候補** (Possible sources) lists apps based on their audio routes. An app may stay on the list while paused. All sources are mixed into a single stereo stream.

## Chrome and EQ

Chrome capture covers the entire app. Other tabs, notifications and calls may be included. Keep Chrome on the default Mac output. Avoid sending it directly to BlackHole. Pause playback before disconnecting or quitting because direct audio may resume at a different level.

Click **EQ** in the upper right and check **有効** (Enable). The ten bands (31 Hz–16 kHz, ±12 dB each) affect the combined mix. Settings persist across launches. Click **フラット** (Flat) to reset all bands to 0 dB.

## Download and first launch

1. From the [v0.6.0 Beta release](https://github.com/nnnn39Y/SpacialBridge/releases/tag/v0.6.0-beta), download `SpacialBridge-v0.6.0-beta-arm64.zip` and its `.sha256` file into the same folder. These are separate from the Source code ZIP.
2. In Terminal, navigate to that folder and run `shasum -a 256 -c SpacialBridge-v0.6.0-beta-arm64.zip.sha256`. After confirming `OK`, extract the ZIP and move SpacialBridge.app to Applications. A matching checksum helps detect corruption but does not authenticate the publisher.
3. Open the app. This beta is ad hoc signed and has not been notarized by Apple. macOS may block it because it cannot verify its developer or safety. Do not open it unless you trust its source and have verified the file.
4. If you trust the app and choose to open it, first attempt to launch it, then go to System Settings → Privacy & Security → Security, select **Open Anyway**, and follow the confirmation. The button is available for about an hour after the launch attempt. See [Apple’s instructions](https://support.apple.com/en-us/102445) for details.
5. Continue with Quick start above. Microphone access is required for BlackHole input, and system audio recording permission is requested when connecting Spotify or Chrome.

## Build from source

You’ll need an Apple silicon Mac with Xcode and Python 3 installed. The beta build uses an ad hoc signature and has not been notarized by Apple.

```sh
sh build-bridge.sh
sh tests/run.sh
sh tests/spotify.sh
open build/SpacialBridge.app
```

[Setup guide](docs/SETUP.md) · [Limitations and privacy](docs/LIMITATIONS.md) · [Release notes](RELEASE_NOTES.md) · [Third-party notices](THIRD_PARTY.md)

Developed by [@nnnn39y](https://github.com/nnnn39y) · [MIT](LICENSE)
