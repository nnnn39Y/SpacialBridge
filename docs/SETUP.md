# Setup / 導入とビルド

## Install / インストール

Requires Apple silicon and macOS 15 or later. Development builds were tested on M1–M5 processors. Download both files from the same release. In Terminal, run the following command in the download folder. Proceed only if the checksum matches and you trust the source. The checksum detects changes to the archive and cannot authenticate its publisher.

Appleシリコン（M1〜M5で動作確認）とmacOS 15以降が必要です。同じリリースの次の2ファイルを同じフォルダに保存し、そのフォルダで下記を実行します。チェックサムは破損の確認に使います。配布元の本人確認には使えません。

- `SpacialBridge-v0.7.0-beta-arm64.zip`
- `SpacialBridge-v0.7.0-beta-arm64.zip.sha256`

```sh
shasum -a 256 -c SpacialBridge-v0.7.0-beta-arm64.zip.sha256
```

After an OK result, pause playback and quit other copies of SpacialBridge. Keep your previous app for rollback. Unzip and move SpacialBridge.app to Applications. This beta is ad hoc signed and has no Apple notarization. macOS may block it. See [Apple’s instructions](https://support.apple.com/en-us/102445). You can also build from the sources below.

OKを確認後、再生を一時停止し、旧版と開発版を終了します。旧アプリを退避し、ZIPを展開してSpacialBridge.appをアプリケーションフォルダに移してください。アドホック署名のみでAppleの公証は受けていません。macOSが起動を制限する場合は[Appleの説明](https://support.apple.com/ja-jp/102445)を確認してください。ソースからもビルドできます。

## Audio / 音声設定

- Direct needs system audio capture access. Play audio into the default Bluetooth output to make Connect available. Check behind other windows for permission prompts. If a connection times out, wait for cleanup before retrying.
- Directではシステムオーディオ録音の許可が必要です。既定のBluetooth出力で再生すると接続可能になります。許可画面が背面に出ることがあります。タイムアウト後は解放を待ってください。
- For BlackHole, install [BlackHole 2ch](https://github.com/ExistentialAudio/BlackHole) separately. Keep the Mac output on AirPods. Allow microphone access to read the virtual input. The relay uses 44.1 kHz stereo. Check the source output and Audio MIDI Setup if silent. Restore custom source outputs after use.
- BlackHoleを使う場合は2ch版を別途導入し、Macの出力はAirPodsにします。仮想入力を読むためマイクの許可が必要です。中継は44.1kHzステレオです。無音時は送信側の出力とAudio MIDI設定を確認します。終了後はアプリ側で指定した出力先を元に戻してください。
- Pause the source before switching routes, changing devices or quitting. If audio stops after a device change, select AirPods again and reconnect.
- 経路や機器の変更、終了の前に音源を一時停止してください。機器変更で中継が止まったらAirPodsを選び直して再接続します。

## Build / ビルド

Apple silicon, Xcode with the macOS SDK, Swift, Clang and Python 3. Run at the repository root in a fresh working copy. The package script runs simulated tests, verifies the app and checks the extracted ZIP. It does not publish anything.

Appleシリコン環境でmacOS SDKを含むXcode、Swift、Clang、Python 3を用意します。新しい作業コピーのルートで実行してください。

```sh
bash scripts/package.sh
```

Output / 出力先　`build/SpacialBridge.app` and `dist/`. For the app alone / アプリのみのビルドは `bash build-bridge.sh`。
