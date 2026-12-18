#import "../reference/SpatialRelay/AudioCaptureBridge.h"
#include <cassert>
int main(){@autoreleasepool{
 SRAudioCaptureBridge *b=[SRAudioCaptureBridge new];
 float samples[960];
 for(int i=0;i<960;i++)samples[i]=(i%2==0)?.125f:-.25f;
 NSData *d=[NSData dataWithBytes:samples length:sizeof samples];
 for(int i=0;i<10000;i++)@autoreleasepool{
  [b debugEnqueueInterleavedFloatData:d];
  assert(b.availableFrameCount==480);
  SRPCMChunk *chunk=[b dequeueChunkWithMaximumFrameCount:480];
  assert(chunk.frameCount==480&&[chunk.data isEqualToData:d]);
 }
 assert(b.droppedFrameCount==0);
 for(int i=0;i<1200;i++)[b debugEnqueueInterleavedFloatData:d];
 assert(b.droppedFrameCount>0&&b.availableFrameCount<=524288);
 [b reset];assert(!b.availableFrameCount);
 puts("PASS Spotify tap ring: 4.8M stereo frames, overflow and reset");
}}
