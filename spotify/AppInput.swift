import AppKit
import CoreAudio

// Calls from the panel run on the main thread. Tap creation and health checks
// run off the audio delivery queue. Stop invalidates outstanding completions.
@objc(SBAppInput) @objcMembers final class AppInput: NSObject, @unchecked Sendable {
    private let relay: AudioRelayCoordinator
    private let chrome: Bool
    private var retries = 0
    private var changes = 0
    init(chrome: Bool) {
        self.chrome = chrome
        relay = AudioRelayCoordinator(chrome: chrome)
        super.init()
    }
    private let audio = AudioHardwareClient()
    private let work = DispatchQueue(label: "local.spacialaudio.input.control")
    private(set) var connected = false
    private(set) var pending = false
    private(set) var hasSignal = false
    private(set) var status = NSLocalizedString("Not connected", comment:"")
    private(set) var details = ""
    private var checking = false
    private var token = 0

    func connect() { retries = 0; startInput() }
    private func startInput() {
        guard !pending && !connected else { return }
        if !chrome && !NSRunningApplication.runningApplications(withBundleIdentifier:"local.spacialaudio.spotifybridge").isEmpty {
            status = NSLocalizedString("Quit SpotifyBridge first.", comment:"")
            return
        }
        token += 1
        let id = token
        pending = true
        status = NSLocalizedString("Connecting…", comment:"")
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
                    self.status = NSLocalizedString("Connected  ·  Waiting", comment:"")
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
                if let failure {
                    if self.chrome && failure is InputChange {
                        self.changes += 1
                        if self.changes < 2 { return }
                        self.finish(nil)
                        if self.details.isEmpty { self.retry() }
                    } else { self.finish(failure) }
                    return
                }
                self.changes = 0
                self.hasSignal = m.peakLevel > 0.0001
                self.status = self.hasSignal ? NSLocalizedString("●  Signal", comment:"") : NSLocalizedString("Connected  ·  Waiting", comment:"")
                self.details = String(format:NSLocalizedString("Peak %.3f   •   Buffer %.0f ms   •   Drops %llu", comment:""),m.peakLevel,m.bufferedMilliseconds,m.droppedFrameCount)
            }
        }
    }
    private func retry() {
        guard retries < 4 else { status = NSLocalizedString("Retries stopped", comment:""); return }
        retries += 1
        pending = true
        status = NSLocalizedString("Looking for Chrome…", comment:"")
        let id = token
        DispatchQueue.main.asyncAfter(deadline: .now() + Double(retries * 2)) { [weak self] in
            guard let self, self.token == id else { return }
            self.pending = false
            self.startInput()
        }
    }
    private func finish(_ error:Error?) {
        token += 1
        checking = false
        changes = 0
        pending = false
        connected = false
        hasSignal = false
        let failure = work.sync { relay.stop() } ?? error
        details = failure?.localizedDescription ?? ""
        if chrome { details = details.replacingOccurrences(of:"Spotify",with:"Chrome") }
        if let e = failure as? RelayError, case .spotifyNotRunning = e {
            if chrome {
                details = NSLocalizedString("Waiting for Chrome audio", comment:"")
                status = NSLocalizedString("Play audio in Chrome", comment:"")
                if retries > 0 { retry() }
            } else { status = NSLocalizedString("Open Spotify", comment:"") }
        } else {
            status = failure == nil ? NSLocalizedString("Not connected", comment:"") : NSLocalizedString("Failed. Hover for details.", comment:"")
        }
    }
    func disconnect() { finish(nil) }
}
