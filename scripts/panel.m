// Render the shipping view with fixture values. No capture, menu bar item or audio session.
#define main app_main
#import "../bridge.m"
#undef main
@interface Preview:Bridge @end
@implementation Preview
-(void)setupMenu {}
-(void)begin {}
-(void)render{
 [self applicationDidFinishLaunching:[NSNotification notificationWithName:NSApplicationDidFinishLaunchingNotification object:NSApp]];
 panel.route=@"AirPods Pro";panel.elapsed=@"00:08:42";panel.loss=@"ドロップ  0";
 panel.left=.32;panel.right=.18;
 senders.stringValue=@"Spotify  ·  VLC";
 spotifyState.stringValue=@"●  信号あり";
 spotifyMetrics.stringValue=@"ピーク 0.246   •   バッファ 480 ms   •   ドロップ 0";
 spotifyButton.title=@"切断";spotifyButton.enabled=YES;
 label.stringValue=@"●  信号あり   •   連続中継   •   再生中";
 [panel layoutSubtreeIfNeeded];
 [panel display];
 NSBitmapImageRep *rep=[panel bitmapImageRepForCachingDisplayInRect:panel.bounds];
 [panel cacheDisplayInRect:panel.bounds toBitmapImageRep:rep];
 NSData *png=[rep representationUsingType:NSBitmapImageFileTypePNG properties:@{}];
 if(![png writeToFile:@"assets/panel.png" atomically:YES])exit(1);
 [w orderOut:nil];
}
@end
int main(void){@autoreleasepool{[NSApplication sharedApplication];[[Preview new]render];return 0;}}
