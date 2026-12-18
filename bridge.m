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
#import "build/SpotifyModule.h"
#import "Stability.h"
@interface Bridge:NSObject<NSApplicationDelegate,NSWindowDelegate,AVCaptureAudioDataOutputSampleBufferDelegate>{
 SBSpotifyInput *spotify;
 NSButton *spotifyButton;
 NSTextField *spotifyState,*spotifyMetrics;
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
 NSStatusItem *item;
 NSMenuItem *summary,*detail,*control;
 BOOL drawing;
 NSInteger previousFrames,segmentFrames,report,oldDrops;
 SBRecovery recovery;
 double previousClock,baseLead;
 BOOL inputSeen,configurationChanged,atLimit;
 BOOL testGap;
 double gapUntil;
 FILE *trace;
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
 control.title=stopped?@"再開":@"中継を停止";
 item.button.appearsDisabled=stopped;
}
-(BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication*)a{return NO;}
-(void)applicationDidFinishLaunching:(NSNotification*)n{
 w=[[NSWindow alloc]initWithContentRect:NSMakeRect(0,0,460,423) styleMask:NSWindowStyleMaskTitled|NSWindowStyleMaskClosable|NSWindowStyleMaskMiniaturizable backing:NSBackingStoreBuffered defer:NO];
 if([NSProcessInfo.processInfo.arguments containsObject:@"--diagnose"]){
  NSString *file=[NSBundle.mainBundle.bundlePath.stringByDeletingLastPathComponent stringByAppendingPathComponent:@"recovery.csv"];
  trace=fopen(file.fileSystemRepresentation,"wx");
  if(trace)fprintf(trace,"elapsed,frames,active,drops,lead_ms,renderer,decision,attempts,gap\n");
  testGap=trace && [NSProcessInfo.processInfo.arguments containsObject:@"--test-gap"];
 }
 spotify=[SBSpotifyInput new];
 [self setupMenu];w.delegate=self;
 w.releasedWhenClosed=NO;w.title=@"SpacialBridge 0.5.0 Beta";
 w.appearance=[NSAppearance appearanceNamed:NSAppearanceNameDarkAqua];
 panel=[[SignalPanel alloc]initWithFrame:w.contentView.bounds];w.contentView=panel;[panel installSkin];
 senders=[NSTextField labelWithString:@"出力元を確認中"];
 senders.frame=NSMakeRect(118,253,313,22);
 senders.lineBreakMode=NSLineBreakByTruncatingTail;
 senders.font=[NSFont systemFontOfSize:12 weight:NSFontWeightSemibold];
 senders.textColor=NSColor.labelColor;
 [panel addSubview:senders];
 senders.toolTip=@"BlackHole 2chの出力元候補。一時停止中も表示される場合があります。";
 spotifyState=[NSTextField labelWithString:@""];
 spotifyState.frame=NSMakeRect(107,301,201,22);
 spotifyState.font=[NSFont systemFontOfSize:12 weight:NSFontWeightMedium];
 spotifyState.lineBreakMode=NSLineBreakByTruncatingTail;
 [panel addSubview:spotifyState];
 spotifyMetrics=[NSTextField labelWithString:@""];
 spotifyMetrics.frame=NSMakeRect(35,331,384,20);
 spotifyMetrics.font=[NSFont monospacedDigitSystemFontOfSize:11 weight:NSFontWeightMedium];
 spotifyMetrics.textColor=NSColor.secondaryLabelColor;
 spotifyMetrics.lineBreakMode=NSLineBreakByTruncatingTail;
 [panel addSubview:spotifyMetrics];
 spotifyButton=[NSButton buttonWithTitle:@"接続" target:self action:@selector(toggleSpotify)];
 spotifyButton.frame=NSMakeRect(315,294,110,34);spotifyButton.bezelColor=NSColor.systemGreenColor;
 [panel addSubview:spotifyButton];
 [self updateSpotify];
 label=[NSTextField labelWithString:@""];label.frame=NSMakeRect(22,211,416,37);
 label.font=[NSFont systemFontOfSize:12 weight:NSFontWeightMedium];label.textColor=NSColor.labelColor;label.maximumNumberOfLines=2;
 label.lineBreakMode=NSLineBreakByTruncatingTail;[panel addSubview:label];
 demo=[NSProcessInfo.processInfo.arguments containsObject:@"--demo"];
 NSButton *b=button=[NSButton buttonWithTitle:@"停止" target:self action:@selector(toggle)];
 b.frame=NSMakeRect(322,374,118,36);b.keyEquivalent=@"\033";b.bezelColor=NSColor.systemTealColor;[panel addSubview:b];
  [w center];[w makeKeyAndOrderFront:nil];[NSApp activateIgnoringOtherApps:YES];
 if([NSProcessInfo.processInfo.arguments containsObject:@"--preview"]){
   stopped=YES;button.title=@"再開";[self show:@"停止中"];return;
 }
 [self begin];
}
-(void)updateSpotify{
 if(!spotify)return;
 BOOL on=spotify.connected;
 BOOL available=session.running&&!stopped&&!demo&&!spotify.pending;
 spotifyButton.enabled=available;
 spotifyButton.title=on?@"切断":@"接続";
 spotifyControl.title=on?@"Spotifyを切断":@"Spotifyを接続";
 spotifyControl.enabled=available;
 spotifyState.stringValue=spotify.status;
 spotifyMetrics.stringValue=spotify.details.length?spotify.details:@"Spotify専用入力  ·  ほかの音源はそのまま中継";
 spotifyMetrics.toolTip=spotifyState.toolTip=spotify.details;
}
-(void)toggleSpotify{
 if(!session.running||stopped||demo||spotify.pending)return;
 if(spotify.connected)[spotify disconnect];else [spotify connect];
 nextScan=0;
 [self updateSpotify];
}
-(void)toggle{
 if(stopped)[self begin];else [self stop];
}
-(void)begin{
 nextScan=0;senders.stringValue=@"確認中";stopped=NO;button.title=@"停止";
 frames=active=drops=lastActive=0;levels[0]=levels[1]=0;seconds=previousFrames=report=0;recovery=(SBRecovery){0};inputSeen=atLimit=NO;detail.title=@"BlackHole 2ch";
 NSUInteger token=++generation;
 panel.elapsed=nil;panel.loss=nil;panel.route=nil;panel.needsDisplay=YES;
 [self show:@"BlackHole 2ch の入力許可を確認中"];
 [AVCaptureDevice requestAccessForMediaType:AVMediaTypeAudio completionHandler:^(BOOL ok){
 dispatch_async(dispatch_get_main_queue(),^{if(self->stopped||token!=self->generation)return;if(ok)[self run];else [self fail:@"入力許可なし"];});}];
}
-(void)fail:(NSString*)msg{[self stop];[self show:msg];}
-(void)run{
 dest=prop(1,kAudioHardwarePropertyDefaultOutputDevice);
 NSString *uid=strprop(bh(),kAudioDevicePropertyDeviceUID);
 NSString *out=strprop(dest,kAudioDevicePropertyDeviceUID);
 if(!uid||!out||prop(dest,kAudioDevicePropertyTransportType)!=kAudioDeviceTransportTypeBluetooth){[self fail:@"BlackHole または Bluetooth 出力なし"];return;}
 AVCaptureDevice *dev=[AVCaptureDevice deviceWithUniqueID:uid];
 if(!dev||![dev.localizedName isEqual:@"BlackHole 2ch"]){[self fail:@"BlackHole 入力なし"];return;}
 NSError *err=nil;
 AVCaptureDeviceInput *in=[AVCaptureDeviceInput deviceInputWithDevice:dev error:&err];
 session=[AVCaptureSession new];
 if(!in||![session canAddInput:in]){[self fail:err.localizedDescription?:@"入力エラー"];return;}
 [session addInput:in];
 AVCaptureAudioDataOutput *o=[AVCaptureAudioDataOutput new];
 o.audioSettings=@{AVFormatIDKey:@(kAudioFormatLinearPCM),AVLinearPCMBitDepthKey:@16,AVLinearPCMIsFloatKey:@NO,AVLinearPCMIsNonInterleaved:@NO,AVNumberOfChannelsKey:@2,AVSampleRateKey:@44100};
 [o setSampleBufferDelegate:self queue:dispatch_get_main_queue()];
 if(![session canAddOutput:o]){[self fail:@"出力エラー"];return;}
 [session addOutput:o];source=o;panel.route=strprop(dest,kAudioObjectPropertyName);
 outputUID=out;
 [self installRenderer];
 [session startRunning];[self updateSpotify];start=@(NSProcessInfo.processInfo.systemUptime);
 [self refreshTimer];
  [self show:@"BlackHole 2ch → Bluetooth  •  待機中"];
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
 BOOL visible=drawing;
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
 if(trace){
  fprintf(trace,"%ld,%ld,%ld,%ld,%.2f,%ld,%d,%u,%d\n",now,frames,active,drops,lead*1000,(long)r.status,decision,recovery.attempts,gapUntil>0);
  fflush(trace);
  if(now>=300){fclose(trace);trace=NULL;}
 }
 if(testGap && now>=25 && moving && decision==SBContinue && same){
  testGap=NO;gapUntil=NSProcessInfo.processInfo.systemUptime+0.64;
 }
 switch(decision){
 case SBStopRoute:[self fail:@"出力先が変わったため停止しました"];return;
 case SBStopInput:[self fail:@"BlackHole 入力が停止しました。接続を確認して再開してください"];return;
 case SBStopTimeout:[self fail:@"復旧できませんでした。出力を確認して再開してください"];return;
 case SBRebuild:[self installRenderer];break;
 case SBRecovered:case SBContinue:break;
 }
 measure(now,drawing,frames,active,drops,r.status);
 if(now/60!=report||drops!=oldDrops||now==1){
 report=now/60;oldDrops=drops;
  detail.title=[NSString stringWithFormat:@"%@  •  %ld分  •  ドロップ %ld",panel.route?:@"Bluetooth",now/60,drops];
 }
 [spotify poll];[self updateSpotify];
 if(now>=nextScan){
  nextScan=now+(visible?3:8);
  NSString *list=senderList(spotify.connected);
  sourcesMenu.title=[@"出力元候補  " stringByAppendingString:list];
  if(![senders.stringValue isEqual:list]){senders.stringValue=list;senders.toolTip=list;}
 }
 if(visible){
 panel.elapsed=[NSString stringWithFormat:@"%02ld:%02ld:%02ld",now/3600,now/60%60,now%60];
 panel.loss=[NSString stringWithFormat:@"ドロップ  %ld",drops];panel.needsDisplay=YES;
 }
 if(recovery.deadline)[self show:@"出力を復旧中…"];
 else if(decision==SBRecovered)[self show:@"中継を復旧しました"];
 else if(atLimit)[self show:@"入力が上限付近です。送信元の音量を下げてください"];
 else [self show:[NSString stringWithFormat:@"%@   •   %@   •   %@",active>lastActive?@"●  信号あり":@"○  入力待ち",demo?@"45秒デモ":@"連続中継",r.status==AVQueuedSampleBufferRenderingStatusRendering?@"再生中":@"準備中"]];
 lastActive=active;atLimit=NO;
}
-(void)captureOutput:(AVCaptureOutput*)output didOutputSampleBuffer:(CMSampleBufferRef)s fromConnection:(AVCaptureConnection*)c{
 if(stopped||output!=source)return;
 const AudioStreamBasicDescription *a=CMAudioFormatDescriptionGetStreamBasicDescription(CMSampleBufferGetFormatDescription(s));
 if(!a||a->mBytesPerFrame!=4||a->mChannelsPerFrame!=2||a->mSampleRate!=44100){[self fail:@"PCM形式エラー"];return;}
 NSInteger count=CMSampleBufferGetNumSamples(s);
 if(gapUntil>0){
  if(NSProcessInfo.processInfo.systemUptime<gapUntil)return;
  gapUntil=0;
 }
 if(count>0)inputSeen=YES;
 CMBlockBufferRef block=CMSampleBufferGetDataBuffer(s);
 int16_t *p=NULL;size_t len=0;
 if(block&&!CMBlockBufferGetDataPointer(block,0,&len,NULL,(char**)&p)&&len>=count*4){
 int maxima[2]={0,0};
 for(NSInteger i=0;i<count*2;i++)maxima[i&1]=MAX(maxima[i&1],abs((int)p[i]));
 for(int j=0;j<2;j++)levels[j]=MAX(levels[j],maxima[j]/32768.f);
 if(MAX(maxima[0],maxima[1])>=32767)atLimit=YES;
 if(MAX(maxima[0],maxima[1])>8)active+=count;
 }
 if(!r.readyForMoreMediaData){drops++;return;}
 CMSampleTimingInfo t={CMTimeMake(1,44100),CMTimeMake(segmentFrames,44100),kCMTimeInvalid};
 CMSampleBufferRef b=NULL;
 if(CMSampleBufferCreateCopyWithNewTiming(NULL,s,1,&t,&b)){drops++;return;}
 [r enqueueSampleBuffer:b];CFRelease(b);
 if(!segmentFrames)[clockSync setRate:1 time:CMTimeMake(-4410,44100)];
 frames+=count;segmentFrames+=count;
}
-(void)stop{
 if(stopped)return;stopped=YES;testGap=NO;gapUntil=0;
 [spotify disconnect];[self updateSpotify];sourcesMenu.title=@"中継停止中";
 [timer invalidate];timer=nil;[source setSampleBufferDelegate:nil queue:NULL];source=nil;[session stopRunning];[self releaseRenderer];
 session=nil;start=nil;outputUID=nil;button.title=@"再開";senders.stringValue=@"中継停止中";senders.toolTip=nil;
 panel.left=panel.right=0;panel.needsDisplay=YES;[self show:@"停止中"];
}
-(void)applicationWillTerminate:(NSNotification*)n{[self stop];}
@end
int main(int argc,char**argv){@autoreleasepool{
 if(argc>1&&!strcmp(argv[1],"--senders")){puts(senderList(NO).UTF8String);return 0;}
 if(argc>1&&!strcmp(argv[1],"--id")){printf("%u\n",bh());return bh()?0:1;}
 NSApplication *app=NSApplication.sharedApplication;
 __attribute__((objc_precise_lifetime)) Bridge *d=[Bridge new];app.delegate=d;
 [app setActivationPolicy:NSApplicationActivationPolicyAccessory];[app run];return 0;
}}
