# Apply checked adaptations to isolated copies of the upstream relay.
from pathlib import Path
import sys
root = Path(sys.argv[1])
def adapt(name, edits):
    p=root/name
    s=p.read_text()
    for before, after in edits:
        if before not in s: raise RuntimeError(before)
        s=s.replace(before, after)
    p.write_text(s)

adapt("AudioHardwareClient.swift", [
    ("private func readPID","func readPID"),
    ("func spotifyProcesses()", """var chrome = false
    func inputProcesses() throws -> [AudioProcessInfo] {
        if chrome { return try chromeProcesses() }
        return try spotifyProcesses()
    }
    func spotifyProcesses()"""),
    ("var tapID = AudioObjectID(kAudioObjectUnknown)", """if chrome { description.name = "SpacialBridge — Chrome" }
        var tapID = AudioObjectID(kAudioObjectUnknown)""")
])
adapt("AudioRelayCoordinator.swift", [
    ("init() {\n        controlQueue.setSpecific","init(chrome: Bool = false) {\n        hardware.chrome = chrome\n        controlQueue.setSpecific"),
    ("hardware.spotifyProcesses()", "hardware.inputProcesses()"),
    ('return RelayError.captureFailed("Spotify replaced', 'if hardware.chrome { return InputChange.membership }\n                return RelayError.captureFailed("Spotify replaced'),
    ('return RelayError.captureFailed("Spotify moved', 'if hardware.chrome { return InputChange.membership }\n                return RelayError.captureFailed("Spotify moved')
])
