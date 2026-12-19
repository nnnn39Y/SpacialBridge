#pragma once
#import <AppKit/AppKit.h>
#import <CoreAudio/CoreAudio.h>

static NSString *senderTitle(NSString *bundle,NSString *name) {
 if([bundle isEqual:@"io.github.nnnn39y.SpacialBridge"])return nil;
 NSString *key=bundle.lowercaseString;
 if([key isEqual:@"com.google.chrome"]||[key isEqual:@"com.google.chrome.helper"]||
    [key hasPrefix:@"com.google.chrome.helper."])return @"Google Chrome";
 if([bundle isEqual:@"local.spacialaudio.spotifybridge"])return NSLocalizedString(@"Spotify (via SpotifyBridge)", nil);
 if([bundle.lowercaseString isEqual:@"org.videolan.vlc"])return @"VLC";
 return name.length?name:(bundle.length?bundle:NSLocalizedString(@"Unknown app", nil));
}

static NSArray<NSNumber *> *senderIDs(UInt32 object, UInt32 key, UInt32 scope) {
 AudioObjectPropertyAddress a={key,scope,0};
 UInt32 size=0;
 if(AudioObjectGetPropertyDataSize(object,&a,0,NULL,&size)||size>65536)return nil;
 if(!size)return @[];
 NSMutableData *data=[NSMutableData dataWithLength:size];
 if(AudioObjectGetPropertyData(object,&a,0,NULL,&size,data.mutableBytes))return nil;
 const UInt32 *values=data.bytes;
 NSMutableArray *result=[NSMutableArray array];
 for(size_t i=0;i<size/sizeof(UInt32);i++)[result addObject:@(values[i])];
 return result;
}

// Rebuild membership on each scan. These are Core Audio object IDs, not OS PIDs.
static void groupOutput(NSMutableDictionary<NSString *,NSMutableSet<NSNumber *> *> *groups,
                        NSNumber *object,NSString *bundle,NSString *name){
 NSString *title=senderTitle(bundle,name);
 if(!title)return;
 if(!groups[title])groups[title]=[NSMutableSet set];
 [groups[title] addObject:object];
}

// Query only output route metadata. HAL may list both sides of a duplex device.
static NSString *senderList(BOOL spotify){

 UInt32 target=bh();
 NSArray *objects=senderIDs(kAudioObjectSystemObject,kAudioHardwarePropertyProcessObjectList,kAudioObjectPropertyScopeGlobal);
 if(!objects||!target)return NSLocalizedString(@"Unavailable", nil);
 NSMutableDictionary *groups=[NSMutableDictionary dictionary];
 for(NSNumber *object in objects){
  UInt32 pid=object.unsignedIntValue;
  if(!prop(pid,kAudioProcessPropertyIsRunningOutput))continue;
  if(![senderIDs(pid,kAudioProcessPropertyDevices,kAudioObjectPropertyScopeOutput) containsObject:@(target)])continue;
  NSString *bundle=strprop(pid,kAudioProcessPropertyBundleID);
  pid_t appPID=prop(pid,kAudioProcessPropertyPID);
  if(appPID==NSProcessInfo.processInfo.processIdentifier)continue;
  NSRunningApplication *app=[NSRunningApplication runningApplicationWithProcessIdentifier:appPID];
  NSString *key=bundle.length?bundle:app.bundleIdentifier;
  if([app.bundleURL.path containsString:@"/Google Chrome.app/Contents/Frameworks/"] &&
     [app.bundleIdentifier.lowercaseString hasPrefix:@"com.google.chrome.helper"])key=app.bundleIdentifier;
  groupOutput(groups,object,key,app.localizedName);
 }
 NSMutableSet *names=[NSMutableSet setWithArray:groups.allKeys];
 if(spotify)[names addObject:@"Spotify"];
 return names.count?[[names.allObjects sortedArrayUsingSelector:@selector(localizedStandardCompare:)] componentsJoinedByString:@"  ·  "]:NSLocalizedString(@"None", nil);
}
