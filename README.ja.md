<img src="assets/icon.png" width="88" alt="SpacialBridge">

# SpacialBridge v0.7.0 Beta

[English](README.md)

- Appleシリコン（M1〜M5で動作確認）
- macOS 15以降・英語UI

SpacialBridgeは、Macで再生中のアプリの音をAirPodsへ中継するメニューバーアプリです。対応する環境では、macOSの「ステレオを空間化」で「固定」または「ヘッドトラッキング」を選べます。

## まずはDirectで試す

1. [リリース一覧](https://github.com/nnnn39Y/SpacialBridge/releases)でv0.7.0 Betaの配布ZIPとチェックサムを確認します。[導入手順](docs/SETUP.md)に沿ってアプリを開きます。
2. Macの出力をAirPodsにして音量を下げ、使いたいアプリで再生を始めます。
3. Direct画面でアプリの「Connect」を押します。macOSから求められたらシステムオーディオの録音を許可してください。
4. 再生中にコントロールセンターでAirPodsの空間オーディオ設定を確認します。切断・終了前は音量差を避けるため音源を一時停止します。

<img src="assets/direct.png" width="460" alt="Directでアプリごとに接続する画面">

DirectはBlackHoleをインストールせずに使えます。最大3アプリを個別に接続でき、「Auto」は今回の起動中だけ有効です。ブラウザでは他のタブや通話も対象になり得ます。

## BlackHoleと組み合わせる

別途[BlackHole 2ch](https://github.com/ExistentialAudio/BlackHole)を導入した場合は、BlackHole画面で「Start」を押し、入力を許可します。VLCなどの出力先にBlackHole 2chを指定するか、画面内のSpotify・Chromeの接続ボタンを使います。Macの出力先はAirPodsのままにします。

たとえば、VLCの動画はDirect、Chromeの音楽はBlackHole経由で同時に聴けます。ページを切り替えても中継は続きます。同じアプリを両経路へ送らないでください。

<img src="assets/blackhole.png" width="460" alt="BlackHoleのメーターと接続ボタン">

## 音質と操作

共通の10バンドEQとリミッターを搭載。Directは入力ごと、BlackHoleはミックス後に処理します。リミッターは各経路のサンプルピークを−1 dBFSに制限します。Mac全体の合計音量や耳元の音量には上限を設けません。

<img src="assets/eq.png" width="460" alt="共通EQとリミッター">

波形アイコンを左クリックで表示・格納、右クリックまたはControl＋クリックでメニューを開きます。赤い閉じるボタンでも格納できます。終了はメニューから選びます。画像は待機時の表示例です。

[設定とビルド](docs/SETUP.md) · [制限事項](docs/LIMITATIONS.md) · [変更点](RELEASE_NOTES.md) · [MIT](LICENSE) · [第三者ライセンス](THIRD_PARTY.md)
