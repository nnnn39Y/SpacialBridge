from pathlib import Path
import sys
root=Path(sys.argv[1])
def patch(name,*pairs):
 p=root/name
 s=p.read_text()
 for a,b in pairs:
  if a not in s: raise ValueError(a)
  s=s.replace(a,b)
 p.write_text(s)
patch("AudioHardwareClient.swift",("private func read","func read"),("final class AudioHardwareClient {",'final class AudioHardwareClient {\n    var selectedKey = ""'),("Spatial Relay — Spotify","SpacialBridge"))
patch("AudioRelayCoordinator.swift",("    init() {",'''    private let viaBridge: Bool
    init(key: String, viaBridge: Bool = false) {
        hardware.selectedKey = key
        self.viaBridge = viaBridge'''),("hardware.spotifyProcesses()","hardware.selectedProcesses()"),("outputDeviceUID: output.uid",'''outputDeviceUID: viaBridge ? try hardware.bridgeUID() : output.uid,
                direct: !viaBridge'''))
patch("AppInput.swift",("AudioRelayCoordinator(chrome: chrome)",'AudioRelayCoordinator(key: chrome ? "com.google.chrome" : "com.spotify.client", viaBridge: true)'))
patch("SampleBufferPlayer.swift",("outputDeviceUID: String,","outputDeviceUID: String,\n        direct: Bool,"),("self.factory = try PCMSampleBufferFactory(sampleRate: sampleRate)",'''self.direct = direct
        self.factory = try PCMSampleBufferFactory(sampleRate: sampleRate, direct: direct)'''),("private let sampleRate: Double","private let direct: Bool\n    private let sampleRate: Double"),("renderer.allowedAudioSpatializationFormats = .monoAndStereo","renderer.allowedAudioSpatializationFormats = direct ? .monoAndStereo : []"),("    init(sampleRate: Double) throws {",'''    private let dsp: UnsafeMutableRawPointer?
    deinit { freeFilter(dsp) }
    init(sampleRate: Double, direct: Bool) throws {
        dsp = direct ? newFilter() : nil
        if direct && (dsp == nil || sampleRate < 32000) {throw RelayError.unsupportedTapFormat("EQ format")}'''),('        var sampleBuffer: CMSampleBuffer?', '''        if let dsp, !filterPCM(dsp, blockBuffer, Int(frameCount), Double(timescale)) {
            throw RelayError.captureFailed("EQ buffer")
        }
        var sampleBuffer: CMSampleBuffer?'''))
patch("AudioRelayCoordinator.swift",('return RelayError.captureFailed("Spotify replaced its audio process")','return InputChange.membership'),('return RelayError.captureFailed("Spotify moved playback to a new audio process")','return InputChange.membership'))

# Per-refresh process snapshot, shared across active routes.
patch("AudioRelayCoordinator.swift",
    ("func healthFailure() -> Error?", "func healthFailure(snapshot: [String:Candidate]? = nil) -> Error?"),
    ("healthFailureLocked()", "healthFailureLocked(snapshot: snapshot)"),
    ("func healthFailureLocked(snapshot: snapshot)", "func healthFailureLocked(snapshot: [String:Candidate]?)"),
    ("            let processes = try hardware.selectedProcesses()\n            let output = try hardware.defaultOutputDevice", """            let processes: [AudioProcessInfo]
            if let snapshot {
                let item = snapshot[hardware.selectedKey]
                processes = item?.blocked == false ? item!.processes : []
            } else {
                processes = try hardware.selectedProcesses()
            }
            let output = try hardware.defaultOutputDevice"""),
)
patch("AudioRelayCoordinator.swift",("        let processes = try hardware.selectedProcesses()\n        let output = try hardware.defaultOutputDevice", """        let processes = try hardware.selectedProcesses()
        guard viaBridge || processes.contains(where: { $0.isRunningOutput }) else {
            throw RelayError.captureFailed("Output is no longer active")
        }
        let output = try hardware.defaultOutputDevice"""))

# Consume only the current tick's discovery. nil retains a fresh health scan.
patch("AppInput.swift",
    ("func poll() {", """@objc(pollWithDirect:) func poll(direct: Direct) {
        let snapshot = direct.latestScan"""),
    ("relay.healthFailure()", "relay.healthFailure(snapshot: snapshot)"))
# At 44.1/48 kHz, two 4 ms ticks fit within both the 1024 frame
# dequeue limit and 40 ms prebuffer. Keep higher rates unchanged.
patch("SampleBufferPlayer.swift",
    ("repeating: .milliseconds(4)", "repeating: .milliseconds(sampleRate <= 48_000 ? 8 : 4)"))

# Direct startup: prepare only the renderer before starting capture. No PCM reads,
# observers, timer or pause timeout until capture has successfully started.
patch("SampleBufferPlayer.swift",
    ("    func start() {", "    func prepareRenderer() {"),
    ("            pauseTransitionStartTime = .now()\n\n            installRendererObservers()", """        }
    }

    func start() {
        prepareRenderer()
        performSync {
            guard timer == nil else { return }
            pauseTransitionStartTime = .now()
            installRendererObservers()"""))
patch("AudioRelayCoordinator.swift",
    ("            self.player = player", """            self.player = player
            if !viaBridge && StartupPolicy.prepareEarly {
                player.prepareRenderer()
            }"""))
