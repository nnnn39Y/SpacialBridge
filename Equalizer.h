#pragma once
#include <math.h>
#include <stdint.h>
#include <stdlib.h>
#include <stdbool.h>
#include <string.h>

// Octave centres for the 20 Hz–20 kHz range, at the stream sample rate.
static const double eqHz[10]={31.25,62.5,125,250,500,1000,2000,4000,8000,16000};
typedef struct {
 double db,b0,b1,b2,a2,x1[2],x2[2],y1[2],y2[2];
} Band;
typedef struct { Band bands[10]; double target[10],trim,reduction; bool limiter; } Equalizer;

static bool eqActive(const Equalizer *e){
 if(e->limiter||e->reduction>0)return true;
 for(int i=0;i<10;i++)if(e->target[i]||e->bands[i].db)return true;
 return false;
}
static inline void eqReset(Equalizer *e){
 memset(e->bands,0,sizeof e->bands);
 e->trim=e->reduction=0;
}
// RBJ peaking filters. Slew changes over short blocks; retain independent L/R histories.
static bool eqRender(Equalizer *e,int16_t *p,float *fp,size_t frames,double rate){
 bool clipped=false;
 // Linked stereo sample peak ceiling -1 dBFS. No look-ahead.
 const double ceiling=0.8912509381337456;
 // With a flat EQ and no release tail, samples below the ceiling are unchanged.
 if(e->limiter && e->reduction==0){
  bool flat=true;
  for(int i=0;i<10;i++)if(e->target[i]||e->bands[i].db){flat=false;break;}
  if(flat){
   size_t j=0;
   if(fp){while(j<2*frames && fabs(fp[j])<=ceiling)j++;}
   else {while(j<2*frames && abs((int)p[j])<=29204)j++;}
   if(j==2*frames)return false;
  }
 }
 double release=exp(-1/(0.100*rate));
 while(frames && eqActive(e)){
  size_t n=frames<32?frames:32;
  double peak=0;
  Band *active[10]; int used=0;
  for(int i=0;i<10;i++){
   Band *b=&e->bands[i];
   double step=n/256.*44100/rate;
   if(b->db!=e->target[i]){
    b->db+=fmax(-step,fmin(step,e->target[i]-b->db));
    if(!b->db){memset(b,0,sizeof *b);continue;}
    double w=2*M_PI*eqHz[i]/rate, a=pow(10,b->db/40);
    double alpha=sin(w)/(2*1.41421356), norm=1/(1+alpha/a);
    b->b0=(1+alpha*a)*norm;
    b->b1=-2*cos(w)*norm;
    b->b2=(1-alpha*a)*norm;
    b->a2=(1-alpha/a)*norm;
   }
   if(b->db)active[used++]=b;
   peak=fmax(peak,b->db);
  }
  if(e->trim!=peak)e->trim=peak;
  double gain=pow(10,-e->trim/20);
  double pair[2];
  for(size_t j=0;j<2*n;j++){
   int c=j&1;
   double x=(fp?fp[j]:p[j]/32768.)*gain;
   if(!isfinite(x))x=0;
   for(int i=0;i<used;i++){
    Band *b=active[i];
    double y=b->b0*x+b->b1*(b->x1[c]-b->y1[c])+b->b2*b->x2[c]-b->a2*b->y2[c];
    b->x2[c]=b->x1[c];b->x1[c]=x;
    b->y2[c]=b->y1[c];b->y1[c]=y;
    x=y;
   }
   pair[c]=x;
   if(!c)continue;
   double highest=fmax(fabs(pair[0]),fabs(pair[1]));
   double limit=e->limiter && highest>ceiling ? 1-ceiling/highest : 0;
   e->reduction=fmax(limit,e->reduction*release);
   if(e->reduction<1e-10 && !limit)e->reduction=0;
   for(int k=0;k<2;k++){
    double out=pair[k]*(1-e->reduction);
    if(fabs(out)>1)clipped=true;
    if(fp)fp[j-1+k]=(float)fmin(1,fmax(-1,out));
    else p[j-1+k]=(int16_t)lrint(fmin(32767,fmax(-32768,out*32768)));
   }
  }
  frames-=n;if(fp)fp+=2*n;else p+=2*n;
 }
 return clipped;
}

static inline bool eqProcess(Equalizer *e,int16_t *p,size_t frames){return eqRender(e,p,NULL,frames,44100);}
