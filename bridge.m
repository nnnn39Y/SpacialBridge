#import <Cocoa/Cocoa.h>
#import <AVFoundation/AVFoundation.h>
#import <CoreAudio/CoreAudio.h>
static UInt32 prop(AudioObjectID d,UInt32 key){
 AudioObjectPropertyAddress a={key,kAudioObjectPropertyScopeGlobal,0};
 UInt32 v=0,z=4;
 return AudioObjectGetPropertyData(d,&a,0,NULL,&z,&v)?0:v;
}
static NSString *strprop(AudioObjectID d,UInt32 key){
 AudioObjectPropertyAddress a={key,kAudioObjectPropertyScopeGlobal,0};
 CFStringRef s=NULL;UInt32 z=sizeof s;
 if(AudioObjectGetPropertyData(d,&a,0,NULL,&z,&s))return nil;
 return CFBridgingRelease(s);
}
static UInt32 bh(void){
 AudioObjectPropertyAddress a={kAudioHardwarePropertyDevices,kAudioObjectPropertyScopeGlobal,0};
 AudioDeviceID ids[256];UInt32 z=sizeof ids;
 if(!AudioObjectGetPropertyData(1,&a,0,NULL,&z,ids))
 for(int i=0;i<z/4;i++)if([strprop(ids[i],kAudioObjectPropertyName)isEqual:@"BlackHole 2ch"])return ids[i];
 return 0;
}
#import "Senders.h"
#import "Recovery.h"
#import "Panel.h"
#import "Integrated.h"
#import "Shared.h"

#import "EQView.h"
@interface Bridge:NSObject<NSApplicationDelegate,NSWindowDelegate,AVCaptureAudioDataOutputSampleBufferDelegate>{

 SBDirect *direct;
 NSSegmentedControl *pages;
 NSArray<NSView*> *bhViews;
 NSTimer *directTimer;
 EQView *eq;
 SBAppInput *spotify,*chrome;
 NSButton *chromeButton;
 NSTextField *chromeState;
 NSMenuItem *chromeControl;
 NSButton *spotifyButton;
 NSTextField *spotifyState;
 NSMenuItem *spotifyControl,*sourcesMenu;
 NSWindow *w; NSTextField *label,*senders; NSInteger nextScan;
 AVCaptureSession *session;
 AVSampleBufferAudioRenderer *r;
 AVSampleBufferRenderSynchronizer *clockSync;
 AudioDeviceID dest;
 NSInteger frames,active,drops;
 SignalPanel *panel; float levels[2]; NSUInteger generation;
 AVCaptureAudioDataOutput *source;
 NSInteger seconds;
 NSNumber *start;

