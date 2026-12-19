# Known issues and privacy / 既知の問題とプライバシー

## English

- The beta targets Apple silicon and macOS 15+. The development build was tested on one Mac running macOS 27.3. Other Macs, OS versions and headphones need testing. The packaged app uses its own identifier and may need fresh permission grants.
- The interface is Japanese. BlackHole 2ch is required. Chrome capture targets stable Google Chrome on the default Bluetooth output. Cubase remains untested. No independent 5.1/7.1 channels or Atmos objects are preserved. Head tracking depends on macOS, the output route and the headphones.
- Video sync and long sessions need validation. The buffer indicator is not a measurement of end-to-end latency. Zero reported drops does not guarantee audible output. A recovery can interrupt sound briefly. Reconnect manually after a device change or failed recovery.
- Two loud sources can clip. Lower their volume before mixing. The app cannot unmix the input or adjust the relative phase of the sources.
- The app requests microphone access for the BlackHole input. Anything sent to that virtual device can be heard. Optional Spotify and Chrome inputs require system audio permission. Chrome includes all tabs and may include calls. Disconnecting it restores direct sound, which can change the perceived level.
- The app reads local audio device and process information to display possible sources. It processes audio in memory and includes no network uploader or telemetry. This release does not write diagnostic CSV files. Do not share raw diagnostics or screenshots containing personal device names without checking them.
- For a bug report, include Mac chip, macOS version, app version, route, source apps and steps. Omit account information and private audio.

## 日本語

- 対象はAppleシリコン、macOS 15以降です。開発版の実機試験はmacOS 27.3の1台に限られます。別のMac・OS・イヤホンは未検証です。公開版の識別子は開発版と異なり、許可を再度求める場合があります。
- UIは日本語で、BlackHole 2chが必要です。Chromeの対象は既定Bluetooth出力の安定版Google Chrome、Cubaseは未検証です。ステレオ合成後は独立した5.1/7.1chやAtmosのオブジェクト情報を保持しません。ヘッドトラッキングの可否はmacOSと出力機器に依存します。
- 映像同期と長時間の安定性は検証中です。表示バッファ量は実際の遅延とは異なり、ドロップ0でも無音になる場合があります。自動復旧時に短い欠音が生じることがあります。出力変更・復旧失敗後は手動で再開してください。
- 同時再生で歪む場合は各アプリ側で音量を下げてください。合成済みの音声を分離したり、音源間の位相を個別調整したりする機能はありません。
- BlackHole入力用にマイク権限を使います。同じ仮想機器へ送った他の音も含まれます。SpotifyとChromeの接続にはシステムオーディオ権限を使います。Chromeは全タブが対象で通話を含む場合があります。切断時は直通に戻り、音量が変わる場合があります。
- 出力元候補の表示にローカルの機器・プロセス情報を使います。音声はメモリ内で処理し、外部送信やテレメトリー機能はありません。配布版では診断CSVを出力しません。スクリーンショットやログを共有する前に個人情報を確認してください。
- 不具合報告にはMacのチップ、OSとアプリのバージョン、音声経路、再現手順を記載し、アカウント情報や私的な音声は含めないでください。
