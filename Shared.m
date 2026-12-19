#import "Shared.h"
#import "Equalizer.h"
#include <stdatomic.h>
#include <stdlib.h>

// A single coherent 50-bit snapshot, one private filter history per renderer.
static _Atomic uint64_t setting;
void publishBands(const double *bands,bool limiter){
 uint64_t value=limiter?1ULL<<50:0;
 for(int i=0;i<10;i++)value|=((uint64_t)(int)bands[i]&31)<<(5*i);
 atomic_store(&setting,value);
}
void *newFilter(void){return calloc(1,sizeof(Equalizer));}
void freeFilter(void *filter){free(filter);}
bool filterPCM(void *filter,CMBlockBufferRef block,size_t frames,double rate){
 Equalizer *e=filter;
 if(!e || !block || rate<32000 || !isfinite(rate))return false;
 uint64_t value=atomic_load(&setting);
 e->limiter=(value>>50)&1;
 if(!value&&!eqActive(e))return true;
 for(int i=0;i<10;i++,value>>=5){
  int v=value&31;
  e->target[i]=eqHz[i]<rate/2 ? (v>=16?v-32:v):0;
 }
 char *data=NULL;size_t len=0;
 if(CMBlockBufferGetDataPointer(block,0,&len,NULL,&data)||!data||frames>len/8)return false;
 eqRender(e,NULL,(float*)data,frames,rate);
 return true;
}
