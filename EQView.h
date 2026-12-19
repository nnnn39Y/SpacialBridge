#import "Equalizer.h"
@interface EQView:NSView {
 @public Equalizer dsp;
 NSSlider *sliders[10];
 NSTextField *values[10],*trimLabel;
 NSButton *power,*entry,*limiter;
}
-(void)install:(NSButton *)button;
@end
@implementation EQView
-(BOOL)isFlipped{return YES;}
-(void)drawRect:(NSRect)rect{
 [NSColor.windowBackgroundColor setFill];NSRectFill(self.bounds);
 [NSColor.controlBackgroundColor setFill];
 [[NSBezierPath bezierPathWithRoundedRect:NSMakeRect(18,60,424,295) xRadius:16 yRadius:16]fill];
 [NSColor.separatorColor setFill];NSRectFill(NSMakeRect(24,204,412,1));
}
-(NSTextField *)caption:(NSString *)title frame:(NSRect)frame size:(CGFloat)size{
 NSTextField *v=[NSTextField labelWithString:title];
 v.font=[NSFont monospacedDigitSystemFontOfSize:size weight:NSFontWeightMedium];
 v.frame=frame;v.alignment=NSTextAlignmentCenter;[self addSubview:v];return v;
}
-(void)sync:(id)sender{
 BOOL on=power.state==NSControlStateValueOn;
 NSMutableArray *saved=[NSMutableArray array];
 int peak=0;
 for(int i=0;i<10;i++){
  int db=(int)round(sliders[i].doubleValue);
  [saved addObject:@(db)];
  dsp.target[i]=on?db:0;
  peak=MAX(peak,(int)dsp.target[i]);
  values[i].stringValue=db?[NSString stringWithFormat:@"%+d",db]:@"0";
  values[i].textColor=on&&db?NSColor.systemTealColor:NSColor.secondaryLabelColor;
 }
 dsp.limiter=limiter.state==NSControlStateValueOn;
 publishBands(dsp.target,dsp.limiter);
 entry.title=on?@"EQ •":@"EQ";
 trimLabel.stringValue=[NSString stringWithFormat:NSLocalizedString(@"±12 dB    ·    Auto gain %d dB", nil),-peak];
 if(sender){
  [NSUserDefaults.standardUserDefaults setBool:dsp.limiter forKey:@"LimiterOn"];
  [NSUserDefaults.standardUserDefaults setObject:saved forKey:@"EQBands"];
  [NSUserDefaults.standardUserDefaults setBool:on forKey:@"EQOn"];
 }
}
-(void)flat:(id)sender{
 for(int i=0;i<10;i++)sliders[i].doubleValue=0;
 [self sync:sender];
}
-(void)install:(NSButton *)button{
 entry=button;
 NSButton *back=[NSButton buttonWithTitle:NSLocalizedString(@"‹  Back", nil) target:entry.target action:entry.action];
 back.bordered=NO;back.frame=NSMakeRect(12,12,100,36);[self addSubview:back];
 [self caption:NSLocalizedString(@"Shared EQ", nil) frame:NSMakeRect(120,16,220,30) size:19];
 power=[NSButton checkboxWithTitle:NSLocalizedString(@"Enable", nil) target:self action:@selector(sync:)];
 power.frame=NSMakeRect(369,16,75,28);[self addSubview:power];
 power.state=[NSUserDefaults.standardUserDefaults boolForKey:@"EQOn"];
 NSArray *saved=[NSUserDefaults.standardUserDefaults arrayForKey:@"EQBands"];
 NSArray *names=@[@"31",@"63",@"125",@"250",@"500",@"1k",@"2k",@"4k",@"8k",@"16k"];
 for(int i=0;i<10;i++){
  CGFloat x=41+i*42;
  values[i]=[self caption:@"" frame:NSMakeRect(x-20,78,40,20) size:12];
  NSSlider *s=sliders[i]=[NSSlider sliderWithValue:0 minValue:-12 maxValue:12 target:self action:@selector(sync:)];
  s.vertical=YES;s.continuous=YES;s.frame=NSMakeRect(x-12,101,24,206);
  s.numberOfTickMarks=25;s.allowsTickMarkValuesOnly=YES;
  if(saved.count==10&&[saved[i] isKindOfClass:NSNumber.class])s.doubleValue=[saved[i] doubleValue];
  s.accessibilityLabel=[names[i] stringByAppendingString:@" Hz"];
  [self addSubview:s];
  [self caption:names[i] frame:NSMakeRect(x-20,318,40,20) size:11];
 }
 limiter=[NSButton checkboxWithTitle:NSLocalizedString(@"Limiter  −1 dBFS", nil) target:self action:@selector(sync:)];
 limiter.frame=NSMakeRect(20,359,182,24);
 limiter.state=([NSUserDefaults.standardUserDefaults objectForKey:@"LimiterOn"]==nil || [NSUserDefaults.standardUserDefaults boolForKey:@"LimiterOn"]);
 [self addSubview:limiter];
 NSTextField *note=[self caption:NSLocalizedString(@"Per Direct stream and BlackHole mix", nil) frame:NSMakeRect(185,364,265,19) size:10];
 note.textColor=NSColor.secondaryLabelColor;
 trimLabel=[self caption:@"" frame:NSMakeRect(12,390,260,22) size:12];
 NSButton *reset=[NSButton buttonWithTitle:NSLocalizedString(@"Flat", nil) target:self action:@selector(flat:)];
 reset.frame=NSMakeRect(320,381,120,36);[self addSubview:reset];
 [self sync:nil];
}
@end
