#import "Panel.h"
@implementation SignalPanel {
 BOOL light;
 NSButton *skin;
}
-(BOOL)isFlipped{return YES;}
static NSColor *rgb(int c){
 return [NSColor colorWithSRGBRed:(c>>16)/255. green:((c>>8)&255)/255. blue:(c&255)/255. alpha:1];
}
static void pill(CGRect rect,float radius,NSColor *fill){
 [fill setFill];[[NSBezierPath bezierPathWithRoundedRect:rect xRadius:radius yRadius:radius]fill];
}
static void textAt(NSString *s,CGFloat x,CGFloat y,CGFloat width,CGFloat size,NSColor *ink,BOOL mono){
 NSFont *font=mono?[NSFont monospacedDigitSystemFontOfSize:size weight:NSFontWeightMedium]:[NSFont systemFontOfSize:size weight:NSFontWeightSemibold];
 NSMutableParagraphStyle *style=[NSMutableParagraphStyle new];style.lineBreakMode=NSLineBreakByTruncatingTail;
 [s drawInRect:NSMakeRect(x,y,width,30) withAttributes:@{NSFontAttributeName:font,NSForegroundColorAttributeName:ink,NSParagraphStyleAttributeName:style}];
}
-(void)applySkin{
 self.window.appearance=[NSAppearance appearanceNamed:light?NSAppearanceNameAqua:NSAppearanceNameDarkAqua];
 skin.image=[NSImage imageWithSystemSymbolName:light?@"moon.stars":@"sun.max" accessibilityDescription:NSLocalizedString(@"Toggle appearance", nil)];
 skin.toolTip=light?NSLocalizedString(@"Use dark appearance", nil):NSLocalizedString(@"Use light appearance", nil);
 self.needsDisplay=YES;
}
-(void)flipSkin{
 light=!light;
 [NSUserDefaults.standardUserDefaults setBool:light forKey:@"LightPanel"];
 [self applySkin];
}
-(void)installSkin{
 light=[NSUserDefaults.standardUserDefaults boolForKey:@"LightPanel"];
 skin=[NSButton buttonWithTitle:@"" target:self action:@selector(flipSkin)];
 skin.bordered=NO;skin.frame=NSMakeRect(407,14,34,34);
 [self addSubview:skin];[self applySkin];
}
-(void)drawRect:(NSRect)dirty{
 NSColor *accent=rgb(_spotify?(light?0x007546:0x77edaa):(light?0x006b87:0x76e2ee));
 NSColor *ink=rgb(light?0x142234:0xf1f5ff),*soft=rgb(light?0x506179:0xabbad0);
 NSColor *bg=rgb(light?0xeff3fa:0x111722);
 NSColor *wash=rgb(_spotify?(light?0xd5f5e5:0x14332c):(light?0xd7f2fb:0x173244));
 [[[NSGradient alloc]initWithStartingColor:wash endingColor:bg]drawInRect:self.bounds angle:40];
 CGFloat bars[]={9,19,29,13,21,8};
 for(int i=0;i<6;i++)pill(NSMakeRect(23+i*5,31-bars[i]/2,3,bars[i]),1.5,accent);
 textAt(_spotify?@"SpotifyBridge":@"SpacialBridge",64,17,248,20,ink,NO);
 if(_direct){
  NSColor *card=rgb(light?0xffffff:0x0c1320);
  pill(NSMakeRect(18,61,424,287),18,card);
  for(int i=0;i<3;i++)pill(NSMakeRect(33,120+70*i,394,1),.5,rgb(light?0xe2eaf1:0x233145));
  pill(NSMakeRect(18,358,424,53),12,card);
  return;
 }
 pill(NSMakeRect(18,61,424,144),18,rgb(light?0xffffff:0x0c1320));
 textAt(NSLocalizedString(@"Input", nil),36,75,90,11,soft,NO);textAt(NSLocalizedString(@"Output", nil),238,75,90,11,soft,NO);
 textAt(_spotify?@"Spotify":@"BlackHole 2ch",36,92,147,15,ink,NO);
 textAt(@"⟶",190,86,40,21,accent,NO);
 textAt(_spotify?@"BlackHole 2ch":(_route?:@"Bluetooth"),238,92,184,15,ink,NO);
 for(int ch=0;ch<(_spotify?1:2);ch++){
  float db=20*log10f(fmaxf(ch?_right:_left,0.000001f));
  int y=(_spotify?141:126)+ch*24;
  textAt(_spotify?@"PK":(ch?@"R":@"L"),36,y-2,22,11,soft,NO);
  for(int i=0;i<38;i++){
   NSColor *on=i==37?rgb(0xff7256):i>=34?rgb(0xeaa333):accent;
   pill(NSMakeRect(62+i*8,y,6,_spotify?14:10),2,db>i*60./38-60?on:rgb(light?0xe2eaf1:0x283547));
  }
  textAt(db<=-60?@"—":[NSString stringWithFormat:@"%.1f",db],379,y-3,48,12,ink,YES);
 }
 textAt(NSLocalizedString(@"Input peak   /   dBFS", nil),36,176,175,11,soft,NO);
 textAt(_spotify?NSLocalizedString(@"Stereo", nil):@"44.1 kHz   •   2 ch",318,176,110,11,soft,YES);
 CGFloat footer=self.bounds.size.height-39;
 if(!_spotify && self.bounds.size.height>=346){
  pill(NSMakeRect(18,245,424,36),10,rgb(light?0xffffff:0x0c1320));
  textAt(NSLocalizedString(@"Sources", nil),35,255,80,12,soft,NO);
 }
 if(!_spotify && self.bounds.size.height>=423){
  pill(NSMakeRect(18,288,424,70),12,rgb(light?0xffffff:0x0c1320));
  textAt(@"Spotify",35,300,70,14,rgb(light?0x007546:0x77edaa),NO);
 }
 textAt(_elapsed?:(_spotify?NSLocalizedString(@"Buffer  —", nil):@"00:00:00"),23,footer,145,13,ink,YES);
 textAt(_loss?:NSLocalizedString(@"Drops  0", nil),175,footer,143,13,soft,YES);
}
@end
