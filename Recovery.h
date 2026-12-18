#pragma once
#include <stdbool.h>
typedef enum { SBContinue, SBRebuild, SBRecovered, SBStopRoute, SBStopInput, SBStopTimeout } SBDecision;
typedef struct {
    double lastInput, lastProgress, deadline, cooldown;
    unsigned attempts;
} SBRecovery;

// Called on the main queue. Times are monotonic seconds since session start.
// Progress requires both enqueued PCM and a moving render clock.
static inline SBDecision SBStep(SBRecovery *s, double now, bool sameRoute,
                               bool input, bool progress, bool failed, bool changed) {
    if (!sameRoute) return SBStopRoute;
    if (input) s->lastInput=now;
    if (now-s->lastInput>=5) return SBStopInput;
    if (progress && !failed) s->lastProgress=now;
    if (s->deadline) {
        if (now>=s->deadline) return SBStopTimeout;
        if (progress && !failed && input) {
            s->deadline=0;
            s->cooldown=now+3;
            return SBRecovered;
        }
        return SBContinue;
    }
    // Paired configuration and automatic-flush events cannot extend a retry.
    // A healthy configuration change alone never interrupts playback.
    if (input && now>=s->cooldown &&
        (failed || (!progress && (changed || now-s->lastProgress>=2)))) {
        s->deadline=now+5;
        s->attempts++;
        return SBRebuild;
    }
    return SBContinue;
}

static inline bool SBAligned(double lead,double baseline){
    return lead >= -0.08 && lead-baseline > -0.25 && lead-baseline < 0.5;
}
