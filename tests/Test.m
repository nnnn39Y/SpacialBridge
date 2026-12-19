#import "Shared.h"
#import "Equalizer.h"
#include <assert.h>
#include <stdio.h>
int main(void){
 for(int rate=44100;rate<=96000;rate=rate==44100?48000:rate*2){
  for(int band=0;band<10;band++){
   Equalizer e={0};e.target[band]=-6;
   float data[2*96000]={0};double a=0,b=0;
   for(int i=0;i<rate;i++)data[i*2]=.1*sin(2*M_PI*eqHz[band]*i/rate);
   eqRender(&e,NULL,data,rate,rate);
   for(int i=rate/2;i<rate;i++){
    double x=.1*sin(2*M_PI*eqHz[band]*i/rate);
    a+=x*x;b+=data[2*i]*data[2*i];assert(!data[2*i+1]);
   }
   assert(fabs(10*log10(b/a)+6)<.03);
  }
 }
 double bands[10]={0};void *f=newFilter();
 float pcm[]={2,-1,.25,.125};
 CMBlockBufferRef block=NULL;
 assert(!CMBlockBufferCreateWithMemoryBlock(NULL,pcm,sizeof pcm,kCFAllocatorNull,NULL,0,sizeof pcm,0,&block));
 publishBands(bands,false);assert(filterPCM(f,block,2,48000));assert(pcm[0]==2);
 publishBands(bands,true);assert(filterPCM(f,block,2,48000));
 assert(fabs(pcm[0]-.89125094)<1e-6 && pcm[0]==-2*pcm[1] && pcm[2]<.12);
 CFRelease(block);freeFilter(f);
 Equalizer eq={0};eq.limiter=true;int16_t s[]={-32768,16384};eqProcess(&eq,s,1);
 assert(abs(s[0]+29205)<2 && abs(s[0]+2*s[1])<=1);
 puts("PASS Float32 10 bands x 3 rates, bypass, CoreMedia, stereo linked limiter and Int16");
}
