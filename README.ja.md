<img src="assets/icon.png" width="96" alt="SpacialBridge">

# SpacialBridge

**v0.5.0 Beta** · macOS · Appleシリコン · [English](README.md)

MacOSデフォルト環境では通常ステレオ再生しかできない、VLCの映像やSpotifyの音楽などを、AirPodsで一緒に聴けるメニューバーアプリです。BlackHole 2chから受け取ったステレオ音声をAppleの再生APIに渡します。対応環境ではMacのAirPodsメニューから空間化の「固定」や「ヘッドトラッキング」を選べます。

<img src="assets/panel.png" width="460" alt="左右のメーター、SpotifyとVLCの出力元候補、Spotifyの接続操作を表示したパネル">

*実際のパネルに表示例用の値を入れて描画しています。*

## 基本の使い方

1. [BlackHole 2ch](https://github.com/ExistentialAudio/BlackHole)を別途インストールし、Macの出力先はAirPodsにします。
2. SpacialBridgeを開き、VLCの出力先だけをBlackHole 2chにします。Spotifyはパネル内の「接続」で取り込めます。
3. 小音量で再生し、左右のメーターとAirPodsメニューを確認します。赤いボタンでウィンドウを閉じても中継は続きます。

「出力元候補」は音声経路を示します。一時停止中でも名前が残る場合があります。2つの音源は同じステレオに混ざります。

## ソースからビルド

Appleシリコン搭載MacとXcodeを使用します。配布候補はアドホック署名で、Appleの公証は取得していません。

```sh
sh build-bridge.sh
sh tests/run.sh
sh tests/spotify.sh
open build/SpacialBridge.app
```

[初期設定](docs/SETUP.md) · [制限とプライバシー](docs/LIMITATIONS.md) · [リリースノート](RELEASE_NOTES.md) · [第三者の権利表記](THIRD_PARTY.md)

開発者 [@nnnn39y](https://github.com/nnnn39y) · [MIT](LICENSE)
