import AppKit
import AVFoundation

@objc(SBDirect) final class Direct: NSObject {
    @objc var chromeBlocked=false
    @objc var spotifyBlocked=false
    @objc var chromeActive:Bool { rows["com.google.chrome"]?.occupied == true }
    @objc var spotifyActive:Bool { rows["com.spotify.client"]?.occupied == true }
    @objc var count:Int { rows.values.filter{$0.relay != nil}.count }
    private var occupiedCount:Int {rows.values.filter{$0.occupied}.count}
    @objc var pendingCount:Int {occupiedCount-count}
    @objc var preview=false
    @objc var displayVisible=true
    @objc private(set) var failures=0
    var startTimeout:TimeInterval=20
    func reserved(_ key:String)->Bool {
        (chromeBlocked && key=="com.google.chrome") || (spotifyBlocked && key=="com.spotify.client")
    }
    static let known=["com.google.chrome":"Google Chrome","com.spotify.client":"Spotify","org.videolan.vlc":"VLC"]
    static func shouldStart(armed:Bool,active:Bool,occupied:Bool,locked:Bool,count:Int)->Bool {
        armed && active && !occupied && !locked && count<3
    }
    final class Row {
        let key:String
        let label:NSTextField
        let info=NSTextField(labelWithString:"")
        let control=NSButton()
        let auto=NSButton(checkboxWithTitle:NSLocalizedString("Auto", comment:""),target:nil,action:nil)
        var relay:AudioRelayCoordinator?
        var pending:AudioRelayCoordinator?
        var cancelled=false
        var occupied:Bool {relay != nil || pending != nil}
        var error:String?
        init(_ c:Candidate) {
            key=c.key
            label=NSTextField(labelWithString:c.name)
            label.font = .systemFont(ofSize:15,weight:.semibold)
            info.font = .monospacedDigitSystemFont(ofSize:12,weight:.regular)
            control.bezelStyle = .rounded
        }
        func stop(_ message:String?=nil) {
            if pending != nil {cancelled=true}
            error=message
            guard let current=relay else {return}
            relay=nil
            release(current)
        }
        var releasing=false
        var releaseFailed=false
        // Reserve both routes until HAL has actually released this tap.
        func release(_ current:AudioRelayCoordinator) {
            pending=current
            cancelled=true
            releasing=true
            DispatchQueue.global(qos:.userInitiated).async {
                let failed=current.stop() != nil
                DispatchQueue.main.async { [self] in
                    releasing=false
                    releaseFailed=failed
                    if failed {
                        auto.state = .off
                        error=NSLocalizedString("Cleanup failed. Quit the app.", comment:"")
                    } else {
                        pending=nil
                    }
                }
            }
        }
    }
    private(set) var latestScan:[String:Candidate]?
    let audio=AudioHardwareClient()
    var rows=[String:Row]()
    @objc let view=NSView(frame:NSMakeRect(0,0,460,362))
    let summary=NSTextField(labelWithString:"")
    let list=NSView()
    var busy: Bool {
#if MOCK_HAL
        return false
#else
        ["local.spacialaudio.unified","local.spacialaudio.direct","io.github.nnnn39y.SpacialBridge","local.spacialaudio.bridge","local.spacialaudio.spotifybridge"].contains {
            NSRunningApplication.runningApplications(withBundleIdentifier:$0).contains { $0.processIdentifier != ProcessInfo.processInfo.processIdentifier }
        }
        #endif
    }
    override init(){
        super.init()
        _ = StartupPolicy.prepareEarly
        summary.frame=NSMakeRect(32,310,396,24)
        summary.font = .systemFont(ofSize:14,weight:.semibold)
        let scroll=NSScrollView(frame:NSMakeRect(24,85,412,210))
        scroll.hasVerticalScroller=true
        scroll.autohidesScrollers=true
        scroll.drawsBackground=false
        scroll.documentView=list
        let note=NSTextField(wrappingLabelWithString:NSLocalizedString("Captures the entire app, including calls and other tabs. Pause playback before disconnecting.", comment:""))
        note.frame=NSMakeRect(28,11,406,44)
        note.font = .systemFont(ofSize:11)
        note.textColor = .secondaryLabelColor
        for v in [summary,scroll,note] as [NSView] { view.addSubview(v) }
    }
    @objc func shutdown(){for row in rows.values {row.auto.state = .off
        if let relay=row.relay ?? (row.releaseFailed ? row.pending : nil) {
            _=relay.stop()
        } else {row.cancelled=true}
    }}
    @objc func refresh(){
        latestScan=nil
        // No discovery consumers while hidden and neither armed nor occupied.
        if !preview && !displayVisible && !rows.values.contains(where: { $0.occupied || $0.auto.state == .on }) {
            return
        }
        let all: [String:Candidate]? = preview ? [:] : try? audio.scan()
        latestScan=all
        let locked = !preview && busy
        let eligible=(all ?? [:]).filter{$0.value.active && !$0.value.blocked}
        for key in Array(rows.keys) {
            guard let row=rows[key] else {continue}
            if row.pending != nil {
                if locked || reserved(key) || all?[key]?.blocked == true {row.cancelled=true}
                continue
            }
            if let r=row.relay {
                if !locked,let all,all[key]==nil {
                    row.stop()
                } else if locked || r.healthFailure(snapshot:all) != nil {
                    row.auto.state = .off
                    failures+=1
                    row.stop(NSLocalizedString("Stopped after a route change or conflict.", comment:""))
                }
            } else if eligible[key]==nil && row.error==nil && Self.known[key]==nil && row.auto.state == .off {
                for v in [row.label,row.info,row.control,row.auto] as [NSView] {v.removeFromSuperview()}
                rows[key]=nil
            }
        }
        var visible=eligible
        for (key,name) in Self.known where visible[key]==nil {visible[key]=Candidate(key:key,name:name,processes:[])}
        for (key,c) in visible where rows[key]==nil {
            let row=Row(c)
            rows[key]=row
            row.auto.toolTip=NSLocalizedString("Connect on playback for this session. Disconnect to turn off.", comment:"")
            row.control.target=self;row.control.action=#selector(toggle(_:))
            for v in [row.label,row.info,row.control,row.auto] as [NSView] {list.addSubview(v)}
        }
        for row in rows.values.filter({$0.auto.state == .on}).sorted(by:{$0.key<$1.key}) {
            if reserved(row.key) || locked || all == nil || all?[row.key]?.blocked == true {row.auto.state = .off}
            if Self.shouldStart(armed:row.auto.state == .on,active:eligible[row.key] != nil,occupied:row.occupied,locked:locked,count:occupiedCount) {
                connect(row)
            }
        }
        if !displayVisible && !preview {return}
        let samples=rows.compactMapValues { $0.relay?.metrics() }
        let connected=count
        summary.stringValue=locked ? NSLocalizedString("Quit the other relay app", comment:"") : all==nil ? NSLocalizedString("Check your Bluetooth output", comment:"") : rows.isEmpty ? NSLocalizedString("Listening for active apps", comment:"") : String(format:NSLocalizedString("Bluetooth  ·  Connected  %ld / 3", comment:""), connected)
        let h=CGFloat(max(210,rows.count*70))
        list.frame=NSMakeRect(0,0,394,h)
        for (i,row) in rows.values.sorted(by:{$0.key<$1.key}).enumerated() {
            let y=h-CGFloat(i+1)*70
            row.label.frame=NSMakeRect(10,y+36,178,23)
            row.auto.frame=NSMakeRect(203,y+36,65,24)
            row.auto.isEnabled = !reserved(row.key) && !locked && all != nil && all?[row.key]?.blocked != true
            row.info.frame=NSMakeRect(10,y+11,290,22)
            row.control.frame=NSMakeRect(290,y+19,103,36)
            row.control.isEnabled=row.occupied || (!reserved(row.key) && !locked && occupiedCount<3 && eligible[row.key] != nil)
            row.control.bezelColor = row.relay == nil ? .systemTeal : nil
            row.info.textColor = row.relay == nil ? .secondaryLabelColor : .labelColor
            row.control.title=row.relay==nil ? NSLocalizedString("Connect", comment:"") : NSLocalizedString("Disconnect", comment:"")
            if row.pending != nil {
                row.control.title=NSLocalizedString("Cancel", comment:"")
                row.control.isEnabled = !row.cancelled
                row.info.stringValue=row.releaseFailed ? NSLocalizedString("Cleanup failed. Quit the app.", comment:"") : row.releasing ? NSLocalizedString("Disconnecting…", comment:"") : row.cancelled ? NSLocalizedString("Canceling…", comment:"") : NSLocalizedString("Connecting… Check permissions.", comment:"")
            } else if let m=samples[row.key] {
                row.info.stringValue=String(format:NSLocalizedString("%@   ·   %.0f ms   ·   %llu drops", comment:""),m.peakLevel>0.0001 ? NSLocalizedString("Signal", comment:""):NSLocalizedString("Waiting", comment:""),m.bufferedMilliseconds,m.droppedFrameCount)
            } else {row.info.stringValue=reserved(row.key) ? NSLocalizedString("Via BlackHole", comment:"") : row.error ?? (all?[row.key]?.blocked == true ? NSLocalizedString("Select the default Bluetooth output.", comment:"") : eligible[row.key] != nil ? NSLocalizedString("Not connected", comment:"") : NSLocalizedString("Waiting for playback", comment:""))}
        }
    }
    @objc func toggle(_ sender:NSButton){
        guard let row=rows.values.first(where:{$0.control===sender}) else {return}
        if row.occupied {row.auto.state = .off;row.stop();refresh();return}
        connect(row)
        refresh()
    }
    func connect(_ row:Row){
        guard !row.occupied,!reserved(row.key),preview || !busy,occupiedCount<3 else {return}
        let relay=AudioRelayCoordinator(key:row.key)
        row.error=nil;row.pending=relay;row.cancelled=false
        DispatchQueue.main.asyncAfter(deadline:.now()+startTimeout){[weak self,weak row,weak relay] in
            guard let row,let relay,row.pending===relay,!row.cancelled else {return}
            row.cancelled=true; row.auto.state = .off
            self?.failures+=1
            row.error=NSLocalizedString("Connection timed out", comment:"")
        }
        DispatchQueue.global(qos:.userInitiated).async { [weak self,weak row,relay] in
            let success:Bool
            do {
                try relay.start { [weak row,weak relay] _ in
                    DispatchQueue.main.async { [weak row,weak relay] in
                        guard let row,let relay,row.relay===relay || row.pending===relay else {return}
                        row.auto.state = .off;row.stop(NSLocalizedString("Output error. Check your device.", comment:""))
                    }
                }
                success=true
            } catch {success=false}
            DispatchQueue.main.async { [weak self,weak row] in
                guard let self,let row,row.pending===relay else {
                    DispatchQueue.global().async { _=relay.stop() };return
                }
                if !success || row.cancelled || self.busy || self.reserved(row.key) {
                    if !success && !row.cancelled {
                        self.failures+=1;row.error=NSLocalizedString("Check capture access and output.", comment:"")
                    }
                    row.auto.state = .off
                    row.release(relay)
                } else {
                    row.pending=nil;row.relay=relay
                }
            }
        }
    }
}
enum InputChange: Error { case membership }
