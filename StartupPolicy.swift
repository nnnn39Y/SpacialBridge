import Foundation
import Darwin

enum StartupPolicy {
    static func eligible(chip: String, memory: UInt64) -> Bool {
        chip == "Apple M1" && memory == 16 * 1024 * 1024 * 1024
    }

    static let prepareEarly: Bool = {
        var buffer = [CChar](repeating: 0, count: 128)
        var size = buffer.count
        guard sysctlbyname("machdep.cpu.brand_string", &buffer, &size, nil, 0) == 0,
              size > 1, size <= buffer.count, buffer[size-1] == 0 else { return false }
        return eligible(chip: String(cString: buffer), memory: ProcessInfo.processInfo.physicalMemory)
    }()
}
