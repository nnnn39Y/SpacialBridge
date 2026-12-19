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

## ダウンロードと初回起動

1. [v0.5.0 BetaのRelease](https://github.com/nnnn39Y/SpacialBridge/releases/tag/v0.5.0-beta)から、Assets内の `SpacialBridge-v0.5.0-beta-arm64.zip` と、同名の `.sha256` ファイルを同じフォルダにダウンロードします。Source codeのZIPとは別です。
2. ターミナルでそのフォルダに移動し、`shasum -a 256 -c SpacialBridge-v0.5.0-beta-arm64.zip.sha256` を実行します。`OK` を確認してからZIPを展開し、SpacialBridge.appをアプリケーションフォルダに移します。チェックサムの一致は破損検出の参考であり、配布元の本人確認ではありません。
3. アプリを開きます。このベータ版はアドホック署名で、Appleの公証を受けていないため、macOSが安全性や開発元を検証できず、起動を止めることがあります。信頼できる配布元からのファイルであると自分で確認できない場合は開かないでください。
4. 内容を信頼して開く場合は、起動を試みた後に「システム設定」→「プライバシーとセキュリティ」→「セキュリティ」で「このまま開く」を選び、表示される確認に従います。このボタンは起動を試みてから約1時間表示されます。詳しくは[Appleの案内](https://support.apple.com/ja-jp/102445)を参照してください。
5. 起動後は上記の「基本の使い方」に進みます。BlackHole入力のマイク許可、Spotify接続時のシステムオーディオ録音許可が必要です。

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
