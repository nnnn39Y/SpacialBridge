import Foundation
struct AudioProcessInfo {
    let id: UInt32
    let applicationName: String
    let isRunningOutput: Bool
}
@main struct Test {
    static func main() {
        let chrome = "com.google.chrome"
        precondition(Discovery.owner("com.google.Chrome.helper.renderer", outer:nil) == chrome)
        precondition(Discovery.owner("com.google.Chrome.helperX", outer:nil) != chrome)
        precondition(Discovery.owner("io.github.nnnn39y.SpacialBridge", outer:nil) == nil)
        precondition(Discovery.owner("", outer:nil) == nil)
        precondition(Discovery.owner("helper",outer:"org.mozilla.firefox") == "org.mozilla.firefox")
        var groups = [String:Candidate]()
        let p = AudioProcessInfo(id:4, applicationName:"Chrome", isRunningOutput:true)
        for _ in 0..<2 { Discovery.add(p,key:chrome,route:[8],output:8,to:&groups) }
        precondition(groups[chrome]?.processes.count == 1 && groups[chrome]?.blocked == false)
        Discovery.add(p,key:chrome,route:[8,9],output:8,to:&groups)
        precondition(groups[chrome]?.blocked == true)
        print("PASS discovery, grouping and route conflicts")
    }
}
