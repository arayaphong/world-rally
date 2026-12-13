#ifndef WRF_BOINK_TRACKER_H
#define WRF_BOINK_TRACKER_H

#include <stdint.h>

enum { BOINK_TUNE_CHANNELS = 4, BOINK_TUNE_INSTRUMENTS = 31 };
enum boink_tune_status { BOINK_TUNE_OK, BOINK_TUNE_MISSING, BOINK_TUNE_INVALID };

struct boink_tune_sample {
    const uint8_t *data;
    unsigned length, loop_start, loop_end;
};

struct boink_tune_voice {
    unsigned instrument, period, position, volume, revision;
};

enum boink_tune_status boink_tracker_open(void);
void boink_tracker_start(unsigned rate, unsigned volume, unsigned master_percent);
void boink_tracker_advance(unsigned frames);
struct boink_tune_sample boink_tracker_sample(unsigned instrument);
struct boink_tune_voice boink_tracker_voice(unsigned channel);
void boink_tracker_mix(uint16_t *buffer, unsigned frames, const uint32_t *sine);

#endif