 NSStatusItem *item; NSMenu *statusMenu;
 NSMenuItem *summary,*detail,*control;
 BOOL drawing;
 NSInteger previousFrames,segmentFrames,report,oldDrops;
 SBRecovery recovery;
 double previousClock,baseLead;
 BOOL inputSeen,configurationChanged,atLimit;
 NSString *outputUID;
 NSTimer *timer; BOOL stopped, demo; NSButton *button; NSInteger lastActive;
}
@end
@implementation Bridge
#import "Resident.h"
-(void)show:(NSString*)s{
 if([label.stringValue isEqual:s])return;
 label.stringValue=s;label.toolTip=s;
 summary.title=s;item.button.toolTip=s;
 control.title=stopped?NSLocalizedString(@"Start BlackHole", nil):NSLocalizedString(@"Stop BlackHole", nil);
 item.button.appearsDisabled=stopped;
}
-(BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication*)a{return NO;}
-(void)applicationDidFinishLaunching:(NSNotification*)n{
 w=[[NSWindow alloc]initWithContentRect:NSMakeRect(0,0,460,423) styleMask:NSWindowStyleMaskTitled|NSWindowStyleMaskClosable|NSWindowStyleMaskMiniaturizable backing:NSBackingStoreBuffered defer:NO];
 spotify=[[SBAppInput alloc]initWithChrome:NO];
 chrome=[[SBAppInput alloc]initWithChrome:YES];
 direct=[SBDirect new];
 [self setupMenu];w.delegate=self;
 w.releasedWhenClosed=NO;w.title=@"SpacialBridge 0.7.0 Beta";
 w.appearance=[NSAppearance appearanceNamed:NSAppearanceNameDarkAqua];
 panel=[[SignalPanel alloc]initWithFrame:w.contentView.bounds];w.contentView=panel;[panel installSkin];
 senders=[NSTextField labelWithString:NSLocalizedString(@"Relay stopped", nil)];
 senders.frame=NSMakeRect(118,253,313,22);
 senders.lineBreakMode=NSLineBreakByTruncatingTail;
 senders.font=[NSFont systemFontOfSize:12 weight:NSFontWeightSemibold];
 senders.textColor=NSColor.labelColor;
 [panel addSubview:senders];
 senders.toolTip=NSLocalizedString(@"Possible BlackHole sources, including paused apps.", nil);
 spotifyState=[NSTextField labelWithString:@""];
 spotifyState.frame=NSMakeRect(107,301,201,22);
 spotifyState.font=[NSFont systemFontOfSize:12 weight:NSFontWeightMedium];
 spotifyState.lineBreakMode=NSLineBreakByTruncatingTail;
 [panel addSubview:spotifyState];
 chromeControl=[[NSMenuItem alloc]initWithTitle:NSLocalizedString(@"BlackHole · Chrome · Connect", nil) action:@selector(toggleChrome) keyEquivalent:@""];
 chromeControl.target=self;
 [statusMenu insertItem:chromeControl atIndex:[statusMenu indexOfItem:spotifyControl]+1];
 NSTextField *name=[NSTextField labelWithString:@"Chrome"];
 name.frame=NSMakeRect(35,330,70,22);name.font=[NSFont systemFontOfSize:14 weight:NSFontWeightSemibold];
 name.textColor=NSColor.systemTealColor;[panel addSubview:name];
 chromeState=[NSTextField labelWithString:@""];
 chromeState.frame=NSMakeRect(107,331,201,22);chromeState.font=spotifyState.font;
 chromeState.lineBreakMode=NSLineBreakByTruncatingTail;[panel addSubview:chromeState];
 chromeButton=[NSButton buttonWithTitle:NSLocalizedString(@"Connect", nil) target:self action:@selector(toggleChrome)];
 chromeButton.frame=NSMakeRect(315,324,110,34);chromeButton.bezelColor=NSColor.systemTealColor;
 chromeButton.toolTip=NSLocalizedString(@"All Chrome tabs and calls. Pause before disconnecting.", nil);
 [panel addSubview:chromeButton];
 spotifyButton=[NSButton buttonWithTitle:NSLocalizedString(@"Connect", nil) target:self action:@selector(toggleSpotify)];
 spotifyButton.frame=NSMakeRect(315,294,110,34);spotifyButton.bezelColor=NSColor.systemGreenColor;
 [panel addSubview:spotifyButton];
 [self updateSpotify];
 label=[NSTextField labelWithString:@""];label.frame=NSMakeRect(22,211,416,37);
 label.font=[NSFont systemFontOfSize:12 weight:NSFontWeightMedium];label.textColor=NSColor.labelColor;label.maximumNumberOfLines=2;
 label.lineBreakMode=NSLineBreakByTruncatingTail;[panel addSubview:label];
 demo=[NSProcessInfo.processInfo.arguments containsObject:@"--demo"];
 NSButton *b=button=[NSButton buttonWithTitle:NSLocalizedString(@"Stop", nil) target:self action:@selector(toggle)];
 b.frame=NSMakeRect(322,374,118,36);b.keyEquivalent=@"\033";b.bezelColor=NSColor.systemTealColor;[panel addSubview:b];
 NSButton *skin=(NSButton *)panel.subviews.firstObject;
 skin.frame=NSMakeRect(427,14,30,34);
 NSMutableArray *controls=panel.subviews.mutableCopy;
 [controls removeObject:skin];bhViews=controls;
 pages=[NSSegmentedControl segmentedControlWithLabels:@[@"Direct",@"BlackHole"] trackingMode:NSSegmentSwitchTrackingSelectOne target:self action:@selector(changePage:)];
 pages.frame=NSMakeRect(202,15,183,32);pages.selectedSegment=0;
 [panel addSubview:pages];
 direct.view.frame=NSMakeRect(0,61,460,362);[panel addSubview:direct.view];
 NSButton *entry=[NSButton buttonWithTitle:@"EQ" target:self action:@selector(toggleEQ:)];
 entry.bordered=NO;entry.font=[NSFont boldSystemFontOfSize:11];
 entry.frame=NSMakeRect(391,14,36,34);[panel addSubview:entry];
 eq=[[EQView alloc]initWithFrame:panel.bounds];[eq install:entry];eq.hidden=YES;
 [panel addSubview:eq];
 stopped=YES;button.title=NSLocalizedString(@"Start", nil);
#ifdef PANEL_PREVIEW
 direct.preview=YES;
#endif
 [self show:NSLocalizedString(@"BlackHole stopped", nil)];[self changePage:nil];[self pollDirect];
 if(!direct.preview)directTimer=[NSTimer scheduledTimerWithTimeInterval:1 target:self selector:@selector(pollDirect) userInfo:nil repeats:YES];
 [w center];[w makeKeyAndOrderFront:nil];[NSApp activateIgnoringOtherApps:YES];
}
-(void)pollDirect{
 direct.displayVisible=drawing&&panel.direct&&eq.hidden;
 direct.chromeBlocked=chrome.pending||chrome.connected;
 direct.spotifyBlocked=spotify.pending||spotify.connected;
 [direct refresh];
 if(!stopped){[chrome pollWithDirect:direct];[spotify pollWithDirect:direct];}
 [self updateSpotify];
 summary.title=[NSString stringWithFormat:@"Direct %ld/3   ·   BlackHole %@",(long)direct.count,session.running?@"ON":@"OFF"];
 item.button.appearsDisabled=stopped&&!direct.count;

}
-(void)changePage:(id)sender{
 panel.direct=pages.selectedSegment==0;
 for(NSView *v in bhViews)v.hidden=panel.direct;
 direct.view.hidden=!panel.direct;
 panel.needsDisplay=YES;
}
-(void)toggleEQ:(id)sender{
 BOOL show=eq.hidden;
 for(NSView *v in panel.subviews)if(v!=eq)v.hidden=show;
 eq.hidden=!show;
 if(!show)[self changePage:nil];
 [w makeFirstResponder:nil];
}
-(void)toggleChrome{
 if(!session.running||stopped||demo)return;
 if(direct.chromeActive)return;
 if(chrome.connected||chrome.pending)[chrome disconnect];else [chrome connect];
 nextScan=0;[self updateSpotify];
}
-(void)updateSpotify{
 direct.chromeBlocked=chrome.pending||chrome.connected;
 direct.spotifyBlocked=spotify.pending||spotify.connected;
 chromeButton.enabled=chromeControl.enabled=!direct.chromeActive&&session.running&&!stopped&&!demo;
 chromeButton.title=chrome.pending?NSLocalizedString(@"Cancel", nil):chrome.connected?NSLocalizedString(@"Disconnect", nil):NSLocalizedString(@"Connect", nil);
 if(chromeControl)chromeControl.title=[NSLocalizedString(@"BlackHole · Chrome · ", nil) stringByAppendingString:chromeButton.title];
 chromeState.stringValue=direct.chromeActive?NSLocalizedString(@"Via Direct", nil):chrome.status;
 chromeState.toolTip=chrome.details;
 if(!spotify)return;
 BOOL on=spotify.connected;
 BOOL available=!direct.spotifyActive&&session.running&&!stopped&&!demo&&!spotify.pending;
 spotifyButton.enabled=available;
 spotifyButton.title=on?NSLocalizedString(@"Disconnect", nil):NSLocalizedString(@"Connect", nil);
 spotifyControl.title=on?NSLocalizedString(@"BlackHole · Spotify · Disconnect", nil):NSLocalizedString(@"BlackHole · Spotify · Connect", nil);
 spotifyControl.enabled=available;
 spotifyState.stringValue=direct.spotifyActive?NSLocalizedString(@"Via Direct", nil):spotify.status;spotifyState.toolTip=spotify.details;
}
-(void)toggleSpotify{
 if(!session.running||stopped||demo||spotify.pending)return;
 if(direct.spotifyActive)return;
 if(spotify.connected)[spotify disconnect];else [spotify connect];
 nextScan=0;
 [self updateSpotify];
}
-(void)toggle{
 if(stopped)[self begin];else [self stop];
}
-(void)begin{
 if(!bh()){[self show:NSLocalizedString(@"BlackHole 2ch not found", nil)];return;}
 nextScan=0;senders.stringValue=NSLocalizedString(@"Checking…", nil);stopped=NO;button.title=NSLocalizedString(@"Stop", nil);
 frames=active=drops=lastActive=0;levels[0]=levels[1]=0;seconds=previousFrames=report=0;recovery=(SBRecovery){0};inputSeen=atLimit=NO;detail.title=@"BlackHole 2ch";
 NSUInteger token=++generation;
 panel.elapsed=nil;panel.loss=nil;panel.route=nil;panel.needsDisplay=YES;
 [self show:NSLocalizedString(@"Checking BlackHole input access…", nil)];
 [AVCaptureDevice requestAccessForMediaType:AVMediaTypeAudio completionHandler:^(BOOL ok){
 dispatch_async(dispatch_get_main_queue(),^{if(self->stopped||token!=self->generation)return;if(ok)[self run];else [self fail:NSLocalizedString(@"Input access denied", nil)];});}];
}
-(void)fail:(NSString*)msg{[self stop];[self show:msg];}
-(void)run{
 dest=prop(1,kAudioHardwarePropertyDefaultOutputDevice);
 NSString *uid=strprop(bh(),kAudioDevicePropertyDeviceUID);
 NSString *out=strprop(dest,kAudioDevicePropertyDeviceUID);
 if(!uid||!out||prop(dest,kAudioDevicePropertyTransportType)!=kAudioDeviceTransportTypeBluetooth){[self fail:NSLocalizedString(@"Check BlackHole and Bluetooth output", nil)];return;}
 AVCaptureDevice *dev=[AVCaptureDevice deviceWithUniqueID:uid];
 if(!dev||![dev.localizedName isEqual:@"BlackHole 2ch"]){[self fail:NSLocalizedString(@"BlackHole input unavailable", nil)];return;}
 NSError *err=nil;
 AVCaptureDeviceInput *in=[AVCaptureDeviceInput deviceInputWithDevice:dev error:&err];
 session=[AVCaptureSession new];
 if(!in||![session canAddInput:in]){[self fail:err.localizedDescription?:NSLocalizedString(@"Input error", nil)];return;}
 [session addInput:in];
 AVCaptureAudioDataOutput *o=[AVCaptureAudioDataOutput new];
 o.audioSettings=@{AVFormatIDKey:@(kAudioFormatLinearPCM),AVLinearPCMBitDepthKey:@16,AVLinearPCMIsFloatKey:@NO,AVLinearPCMIsNonInterleaved:@NO,AVNumberOfChannelsKey:@2,AVSampleRateKey:@44100};
 [o setSampleBufferDelegate:self queue:dispatch_get_main_queue()];
 if(![session canAddOutput:o]){[self fail:NSLocalizedString(@"Output error", nil)];return;}
 [session addOutput:o];source=o;panel.route=strprop(dest,kAudioObjectPropertyName);
 outputUID=out;
 [self installRenderer];
 [session startRunning];[self updateSpotify];start=@(NSProcessInfo.processInfo.systemUptime);
 [self refreshTimer];
  [self show:NSLocalizedString(@"BlackHole 2ch → Bluetooth  •  Waiting", nil)];
}
-(void)rendererChanged:(NSNotification*)notice{
 // Notifications may arrive on a media thread, even after a restart.
 dispatch_async(dispatch_get_main_queue(),^{
  if(!self->stopped && notice.object==self->r)self->configurationChanged=YES;
 });
}
-(void)releaseRenderer{
 if(!r)return;
 [NSNotificationCenter.defaultCenter removeObserver:self name:nil object:r];
 [clockSync setRate:0 time:kCMTimeInvalid];[r flush];
 clockSync=nil;r=nil;
}
-(AVSampleBufferAudioRenderer*)makeRenderer{return [AVSampleBufferAudioRenderer new];}
-(AVSampleBufferRenderSynchronizer*)makeSync{return [AVSampleBufferRenderSynchronizer new];}
-(BOOL)routeMatches{
 return dest==prop(1,kAudioHardwarePropertyDefaultOutputDevice)
        && [outputUID isEqual:strprop(dest,kAudioDevicePropertyDeviceUID)];
}
-(void)installRenderer{
 [self releaseRenderer];
 if(eq)eqReset(&eq->dsp);
 segmentFrames=0;previousClock=-0.1;baseLead=NAN;configurationChanged=NO;
 r=[self makeRenderer];r.audioOutputDeviceUniqueID=outputUID;
 r.allowedAudioSpatializationFormats=AVAudioSpatializationFormatMonoStereoAndMultichannel;
 clockSync=[self makeSync];[clockSync addRenderer:r];
 for(NSString *name in @[AVSampleBufferAudioRendererWasFlushedAutomaticallyNotification,
                          AVSampleBufferAudioRendererOutputConfigurationDidChangeNotification])
  [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(rendererChanged:) name:name object:r];
}
-(void)tick{
 if(stopped)return;
 NSInteger now=MAX(0,(NSInteger)(NSProcessInfo.processInfo.systemUptime-start.doubleValue));
 BOOL visible=drawing&&!panel.direct&&eq.hidden;
 if(visible){
  float oldL=panel.left, oldR=panel.right;
  panel.left=fmaxf(levels[0],panel.left*.55f);panel.right=fmaxf(levels[1],panel.right*.55f);
  if(panel.left<.001)panel.left=0;if(panel.right<.001)panel.right=0;
  if(oldL!=panel.left||oldR!=panel.right)panel.needsDisplay=YES;
 }
 levels[0]=levels[1]=0;
 if(now==seconds)return;
 seconds=now;
 if(demo && now>=45){[self stop];return;}
 double clockTime=CMTimeGetSeconds(clockSync.currentTime);
 // A running clock alone cannot prove late buffers are playable.
 double lead=segmentFrames/44100.0-clockTime;
 // Bluetooth adds a device-specific presentation offset. Compare within a segment.
 if(!isfinite(baseLead)&&segmentFrames>0&&isfinite(lead)&&clockTime>previousClock)baseLead=lead;
 BOOL moving=SBAligned(lead,baseLead) && isfinite(clockTime)&&clockTime>previousClock&&frames>previousFrames
             && r.status==AVQueuedSampleBufferRenderingStatusRendering;
 if(isfinite(clockTime))previousClock=clockTime;
 previousFrames=frames;
 BOOL same=[self routeMatches];
 SBDecision decision=SBStep(&recovery,NSProcessInfo.processInfo.systemUptime-start.doubleValue,
     same,inputSeen,moving,r.error!=nil||r.status==AVQueuedSampleBufferRenderingStatusFailed,configurationChanged);
 configurationChanged=NO;inputSeen=NO;
 switch(decision){
 case SBStopRoute:[self fail:NSLocalizedString(@"Stopped because the output changed", nil)];return;
 case SBStopInput:[self fail:NSLocalizedString(@"Input stopped. Check BlackHole and restart.", nil)];return;
 case SBStopTimeout:[self fail:NSLocalizedString(@"Recovery failed. Check output and restart.", nil)];return;
 case SBRebuild:[self installRenderer];break;
 case SBRecovered:case SBContinue:break;
 }
 if(now/60!=report||drops!=oldDrops||now==1){
 report=now/60;oldDrops=drops;
  detail.title=[NSString stringWithFormat:NSLocalizedString(@"%@  •  %ld min  •  Drops %ld", nil),panel.route?:@"Bluetooth",now/60,drops];
 }

 if(now>=nextScan){
  nextScan=now+(visible?3:8);
  NSString *list=senderList(spotify.connected);
  if(chrome.connected&&![list containsString:@"Google Chrome"])
   list=[list isEqual:NSLocalizedString(@"None", nil)]?@"Google Chrome":[list stringByAppendingString:@"  ·  Google Chrome"];
  sourcesMenu.title=[NSLocalizedString(@"Sources  ", nil) stringByAppendingString:list];
  if(![senders.stringValue isEqual:list]){senders.stringValue=list;senders.toolTip=list;}
 }
 if(visible){
 panel.elapsed=[NSString stringWithFormat:@"%02ld:%02ld:%02ld",now/3600,now/60%60,now%60];
 panel.loss=[NSString stringWithFormat:NSLocalizedString(@"Drops  %ld", nil),drops];panel.needsDisplay=YES;
 }
 if(recovery.deadline)[self show:NSLocalizedString(@"Restoring output…", nil)];
 else if(decision==SBRecovered)[self show:NSLocalizedString(@"Relay restored", nil)];
 else if(atLimit)[self show:NSLocalizedString(@"Near clipping. Lower the source volume.", nil)];
 else [self show:[NSString stringWithFormat:@"%@   •   %@   •   %@",active>lastActive?NSLocalizedString(@"●  Signal", nil):NSLocalizedString(@"○  Waiting", nil),demo?NSLocalizedString(@"45s demo", nil):NSLocalizedString(@"Relay on", nil),r.status==AVQueuedSampleBufferRenderingStatusRendering?NSLocalizedString(@"Playing", nil):NSLocalizedString(@"Preparing", nil)]];
 lastActive=active;atLimit=NO;
}
-(void)captureOutput:(AVCaptureOutput*)output didOutputSampleBuffer:(CMSampleBufferRef)s fromConnection:(AVCaptureConnection*)c{
 if(stopped||output!=source)return;
 const AudioStreamBasicDescription *a=CMAudioFormatDescriptionGetStreamBasicDescription(CMSampleBufferGetFormatDescription(s));
 if(!a||a->mBytesPerFrame!=4||a->mChannelsPerFrame!=2||a->mSampleRate!=44100){[self fail:NSLocalizedString(@"Unsupported PCM format", nil)];return;}
 NSInteger count=CMSampleBufferGetNumSamples(s);
 if(count>0)inputSeen=YES;
 CMBlockBufferRef block=CMSampleBufferGetDataBuffer(s);
 int16_t *p=NULL;size_t len=0;
 if(block&&!CMBlockBufferGetDataPointer(block,0,&len,NULL,(char**)&p)&&len>=count*4){
 int maxima[2]={0,0};
 for(NSInteger i=0;i<count*2;i++)maxima[i&1]=MAX(maxima[i&1],abs((int)p[i]));
 for(int j=0;j<2;j++)levels[j]=MAX(levels[j],maxima[j]/32768.f);
 if(MAX(maxima[0],maxima[1])>=32767)atLimit=YES;
 if(MAX(maxima[0],maxima[1])>8){active+=count;}
 }
 if(!r.readyForMoreMediaData){drops++;return;}
 CMSampleTimingInfo t={CMTimeMake(1,44100),CMTimeMake(segmentFrames,44100),kCMTimeInvalid};
 CMSampleBufferRef b=NULL;
 if(eq&&eqActive(&eq->dsp)){
  // Never mutate AVCapture's shared storage. Keep renderer ownership until playback.
  CMBlockBufferRef copy=NULL;
  size_t bytes=count*4;
  if(!block||count<=0||CMBlockBufferCreateContiguous(NULL,block,NULL,NULL,0,bytes,kCMBlockBufferAlwaysCopyDataFlag,&copy)){drops++;return;}
  int16_t *samples=NULL;
  OSStatus err=CMBlockBufferGetDataPointer(copy,0,&len,NULL,(char**)&samples);
  if(!err&&len>=bytes){
   if(eqProcess(&eq->dsp,samples,count))atLimit=YES;
   CMSampleBufferCreateReady(NULL,copy,CMSampleBufferGetFormatDescription(s),count,1,&t,1,&(size_t){4},&b);
  }
  CFRelease(copy);
  if(!b){drops++;return;}
 }else if(CMSampleBufferCreateCopyWithNewTiming(NULL,s,1,&t,&b)){drops++;return;}
 [r enqueueSampleBuffer:b];CFRelease(b);
 if(!segmentFrames)[clockSync setRate:1 time:CMTimeMake(-4410,44100)];
 frames+=count;segmentFrames+=count;
}
-(void)stop{
 if(stopped)return;stopped=YES;
 [chrome disconnect];
 [spotify disconnect];[self updateSpotify];sourcesMenu.title=NSLocalizedString(@"Relay stopped", nil);
 [timer invalidate];timer=nil;[source setSampleBufferDelegate:nil queue:NULL];source=nil;[session stopRunning];[self releaseRenderer];
 session=nil;start=nil;outputUID=nil;button.title=NSLocalizedString(@"Resume", nil);senders.stringValue=NSLocalizedString(@"Relay stopped", nil);senders.toolTip=nil;
 panel.left=panel.right=0;panel.needsDisplay=YES;[self show:NSLocalizedString(@"Stopped", nil)];
}
-(void)applicationWillTerminate:(NSNotification*)n{[directTimer invalidate];[direct shutdown];[self stop];}
@end
int main(int argc,char**argv){@autoreleasepool{
 if(argc>1&&!strcmp(argv[1],"--senders")){puts(senderList(NO).UTF8String);return 0;}
 if(argc>1&&!strcmp(argv[1],"--id")){printf("%u\n",bh());return bh()?0:1;}
 NSApplication *app=NSApplication.sharedApplication;
 __attribute__((objc_precise_lifetime)) Bridge *d=[Bridge new];app.delegate=d;
 [app setActivationPolicy:NSApplicationActivationPolicyAccessory];[app run];return 0;
}}
