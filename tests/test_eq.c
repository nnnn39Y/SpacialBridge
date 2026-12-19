#include <stdlib.h>
#include "Equalizer.h"
#include <assert.h>
#include <stdio.h>
int main(void){
 Equalizer e={0};
 int16_t buf[88200],original[88200];
 for(int i=0;i<10;i++){
  eqReset(&e);
  for(int j=0;j<44100;j++){
   buf[j*2]=lrint(5000*sin(2*M_PI*eqHz[i]*j/44100));
   buf[j*2+1]=0;
  }
  memcpy(original,buf,sizeof buf);
  assert(!eqProcess(&e,buf,44100)&&!memcmp(original,buf,sizeof buf));
  e.target[i]=-6;
  assert(!eqProcess(&e,buf,44100));
  double a=0,b=0;
  for(int j=22050;j<44100;j++){
   assert(!buf[j*2+1]);
   a+=buf[j*2]*buf[j*2];b+=original[j*2]*original[j*2];
  }
  assert(fabs(10*log10(a/b)+6)<.02);
  e.target[i]=6;
  memcpy(buf,original,sizeof buf);
  assert(!eqProcess(&e,buf,44100));
  for(int j=22050;j<44100;j++)assert(abs(buf[j*2]-original[j*2])<3);
  e.target[i]=0;
  eqProcess(&e,buf,44100);
  assert(!eqActive(&e));
 }
 puts("10 bands OK");
}
