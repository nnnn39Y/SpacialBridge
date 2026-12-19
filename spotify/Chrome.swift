import AppKit
import CoreAudio

enum InputChange: Error { case membership }

enum ChromePolicy {
    static func matches(_ bundle: String, path: String?) -> Bool {
        let b = bundle.lowercased()
        let stable = path?.contains("/Google Chrome.app/Contents/Frameworks/") == true
        if b.isEmpty { return stable }
        guard b == "com.google.chrome" || b == "com.google.chrome.helper" ||
                b.hasPrefix("com.google.chrome.helper.") else { return false }
        return path == nil || stable || path?.hasSuffix("/Google Chrome.app") == true
    }

    static func select(_ items: [AudioProcessInfo], output: AudioDeviceID,
                       routes: (AudioObjectID) throws -> [AudioDeviceID]) throws -> [AudioProcessInfo] {
        var seen = Set<AudioObjectID>()
        let group = items.filter { $0.id != 0 && seen.insert($0.id).inserted }
        for item in group where item.isRunningOutput {
            guard output != 0, Set(try routes(item.id)) == [output] else {
                throw RelayError.captureFailed("Chromeの出力先を既定のBluetoothに統一してください")
            }
        }
        return group.sorted { $0.id < $1.id }
    }
}

extension AudioHardwareClient {
    func chromeProcesses() throws -> [AudioProcessInfo] {
        let system = AudioObjectID(kAudioObjectSystemObject)
        let output = try readUInt32(system, selector: kAudioHardwarePropertyDefaultOutputDevice)
        guard try readUInt32(output, selector: kAudioDevicePropertyTransportType) == kAudioDeviceTransportTypeBluetooth
        else { throw RelayError.noOutputDevice }
        let ids = try readObjectIDs(system, address: propertyAddress(kAudioHardwarePropertyProcessObjectList), operation: "Chrome discovery")
        var items = [AudioProcessInfo]()
        for id in ids where id != 0 {
            let hal = (try? readString(id, selector: kAudioProcessPropertyBundleID)) ?? ""
            guard hal.isEmpty || ChromePolicy.matches(hal,path:nil),
                  let pid = try? readPID(id), pid > 0, pid != ProcessInfo.processInfo.processIdentifier else { continue }
            let app = NSRunningApplication(processIdentifier: pid)
            let bundle = hal.isEmpty ? app?.bundleIdentifier ?? "" : hal
            guard ChromePolicy.matches(bundle, path:app?.bundleURL?.path) else { continue }
            items.append(AudioProcessInfo(id:id,pid:pid,bundleIdentifier:bundle,applicationName:"Chrome",
                isRunningOutput:try readUInt32(id,selector:kAudioProcessPropertyIsRunningOutput) != 0))
        }
        return try ChromePolicy.select(items,output:output) { id in
            try readObjectIDs(id,address:propertyAddress(kAudioProcessPropertyDevices,scope:kAudioObjectPropertyScopeOutput),operation:"Chrome route")
        }
    }
}
