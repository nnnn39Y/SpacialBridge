import AppKit

// Compile with Direct.swift instead of the production HAL, without audio permissions.
struct Candidate {
 let key:String
 let name:String
 let processes:[Int]
 var active:Bool {true}
 var blocked:Bool {false}
}
struct RelayMetrics {let peakLevel=0.1;let captureMS=4.0;let clockDetail="1:42:500:1000";let rendererMS=731.0;let bufferedMilliseconds=735.0;let droppedFrameCount:UInt64=0}
final class AudioHardwareClient {
 var scans=0
 var candidates=[String:Candidate]()
 func scan() throws -> [String:Candidate] { scans+=1; return candidates }
}
final class AudioRelayCoordinator: @unchecked Sendable {
 static let stopGate=DispatchSemaphore(value:0)
 static var deny=false
 static var failStop=false
 static let gate=DispatchSemaphore(value:0)
 static let finished=DispatchSemaphore(value:0)
 init(key:String){}
 func start(onFailure:@escaping @Sendable (Error)->Void)throws {
  precondition(!Thread.isMainThread)
  if Self.deny {throw InputChange.membership}
  _=Self.gate.wait(timeout:.now()+4)
 }
 func stop()->Error?{precondition(!Thread.isMainThread)
  Self.finished.signal()
  precondition(Self.stopGate.wait(timeout:.now()+5) == .success)
  return Self.failStop ? InputChange.membership : nil}
 func healthFailure(snapshot:[String:Candidate]?)->Error?{nil}
 func metrics()->RelayMetrics { RelayMetrics() }
}
@main struct StallTest {
 static func main(){
  let gib:UInt64=1<<30
  precondition(StartupPolicy.eligible(chip:"Apple M1",memory:16*gib))
  precondition(!StartupPolicy.eligible(chip:"Apple M1 Pro",memory:16*gib))
  precondition(!StartupPolicy.eligible(chip:"Apple M1",memory:8*gib))
  precondition(!StartupPolicy.eligible(chip:"",memory:16*gib))
  print("early renderer policy", StartupPolicy.prepareEarly)
  _=NSApplication.shared
  let d=Direct()
  d.displayVisible=false
  d.refresh()
  precondition(d.audio.scans==0)
  d.displayVisible=true
  d.refresh()
  precondition(d.audio.scans==1)
  d.displayVisible=false
  d.rows["com.spotify.client"]!.auto.state = .on
  d.refresh()
  precondition(d.audio.scans==2)
  d.rows["com.spotify.client"]!.auto.state = .off
  d.displayVisible=true
  d.preview=true
  d.refresh()
  let row=d.rows["com.spotify.client"]!
  d.connect(row)
  precondition(d.pendingCount==1)
  let original=row.pending
  d.connect(row)
  precondition(original===row.pending)
  let until=Date().addingTimeInterval(1)
  var ticks=0
  while Date()<until {
   d.refresh(); ticks+=1
   RunLoop.main.run(until:Date().addingTimeInterval(0.05))
  }
  precondition(ticks>=5 && row.pending===original)
  d.toggle(row.control)
  precondition(row.cancelled)
  typealias Mock=AudioRelayCoordinator
  func waitFor(_ ready:()->Bool){
   let end=Date().addingTimeInterval(3)
   while !ready() && Date()<end { RunLoop.main.run(until:Date().addingTimeInterval(0.01)) }
   precondition(ready())
  }
  func finishStop(){
   waitFor {row.releasing}
   precondition(d.spotifyActive && d.pendingCount==1)
   d.connect(row)
   precondition(row.releasing)
   Mock.stopGate.signal()
   waitFor {!row.releasing}
  }
  Mock.gate.signal()
  finishStop()
  RunLoop.main.run(until:Date().addingTimeInterval(1))
  precondition(AudioRelayCoordinator.finished.wait(timeout:.now()+1) == .success)
  precondition(d.pendingCount==0 && d.count==0)
  Mock.deny=true
  d.connect(row)
  finishStop()
  precondition(d.failures==1 && !d.spotifyActive)
  Mock.deny=false
  d.startTimeout=0.1
  d.connect(row)
  waitFor {row.cancelled}
  precondition(d.failures==2 && d.spotifyActive)
  Mock.gate.signal()
  finishStop()
  d.startTimeout=20
  d.audio.candidates[row.key]=Candidate(key:row.key,name:"Spotify",processes:[1])
  d.preview=false
  func reconnect(){
   Mock.gate.signal()
   d.connect(row)
   waitFor {d.count==1}
   d.refresh()
   precondition(row.relay != nil)
   d.toggle(row.control)
   precondition(d.count==0 && d.spotifyActive)
   d.refresh()
   finishStop()
  }
  reconnect()
  precondition(!d.spotifyActive)
  Mock.failStop=true
  reconnect()
  precondition(d.spotifyActive && row.releaseFailed)
  print("PASS main ticks",ticks,"cancel, denial, timeout, reconnect, stalled stop, release failure")
 }
}
