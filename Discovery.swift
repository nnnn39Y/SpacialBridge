import AppKit
import CoreAudio

struct Candidate {
    let key: String
    let name: String
    var processes: [AudioProcessInfo]
    var blocked = false
    var active: Bool { processes.contains { $0.isRunningOutput } }
}

enum Discovery {
    static func owner(_ bundle: String, outer: String?) -> String? {
        let key = (outer ?? bundle).lowercased()
        guard !key.isEmpty, !key.hasPrefix("local.spacialaudio."),
              !key.hasPrefix("io.github.nnnn39y.spacialbridge"),
              !["com.apple.systemuiserver","com.apple.controlcenter","com.apple.audio.coreaudiod","com.apple.finder","com.apple.notificationcenterui","com.apple.dock"].contains(key)
        else {return nil}
        for base in ["com.google.chrome","com.spotify.client"] {
            if key == base || key == base+".helper" || key.hasPrefix(base+".helper.") {return base}
        }
        return key
    }
    static func add(_ p:AudioProcessInfo, key:String, route:[UInt32], output:UInt32, to result:inout [String:Candidate]) {
        var c = result[key] ?? Candidate(key:key,name:p.applicationName,processes:[])
        if p.isRunningOutput && (output == 0 || Set(route) != [output]) { c.blocked = true }
        if !c.processes.contains(where:{$0.id == p.id}) { c.processes.append(p) }
        result[key] = c
    }
}

#if !DISCOVERY_TEST
extension AudioHardwareClient {
    func scan() throws -> [String:Candidate] {
        let sys = AudioObjectID(kAudioObjectSystemObject)
        let output = try readUInt32(sys,selector:kAudioHardwarePropertyDefaultOutputDevice)
        guard output != 0, try readUInt32(output,selector:kAudioDevicePropertyTransportType)==kAudioDeviceTransportTypeBluetooth else {throw RelayError.noOutputDevice}
        let ids = try readObjectIDs(sys,address:propertyAddress(kAudioHardwarePropertyProcessObjectList),operation:"App discovery")
        var result = [String:Candidate]()
        for id in Set(ids) where id != 0 {
            guard let pid = try? readPID(id), pid > 0, pid != ProcessInfo.processInfo.processIdentifier,
                  let active = try? readUInt32(id,selector:kAudioProcessPropertyIsRunningOutput) else {continue}
            let app = NSRunningApplication(processIdentifier:pid)
            let hal = (try? readString(id,selector:kAudioProcessPropertyBundleID)) ?? ""
            let path = app?.bundleURL?.path ?? ""
            guard !path.hasPrefix("/System/Library/") else {continue}
            let root = path.components(separatedBy:".app/").first.map {
                URL(fileURLWithPath:$0.hasSuffix(".app") ? $0 : $0+".app")
            }
            let outer = path.isEmpty ? nil : root.flatMap { Bundle(url:$0)?.bundleIdentifier }
            guard let key = Discovery.owner(hal.isEmpty ? app?.bundleIdentifier ?? "" : hal,outer:outer) else {continue}
            let known = ["com.google.chrome":"Google Chrome","com.spotify.client":"Spotify","org.videolan.vlc":"VLC"]
            guard let name = known[key] ?? (outer == nil ? nil : root?.deletingPathExtension().lastPathComponent) else {continue}
            let route = (try? readObjectIDs(id,address:propertyAddress(kAudioProcessPropertyDevices,scope:kAudioObjectPropertyScopeOutput),operation:"Output routes")) ?? []
            let p = AudioProcessInfo(id:id,pid:pid,bundleIdentifier:key,applicationName:name,isRunningOutput:active != 0)
            Discovery.add(p,key:key,route:route,output:output,to:&result)
        }
        return result
    }
    func selectedProcesses() throws -> [AudioProcessInfo] {
        guard let item = try scan()[selectedKey], !item.blocked else {return []}
        return item.processes.sorted { $0.id < $1.id }
    }
}
#endif
