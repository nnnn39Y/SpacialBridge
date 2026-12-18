#include "../Recovery.h"
#include <assert.h>
#include <stdio.h>
int main(void) {
 assert(SBAligned(.801,.791) && SBAligned(.565,.567));
 assert(!SBAligned(.16,.8) && !SBAligned(-.53,.11));
 SBRecovery s={0};
 for(int i=1;i<=86400;i++)assert(SBStep(&s,i,true,true,true,false,i%20==0)==SBContinue);
 assert(s.attempts==0);
 s=(SBRecovery){0};
 assert(SBStep(&s,1,true,true,false,false,false)==SBContinue);
 assert(SBStep(&s,2,true,true,false,false,false)==SBRebuild);
 assert(SBStep(&s,3,true,true,false,false,true)==SBContinue);
 assert(SBStep(&s,4,true,true,true,false,true)==SBRecovered);
 assert(SBStep(&s,5,true,true,false,true,true)==SBContinue);
 assert(SBStep(&s,6,true,true,true,false,false)==SBContinue);
 assert(SBStep(&s,7,true,true,false,true,false)==SBRebuild);
 for(int i=8;i<12;i++)assert(SBStep(&s,i,true,true,false,true,true)==SBContinue);
 assert(SBStep(&s,12,true,true,false,true,true)==SBStopTimeout);
 assert(s.attempts==2);
 s=(SBRecovery){0};
 assert(SBStep(&s,1,true,true,false,false,true)==SBRebuild);
 assert(SBStep(&s,2,false,true,true,false,false)==SBStopRoute);
 s=(SBRecovery){0};
 for(int i=1;i<5;i++)assert(SBStep(&s,i,true,false,false,false,false)==SBContinue);
 assert(SBStep(&s,5,true,false,false,false,false)==SBStopInput);
 assert(!s.attempts);
 assert(SBStep(&s,6,false,false,false,true,true)==SBStopRoute);
 puts("PASS: 86400 healthy ticks, stall, paired events, recovery, cooldown, failure, timeout, route and input loss");
}
