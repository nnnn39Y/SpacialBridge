#pragma once
#include <CoreMedia/CoreMedia.h>
#include <stdbool.h>
#include <stdint.h>
void publishBands(const double *bands,bool limiter);
void *newFilter(void);
void freeFilter(void *filter);
bool filterPCM(void *filter, CMBlockBufferRef block, size_t frames, double rate);
