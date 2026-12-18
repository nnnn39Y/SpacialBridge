<img src="assets/icon.png" width="96" alt="SpacialBridge">

# SpacialBridge

**v0.5.0 Beta** · macOS · Apple silicon · [日本語](README.ja.md)

On macOS, apps like VLC and Spotify normally play audio in stereo by default. SpacialBridge is a menu bar app that lets you listen to a video in VLC and music from Spotify together through your AirPods. It routes stereo audio from BlackHole 2ch through Apple’s audio playback API. On supported setups, you can choose **Fixed** or **Head Tracked** under **Spatialize Stereo** in the AirPods menu on your Mac.

<img src="assets/panel.png" width="460" alt="SpacialBridge panel showing left and right meters, Spotify and VLC as possible sources, and Spotify connection controls">

*The panel above is rendered with sample data.*

## Quick start

1. Install [BlackHole 2ch](https://github.com/ExistentialAudio/BlackHole) separately and select your AirPods as your Mac’s audio output.
2. Open SpacialBridge. Set the audio output in VLC to BlackHole 2ch, leaving your Mac’s output set to AirPods. To include Spotify, click **接続** (Connect) in the panel.
3. Start playback at low volume. Check the left and right meters and the AirPods menu. Audio keeps playing when you close the panel with the red button.

**出力元候補** (Possible sources) lists apps based on their audio routes. An app may stay on the list while paused. Both sources are mixed into a single stereo stream.

## Build from source

You’ll need an Apple silicon Mac with Xcode installed. The beta build uses an ad hoc signature and has not been notarized by Apple.

```sh
sh build-bridge.sh
sh tests/run.sh
sh tests/spotify.sh
open build/SpacialBridge.app
```

[Setup guide](docs/SETUP.md) · [Limitations and privacy](docs/LIMITATIONS.md) · [Release notes](RELEASE_NOTES.md) · [Third-party notices](THIRD_PARTY.md)

Developed by [@nnnn39y](https://github.com/nnnn39y) · [MIT](LICENSE)
