// Included inside the app delegate implementation.
-(void)setupMenu{
 item=[NSStatusBar.systemStatusBar statusItemWithLength:NSSquareStatusItemLength];
 item.button.image=[NSImage imageWithSystemSymbolName:@"waveform" accessibilityDescription:@"SpacialBridge"];
 NSMenu *menu=[[NSMenu alloc]initWithTitle:@"SpacialBridge"];
 menu.autoenablesItems=NO;
 summary=[menu addItemWithTitle:@"SpacialBridge" action:nil keyEquivalent:@""];
 detail=[menu addItemWithTitle:@"BlackHole 2ch" action:nil keyEquivalent:@""];
 [menu addItem:NSMenuItem.separatorItem];
 summary.enabled=NO;detail.enabled=NO;
 sourcesMenu=[menu addItemWithTitle:NSLocalizedString(@"Checking sources…", nil) action:nil keyEquivalent:@""];
 sourcesMenu.enabled=NO;
 spotifyControl=[menu addItemWithTitle:NSLocalizedString(@"Connect Spotify", nil) action:@selector(toggleSpotify) keyEquivalent:@""];
 spotifyControl.target=self;
 NSMenuItem *display=[menu addItemWithTitle:NSLocalizedString(@"Show Panel", nil) action:@selector(presentPanel) keyEquivalent:@""];
 display.target=self;
 control=[menu addItemWithTitle:NSLocalizedString(@"Stop Relay", nil) action:@selector(toggle) keyEquivalent:@""];
 control.target=self;
 [menu addItem:NSMenuItem.separatorItem];
 [menu addItemWithTitle:NSLocalizedString(@"Quit SpacialBridge", nil) action:@selector(terminate:) keyEquivalent:@"q"].target=NSApp;
 statusMenu=menu;
 item.button.target=self;
 item.button.action=@selector(statusClick:);
 [item.button sendActionOn:NSEventMaskLeftMouseUp|NSEventMaskRightMouseUp];
 item.button.toolTip=NSLocalizedString(@"Click to show or hide. Right-click for menu.", nil);
}
-(void)statusClick:(NSStatusBarButton *)statusButton{
 NSEvent *event=NSApp.currentEvent;
 if(event.type==NSEventTypeRightMouseUp || (event.modifierFlags & NSEventModifierFlagControl)){
  [statusMenu popUpMenuPositioningItem:nil atLocation:NSMakePoint(0,statusButton.isFlipped?NSMaxY(statusButton.bounds):0) inView:statusButton];
 }else if(w.visible && !w.miniaturized && (w.occlusionState & NSWindowOcclusionStateVisible)){
  [w orderOut:nil];
 }else{
  [self presentPanel];
 }
}
-(void)presentPanel{
 [NSApp activateIgnoringOtherApps:YES];
 if(w.miniaturized)[w deminiaturize:nil];
 [w makeKeyAndOrderFront:nil];
}
-(BOOL)applicationShouldHandleReopen:(NSApplication*)app hasVisibleWindows:(BOOL)visible{
 [self presentPanel];return NO;
}
-(BOOL)windowShouldClose:(NSWindow*)window{
 if(demo){[NSApp terminate:nil];return NO;}
 if(!item.visible){[NSApp terminate:nil];return NO;}
 [w orderOut:nil];return NO;
}
-(void)windowDidChangeOcclusionState:(NSNotification*)note{
 [self refreshTimer];
}
-(void)refreshTimer{
 drawing=w.visible && (w.occlusionState & NSWindowOcclusionStateVisible);
 [timer invalidate];timer=nil;
 if(!session||stopped||!start)return;
 timer=[NSTimer timerWithTimeInterval:drawing?0.25:1 target:self selector:@selector(tick) userInfo:nil repeats:YES];
 timer.tolerance=drawing?.025:.1;
 [[NSRunLoop mainRunLoop]addTimer:timer forMode:NSRunLoopCommonModes];
}
