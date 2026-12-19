# Known limitations / 既知の制限

- Spatialization and head tracking depend on the Mac, OS, device and playback state. The panel cannot confirm the listening mode. Check Control Center.
- 空間化と頭部追跡の利用可否はMac、OS、機器、再生状態によります。実際の設定はコントロールセンターで確認します。
- Direct targets the whole app. Other tabs, notifications and calls can be included. Some apps, protected content, helper processes and output routes may be unavailable. Detection alone does not start capture unless Auto is enabled.
- Directはアプリ全体を対象とし、別タブや通知、通話も含む場合があります。アプリ、保護されたコンテンツ、補助プロセス、出力先によっては接続できません。「Auto」を選ばない限り、検出だけで取り込みは始まりません。
- BlackHole combines inputs. External senders cannot be separated after mixing. Direct and BlackHole do not compensate for differences in latency. The buffer display estimates queued audio. It cannot measure lip sync. Glitches and rising queue depth during extended playback remain under investigation.
- BlackHoleで合成後の音はアプリごとに分離できません。経路間の遅延差は未補正です。バッファ表示は内部の再生待ち量で、映像とのずれは測れません。長時間再生時のバッファ増加や音切れは調査中です。
- An experimental startup order prepares the Direct renderer earlier on systems with an Apple M1 processor and 16 GiB of memory. No consistent latency reduction has been established. Other configurations use the normal order.
- M1・16GBの構成ではDirectのレンダラーを先に準備する試験的な処理を使います。安定した遅延短縮効果は未確認です。他の構成は通常の順序で開始します。
- Permission, sleep and device changes may require reconnection. A timeout cannot interrupt an outstanding macOS call. If cleanup fails, pause playback and quit the app. Extended stability across OS versions has not been verified.
- 権限変更、スリープ、機器変更後は再接続が必要になることがあります。タイムアウト後もOSの処理が戻るまで待つ場合があります。解放エラー時は音源を止めてアプリを終了します。各OSでの長時間安定性は未検証です。
- The distributed app processes live audio without writing audio recordings or diagnostic CSV files. EQ and appearance preferences are stored locally.
- 配布版は入力音声の録音ファイルや診断CSVを作成しません。EQや外観の設定はローカルに保存します。
