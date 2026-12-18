# Setup / 初期設定

## English

Use an Apple silicon Mac, compatible Bluetooth AirPods, and [BlackHole 2ch](https://github.com/ExistentialAudio/BlackHole). The build targets macOS 15 or later. Testing to date used macOS 27.3 and Xcode 27.2 on one Mac. Earlier systems are unverified.

1. Use the 2ch installer from BlackHole’s project. Quit older copies of SpacialBridge and the standalone SpotifyBridge. Keep the **Mac output on AirPods**. Start with the volume low.
2. Prefer building from the [source instructions](../README.md). For the beta ZIP, place the ZIP and its checksum file in the same folder, run the verification command below, then extract the ZIP and move the app to Applications. This is an ad hoc build. If macOS blocks it, build locally. No security settings need to be disabled.
3. Launch SpacialBridge. Allow microphone access for the BlackHole input. The panel should show **入力待ち** (waiting). If permissions are missing, check System Settings → Privacy & Security and relaunch.
4. In VLC, select Audio → Audio Device → BlackHole 2ch. In the Spotify desktop client, play locally on this Mac. Click **接続** (connect) in SpacialBridge. Allow system audio recording when prompted. **切断** (disconnect) restores Spotify’s direct path. Check the volume before switching.
5. Play one source at a time and check **信号あり** (signal). Then try both. The waveform menu reopens the panel. Open the AirPods controls and check the spatialization modes offered by macOS.
6. To stop, pause playback, disconnect Spotify, and select **SpacialBridgeを終了** in the waveform menu. Restore VLC to the system output. Remove the app from Applications if desired. BlackHole is installed separately.

## 日本語

Appleシリコン搭載Mac、対応するBluetooth接続のAirPods、[BlackHole 2ch](https://github.com/ExistentialAudio/BlackHole)を用意します。ビルド対象はmacOS 15以降。実機確認環境はmacOS 27.3、Xcode 27.2の1台です。

1. BlackHoleのプロジェクトから2ch版を導入します。旧SpacialBridgeと単体版SpotifyBridgeは終了します。**Macの出力先はAirPodsのまま**にして音量を下げます。
2. [ソースからのビルド](../README.ja.md)を推奨します。ZIPを使う場合はチェックサムファイルも同じフォルダに置き、下のコマンドで照合してから展開し、アプリケーションフォルダへ移します。アドホック署名のため起動がブロックされた場合は、セキュリティ設定を無効化せずにソースからビルドしてください。
3. SpacialBridgeを起動し、BlackHole入力用のマイク許可を出します。「入力待ち」になったら準備完了です。許可できなかった場合は「システム設定」→「プライバシーとセキュリティ」を確認して再起動します。
4. VLCは「オーディオ」→「オーディオデバイス」でBlackHole 2chを選びます。SpotifyはMacのデスクトップアプリでこのMacを再生先にし、SpacialBridgeの「接続」を押します。求められたらシステムオーディオ録音を許可します。「切断」するとSpotifyの通常出力に戻るので音量差に注意してください。
5. 片方ずつ再生して「信号あり」を確認し、必要なら同時に再生します。パネルは波形メニューから再表示できます。MacのAirPodsメニューで空間化の選択状態を確認します。
6. 終了時は再生を一時停止し、Spotifyを切断して波形メニューから「SpacialBridgeを終了」を選びます。VLCの出力先をシステム出力へ戻します。不要ならアプリを削除します。BlackHoleは別管理です。

## Verify / ZIP照合

```sh
shasum -a 256 -c SpacialBridge-v0.5.0-beta-arm64.zip.sha256
```

## Troubleshooting / 困ったとき

- **Only Spotify appears / VLCが表示されない** — Recheck VLC’s output after restarting it. VLCがシステム出力のときは直接再生されます。
- **Meters move but no audio / メーターが動くのに無音** — Lower volume, verify the AirPods route, stop and resume the bridge, then reconnect Spotify. 音量を下げ、AirPodsを確認して「停止」→「再開」後にSpotifyを再接続します。
- **Distortion / 歪み** — Lower each source’s volume before mixing. 合成前に各アプリ側で音量を下げます。
