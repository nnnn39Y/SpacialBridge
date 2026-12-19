#import <Cocoa/Cocoa.h>
@interface SignalPanel : NSView

@property BOOL direct;
@property float left, right;
@property BOOL spotify;
@property(copy) NSString *route, *elapsed, *loss;
-(void)installSkin;
@end
