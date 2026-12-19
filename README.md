<img src="assets/icon.png" width="88" alt="SpacialBridge">

# SpacialBridge v0.7.0 Beta

Apple silicon (tested on M1–M5) · macOS 15 or later · [日本語](README.ja.md)

SpacialBridge is a Mac menu bar app that relays audio from selected apps to AirPods. On supported setups, select **Fixed** or **Head Tracked** under Spatialize Stereo in Control Center. The app interface is in English.

## Start with Direct

1. Find the v0.7.0 Beta app archive and checksum in [Releases](https://github.com/nnnn39Y/SpacialBridge/releases). Follow the [setup guide](docs/SETUP.md).
2. Set your Mac output to AirPods, turn down the volume and play something in the source app.
3. In Direct, click Connect next to that app. Allow system audio capture when prompted.
4. Check Spatialize Stereo in Control Center during playback. Pause the source before disconnecting or quitting to avoid a sudden volume change.

<img src="assets/direct.png" width="460" alt="Direct app selection">

Direct works without BlackHole and supports up to three apps. Auto lasts for this session only. Browser capture can include other tabs and calls.

## Combine two routes

With [BlackHole 2ch](https://github.com/ExistentialAudio/BlackHole) installed separately, click Start on the BlackHole page and allow input access. Send audio to BlackHole 2ch from an app such as VLC, or use the Spotify and Chrome controls on the page. Keep AirPods as your Mac output.

For example, watch a video in VLC using Direct while listening to music from Chrome through BlackHole. Changing pages keeps both routes running. Use only one route per source.

<img src="assets/blackhole.png" width="460" alt="BlackHole meters and controls">

## Sound and controls

The shared 10-band EQ and limiter process each Direct stream separately and the BlackHole mix as a whole. The −1 dBFS sample peak ceiling applies to each processed stream. It does not cap the combined system output or listening level.

<img src="assets/eq.png" width="460" alt="Shared equalizer and limiter">

Left-click the waveform icon to show or hide the panel. Right-click or Control-click for the menu and Quit. Closing the window also hides the panel. Images show idle previews.

[Setup and build](docs/SETUP.md) · [Limitations](docs/LIMITATIONS.md) · [Release notes](RELEASE_NOTES.md) · [MIT](LICENSE) · [Third-party notices](THIRD_PARTY.md)
