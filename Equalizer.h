#pragma once
#include <math.h>
#include <stdint.h>
#include <stdbool.h>
#include <string.h>

// Octave centres for the 20 Hz–20 kHz range, at the bridge's fixed 44100 Hz.
static const double eqHz[10]={31.25,62.5,125,250,500,1000,2000,4000,8000,16000};
typedef struct {
 double db,b0,b1,b2,a2,x1[2],x2[2],y1[2],y2[2];
} Band;
typedef struct { Band bands[10]; double target[10],trim; } Equalizer;

static bool eqActive(const Equalizer *e){
 for(int i=0;i<10;i++)if(e->target[i]||e->bands[i].db)return true;
 return false;
}
static void eqReset(Equalizer *e){
 memset(e->bands,0,sizeof e->bands);
 e->trim=0;
}
// RBJ peaking filters. Slew changes over short blocks; retain independent L/R histories.
static bool eqProcess(Equalizer *e,int16_t *p,size_t frames){
 bool clipped=false;
 while(frames && eqActive(e)){
  size_t n=frames<32?frames:32;
  double peak=0;
  for(int i=0;i<10;i++){
   Band *b=&e->bands[i];
   double step=n/256.;
   if(b->db!=e->target[i]){
    b->db+=fmax(-step,fmin(step,e->target[i]-b->db));
    if(!b->db){memset(b,0,sizeof *b);continue;}
    double w=2*M_PI*eqHz[i]/44100, a=pow(10,b->db/40);
    double alpha=sin(w)/(2*1.41421356), norm=1/(1+alpha/a);
    b->b0=(1+alpha*a)*norm;
    b->b1=-2*cos(w)*norm;
    b->b2=(1-alpha*a)*norm;
    b->a2=(1-alpha/a)*norm;
   }
   peak=fmax(peak,b->db);
  }
  if(e->trim!=peak)e->trim=peak;
  double gain=pow(10,-e->trim/20);
  for(size_t j=0;j<2*n;j++){
   int c=j&1;
   double x=p[j]*gain;
   for(int i=0;i<10;i++){
    Band *b=&e->bands[i];
    if(!b->db)continue;
    double y=b->b0*x+b->b1*(b->x1[c]-b->y1[c])+b->b2*b->x2[c]-b->a2*b->y2[c];
    b->x2[c]=b->x1[c];b->x1[c]=x;
    b->y2[c]=b->y1[c];b->y1[c]=y;
    x=y;
   }
   if(x>32767||x< -32768)clipped=true;
   p[j]=(int16_t)lrint(fmin(32767,fmax(-32768,x)));
  }
  frames-=n;p+=2*n;
 }
 return clipped;
}
