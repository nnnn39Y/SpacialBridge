#define main bridge_main
#import "../bridge.m"
#undef main
#include <assert.h>
@interface Sink:NSObject
@property NSString *audioOutputDeviceUniqueID;
@property NSInteger allowedAudioSpatializationFormats;
@property(getter=isReadyForMoreMediaData) BOOL readyForMoreMediaData;
@property NSInteger status;
@property NSError *error;
@property long long pts;
@property BOOL flushed;
@end
@implementation Sink
-(void)flush{self.flushed=YES;}
-(void)enqueueSampleBuffer:(CMSampleBufferRef)b{self.pts=CMSampleBufferGetPresentationTimeStamp(b).value;}
@end
@interface TimeStub:NSObject
@property CMTime currentTime;
@end
@implementation TimeStub
-(void)addRenderer:(id)obj{}
-(void)setRate:(float)rate time:(CMTime)t{self.currentTime=t;}
@end
@interface TestBridge:Bridge
-(void)test;
@end
@implementation TestBridge
-(BOOL)routeMatches{return YES;}
-(AVSampleBufferAudioRenderer*)makeRenderer{
 Sink *s=[Sink new];s.status=1;s.readyForMoreMediaData=YES;return (id)s;
}
-(AVSampleBufferRenderSynchronizer*)makeSync{return (id)[TimeStub new];}
-(void)sendA:(int)a b:(int)b{
 AudioStreamBasicDescription fmt={44100,kAudioFormatLinearPCM,kAudioFormatFlagIsSignedInteger|kAudioFormatFlagIsPacked,4,1,4,2,16,0};
 CMAudioFormatDescriptionRef desc;
 assert(!CMAudioFormatDescriptionCreate(NULL,&fmt,0,NULL,0,NULL,NULL,&desc));
 CMBlockBufferRef data;
 assert(!CMBlockBufferCreateWithMemoryBlock(NULL,NULL,1764,NULL,NULL,0,1764,kCMBlockBufferAssureMemoryNowFlag,&data));
 int16_t *p=NULL;
 assert(!CMBlockBufferGetDataPointer(data,0,NULL,NULL,(char**)&p));
 // Model two senders summed and saturated before the bridge, not the driver itself.
 for(int i=0;i<441;i++){p[2*i]=MIN(32767,MAX(-32768,a+b));p[2*i+1]=b;}
 CMSampleBufferRef buf;
 CMSampleTimingInfo t={CMTimeMake(1,44100),kCMTimeZero,kCMTimeInvalid};size_t stride=4;
 assert(!CMSampleBufferCreateReady(NULL,data,desc,441,1,&t,1,&stride,&buf));
 [self captureOutput:source didOutputSampleBuffer:buf fromConnection:(id)[NSObject new]];
 CFRelease(buf);CFRelease(data);CFRelease(desc);
}
-(void)test{
 NSMutableDictionary *groups=[NSMutableDictionary dictionary];
 groupOutput(groups,@1,@"com.google.Chrome",@"Chrome");
 groupOutput(groups,@2,@"com.google.Chrome.helper",@"Helper");
 groupOutput(groups,@3,@"com.google.Chrome.helper.renderer",@"Renderer");
 groupOutput(groups,@3,@"com.google.Chrome.helper.renderer",@"Renderer");
 groupOutput(groups,@4,@"org.videolan.vlc",@"VLC");
 groupOutput(groups,@5,@"io.github.nnnn39y.SpacialBridge",@"Self");
 assert(groups.count==2&&[groups[@"Google Chrome"] count]==3&&[groups[@"VLC"] count]==1);
 [groups removeAllObjects];
 groupOutput(groups,@10,@"com.google.Chrome.helper",@"Helper");
 groupOutput(groups,@11,@"com.other.Electron.helper",@"Other");
 assert(groups.count==2&&[groups[@"Google Chrome"] count]==1&&[groups[@"Google Chrome"] containsObject:@10]);
 chrome=[[SBAppInput alloc]initWithChrome:YES];assert(!chrome.connected&&!chrome.pending);
 spotify=[[SBAppInput alloc]initWithChrome:NO];
 assert(!spotify.pending&&!spotify.connected);
 puts("PASS: Chrome grouping, replacement, duplicate and self exclusion, Spotify inactive");

 source=[AVCaptureAudioDataOutput new];[self installRenderer];
 Sink *first=(id)r;
 [self sendA:10000 b:5000];assert(levels[0]==15000/32768.f && levels[1]==5000/32768.f&&!atLimit);
 [self sendA:10000 b:0];assert(!atLimit&&first.pts==441);
 [self sendA:22000 b:22000];assert(atLimit&&first.pts==882);
 [self sendA:-22000 b:-22000];assert(levels[0]==1);
 [self sendA:0 b:0];assert(frames==2205&&active==1764);
 first.readyForMoreMediaData=NO;[self sendA:1 b:1];assert(drops==1);
 first.status=2;start=@(NSProcessInfo.processInfo.systemUptime-1.1);[self tick];
 assert(first.flushed&&r!=(id)first&&segmentFrames==0&&recovery.deadline);
 [self sendA:100 b:0];assert(((Sink*)(id)r).pts==0&&frames==2646);
 ((TimeStub*)(id)clockSync).currentTime=kCMTimeZero;
 start=@(NSProcessInfo.processInfo.systemUptime-2.1);[self tick];
 assert(!recovery.deadline&&recovery.attempts==1);
 [self stop];assert(!clockSync&&!r&&stopped);
 puts("PASS: stereo mix, one source stops, positive/negative limits, silence, blocked sink, flush, zero PTS, resume, cleanup");
}
@end
int main(void){@autoreleasepool{[[TestBridge new]test];return 0;}}
