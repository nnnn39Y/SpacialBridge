#define PANEL_PREVIEW 1
#define main bridgeEntry
#import "bridge.m"
#undef main
@interface Preview:Bridge @end
@implementation Preview
-(void)render{
 [self applicationDidFinishLaunching:[NSNotification notificationWithName:NSApplicationDidFinishLaunchingNotification object:NSApp]];
 for(int i=0;i<3;i++){
  if(i==1){pages.selectedSegment=1;[self changePage:nil];}
  if(i==2)[self toggleEQ:nil];
  [panel layoutSubtreeIfNeeded];[panel display];
  NSBitmapImageRep *rep=[panel bitmapImageRepForCachingDisplayInRect:panel.bounds];
  [panel cacheDisplayInRect:panel.bounds toBitmapImageRep:rep];
  NSData *png=[rep representationUsingType:NSBitmapImageFileTypePNG properties:@{}];
  [png writeToFile:[NSString stringWithFormat:@"build/panel%d.png",i] atomically:YES];
 }
}
@end
int main(void){@autoreleasepool{[NSApplication sharedApplication];[[Preview new]render];return 0;}}
