#ifndef WRF_BOINK_AUDIO_H
#define WRF_BOINK_AUDIO_H

#include <stdbool.h>
#include <stdint.h>

enum { BOINK_DMA_ALLOCATION_FAILED = -1 };

int boink_audio_start(const uint8_t settings[68]);
bool boink_audio_play(void);
void boink_audio_bounce(void);
void boink_audio_poll(void);
bool boink_audio_standalone(void);
bool boink_audio_ticks_needed(void);
void boink_audio_tick(void);
void boink_audio_fade(void);
void boink_audio_stop(void);

#endif
