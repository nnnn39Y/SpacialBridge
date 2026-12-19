# SpacialBridge v0.7.0 Beta

## 日本語

**BlackHoleをインストールしなくても、再生中のアプリを選んでAirPodsへ音を送れるようになりました。**

新しい「Direct」では、FirefoxやVLCなど、Macで音を出しているアプリを最大3つまで個別に接続できます。対応する環境では、コントロールセンターから「ステレオを空間化」の「固定」や「ヘッドトラッキング」を選べます。

従来のBlackHole 2ch経由の中継も引き続き使えます。たとえば、VLCの動画はDirect、Chromeの音楽はBlackHole経由で同時に楽しめます。

### 主な変更点

- アプリごとに接続・切断でき、起動中だけ有効な自動接続も選べます。
- DirectとBlackHoleに共通の10バンドEQとリミッターを搭載しました。
- メニューバーの波形アイコンを左クリックでパネルを表示・格納、右クリックでメニューを開けます。
- Directの接続・切断処理を見直し、待機中も画面を操作しやすくしました。

### ご利用前に

- Appleシリコン（M1〜M5で動作確認）
- macOS 15以降

アプリの表示は英語です。アドホック署名のベータ版で、Appleの公証は受けていません。

Directはアプリ全体の音を取り込むため、ブラウザの別タブや通話も含まれる場合があります。最初は小音量で試し、切断や終了の前に再生を一時停止してください。空間化の利用可否は再生環境によります。経路間の遅延差は未補正で、長時間再生時の安定性は検証中です。

## English

**Direct lets you send audio from selected apps to AirPods without installing BlackHole.** Connect up to three apps, including Firefox and VLC. On supported setups, select Fixed or Head Tracked under Spatialize Stereo in Control Center.

BlackHole 2ch remains available as an optional route. You can play video in VLC through Direct while listening to music from Chrome through BlackHole.

- Connect apps individually or enable automatic connection for the current session.
- Adjust a shared 10-band EQ and limiter.
- Left-click the menu bar waveform to show or hide the panel. Right-click for the menu.
- Direct connection and disconnection now run in the background to keep the panel responsive.

Requires Apple silicon (tested on M1–M5) and macOS 15 or later. English interface. This beta is ad hoc signed and has no Apple notarization. Direct can capture other tabs and calls within the selected app. Start at low volume and pause before disconnecting or quitting. Spatialization depends on your setup. Timing between routes is not synchronized. Long-session testing is ongoing.

## Downloads / ダウンロード

- `SpacialBridge-v0.7.0-beta-arm64.zip`
- `SpacialBridge-v0.7.0-beta-arm64.zip.sha256`

[Setup / 導入方法](https://github.com/nnnn39Y/SpacialBridge/blob/v0.7.0-beta/docs/SETUP.md) · [Limitations / 制限事項](https://github.com/nnnn39Y/SpacialBridge/blob/v0.7.0-beta/docs/LIMITATIONS.md)
