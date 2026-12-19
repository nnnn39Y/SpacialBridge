import Foundation
@main struct Test {
 static func main() throws {
    if CommandLine.arguments.contains("--live") {
        let items = try AudioHardwareClient().chromeProcesses()
        print("Chrome objects", items.count, "running", items.filter(\.isRunningOutput).count)
        return
    }
    for b in ["com.google.Chrome","com.google.Chrome.helper","com.google.Chrome.helper.renderer"] {
        precondition(ChromePolicy.matches(b,path:nil))
    }
    for b in ["com.google.Chrome.beta","com.google.chrome.helperX","org.chromium.Chromium","com.apple.Safari","local.spacialaudio.bridge",""] {
        precondition(!ChromePolicy.matches(b,path:nil))
    }
    func item(_ id:UInt32,_ active:Bool) -> AudioProcessInfo {
        AudioProcessInfo(id:id,pid:1,bundleIdentifier:"com.google.Chrome",applicationName:"Chrome",isRunningOutput:active)
    }
    let items = [item(2,false),item(1,true),item(1,true)]
    let unique = try ChromePolicy.select(items,output:12){_ in [12]}
    precondition(unique.map(\.id)==[1,2])
    for route:[UInt32] in [[],[88],[12,88]] {
        precondition((try? ChromePolicy.select(items,output:12){_ in route}) == nil)
    }
    print("PASS Chrome identifiers, duplicate IDs, idle, mixed and unknown routes")
 }
}
