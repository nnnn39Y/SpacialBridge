import AppKit
import CoreAudio

extension AudioHardwareClient {
    func bridgeUID() throws -> String {
        let system = AudioObjectID(kAudioObjectSystemObject)
        let devices = try readObjectIDs(system, address: propertyAddress(kAudioHardwarePropertyDevices), operation: "Outputs")
        guard let bh = devices.first(where: { (try? readString($0, selector:kAudioObjectPropertyName)) == "BlackHole 2ch" }),
              try readUInt32(bh, selector:kAudioDevicePropertyTransportType) == kAudioDeviceTransportTypeVirtual,
              try readUInt32(system, selector:kAudioHardwarePropertyDefaultOutputDevice) != bh else {
            throw RelayError.captureFailed(NSLocalizedString("Check BlackHole 2ch and the default output.", comment:""))
        }
        let apps = try readObjectIDs(system,address:propertyAddress(kAudioHardwarePropertyProcessObjectList),operation:"Bridge")
        let ready = apps.contains { id in
            guard (try? readString(id,selector:kAudioProcessPropertyBundleID)) == "io.github.nnnn39y.SpacialBridge",
                  (try? readUInt32(id,selector:kAudioProcessPropertyIsRunningInput)) == 1 else {return false}
            return (try? readObjectIDs(id,address:propertyAddress(kAudioProcessPropertyDevices,scope:kAudioObjectPropertyScopeInput),operation:"Input"))?.contains(bh) == true
        }
        guard ready else { throw RelayError.captureFailed(NSLocalizedString("Start the BlackHole relay first.", comment:"")) }
        let uid = try readString(bh,selector:kAudioDevicePropertyDeviceUID)
        guard !uid.isEmpty else {throw RelayError.noOutputDevice}
        return uid
    }
}
