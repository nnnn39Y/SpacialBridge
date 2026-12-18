# SpacialBridge v0.5.0 Beta

**Proposed tag** `v0.5.0-beta` · Apple silicon · Japanese interface · MIT · [@nnnn39y](https://github.com/nnnn39y)

One menu bar app now handles Spotify Desktop and BlackHole 2ch. The panel shows likely source apps, stereo peaks and a separate Spotify input status. The bridge can rebuild a stalled renderer. This beta uses stereo PCM and requires BlackHole 2ch and compatible Bluetooth headphones.

SpotifyとVLCを一つのパネルで扱えるベータ版です。出力元候補、左右の入力レベル、Spotifyの接続状態を表示し、再生の停滞時はレンダラーの再構築を試みます。BlackHole 2chは別途必要です。

- [Setup / 初期設定](docs/SETUP.md)
- [Limitations and privacy / 既知の問題とプライバシー](docs/LIMITATIONS.md)
- [Third-party notices](THIRD_PARTY.md)

The ARM64 ZIP is ad hoc signed, not notarized. Verify its SHA-256 before extracting. The local development build passed a simultaneous Spotify and VLC listening check on one Mac. The packaged beta still needs independent hardware testing.

配布候補はアドホック署名で、未公証です。展開前にSHA-256を照合してください。開発版の同時再生は1台で確認済みです。配布版の別端末での試験は未完了です。
