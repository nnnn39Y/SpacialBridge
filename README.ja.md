<img src="assets/icon.png" width="96" alt="SpacialBridge">

# SpacialBridge

**v0.6.0 Beta** · macOS · Appleシリコン · [English](README.md)

無料で使える[MITライセンス](LICENSE)のオープンソースアプリです。別途[BlackHole 2ch](https://github.com/ExistentialAudio/BlackHole)が必要です。

MacOSデフォルト環境では通常ステレオ再生しかできない、VLCの映像やSpotifyの音楽、Chromeの動画などを、AirPodsで一緒に聴けるメニューバーアプリです。BlackHole 2chから受け取ったステレオ音声をAppleの再生APIに渡します。対応環境ではMacのAirPodsメニューから空間化の「固定」や「ヘッドトラッキング」を選べます。

<img src="assets/panel.png" width="460" alt="左右のメーター、SpotifyとVLCの出力元候補、SpotifyとChromeの接続操作を表示したパネル">

*実際のパネルに表示例用の値を入れて描画しています。*

## 基本の使い方

1. [BlackHole 2ch](https://github.com/ExistentialAudio/BlackHole)を別途インストールし、Macの出力先はAirPodsにします。
2. SpacialBridgeを開き、VLCの出力先だけをBlackHole 2chにします。SpotifyとGoogle Chromeは、それぞれの行で「接続」を押します。
3. 小音量で再生し、左右のメーターとAirPodsメニューを確認します。赤いボタンでウィンドウを閉じても中継は続きます。

「出力元候補」は音声経路を示します。一時停止中でも名前が残る場合があります。複数の音源は同じステレオに混ざります。

## ChromeとEQ

Chromeの接続はアプリ全体が対象です。別タブの音声、通知、通話も含まれる場合があります。Macの既定出力を使い、ChromeからBlackHoleへ直接出力しないでください。切断や終了で直通音に戻るため、先に再生を一時停止してください。

右上の「EQ」を押し、「有効」にチェックを入れます。10バンド（31 Hz〜16 kHz、各±12 dB）の設定は全入力のミックスに適用され、次回も保持されます。「フラット」で全バンドを0 dBに戻せます。

## ダウンロードと初回起動

1. [v0.6.0 BetaのRelease](https://github.com/nnnn39Y/SpacialBridge/releases/tag/v0.6.0-beta)から、Assets内の `SpacialBridge-v0.6.0-beta-arm64.zip` と、同名の `.sha256` ファイルを同じフォルダにダウンロードします。Source codeのZIPとは別です。
2. ターミナルでそのフォルダに移動し、`shasum -a 256 -c SpacialBridge-v0.6.0-beta-arm64.zip.sha256` を実行します。`OK` を確認してからZIPを展開し、SpacialBridge.appをアプリケーションフォルダに移します。チェックサムの一致は破損検出の参考であり、配布元の本人確認ではありません。
3. アプリを開きます。このベータ版はアドホック署名で、Appleの公証を受けていないため、macOSが安全性や開発元を検証できず、起動を止めることがあります。信頼できる配布元からのファイルであると自分で確認できない場合は開かないでください。
4. 内容を信頼して開く場合は、起動を試みた後に「システム設定」→「プライバシーとセキュリティ」→「セキュリティ」で「このまま開く」を選び、表示される確認に従います。このボタンは起動を試みてから約1時間表示されます。詳しくは[Appleの案内](https://support.apple.com/ja-jp/102445)を参照してください。
5. 起動後は上記の「基本の使い方」に進みます。BlackHole入力のマイク許可、Spotify・Chrome接続時のシステムオーディオ録音許可が必要です。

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
