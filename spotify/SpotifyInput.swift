import AppKit
import CoreAudio

// Calls from the panel run on the main thread. Tap creation and health checks
// run off the audio delivery queue. Stop invalidates outstanding completions.
@objc(SBSpotifyInput) @objcMembers final class SpotifyInput: NSObject, @unchecked Sendable {
    private let relay = AudioRelayCoordinator()
    private let audio = AudioHardwareClient()
    private let work = DispatchQueue(label: "local.spacialaudio.spotify.control")
    private(set) var connected = false
    private(set) var pending = false
    private(set) var hasSignal = false
    private(set) var status = "未接続"
    private(set) var details = ""
    private var checking = false
    private var token = 0

    func connect() {
        guard !pending && !connected else { return }
        if !NSRunningApplication.runningApplications(withBundleIdentifier:"local.spacialaudio.spotifybridge").isEmpty {
            status = "旧SpotifyBridgeを終了してください"
            return
        }
        token += 1
        let id = token
        pending = true
        status = "接続中…"
        details = ""
        work.async { [self] in
            do {
                _ = try audio.bridgeUID()
                _ = try relay.start { [weak self] error in
                    DispatchQueue.main.async { [weak self] in
                        guard let self, self.token == id else {return}
                        self.finish(error)
                    }
                }
                DispatchQueue.main.async {
                    guard self.token == id else {return}
                    self.pending = false
                    self.connected = true
                    self.status = "接続済み  ·  入力待ち"
                }
            } catch {
                DispatchQueue.main.async { if self.token == id { self.finish(error) } }
            }
        }
    }
    func poll() {
        guard connected && !checking else {return}
        checking = true
        let id = token
        work.async { [self] in
            let failure = relay.healthFailure()
            let m = relay.metrics()
            DispatchQueue.main.async {
                guard self.token == id else {return}
                self.checking = false
                if let failure { self.finish(failure); return }
                self.hasSignal = m.peakLevel > 0.0001
                self.status = self.hasSignal ? "●  信号あり" : "接続済み  ·  入力待ち"
                self.details = String(format:"ピーク %.3f   •   バッファ %.0f ms   •   ドロップ %llu",m.peakLevel,m.bufferedMilliseconds,m.droppedFrameCount)
            }
        }
    }
    private func finish(_ error:Error?) {
        token += 1
        checking = false
        pending = false
        connected = false
        hasSignal = false
        let failure = work.sync { relay.stop() } ?? error
        details = failure?.localizedDescription ?? ""
        if let e = failure as? RelayError, case .spotifyNotRunning = e {
            status = "Spotifyを起動してください"
        } else {
            status = failure == nil ? "未接続" : "接続失敗  ·  詳細はカーソルを重ねて確認"
        }
    }
    func disconnect() { finish(nil) }
}
