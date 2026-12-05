#ifndef WRF_BOINK_AUDIO_H
#define WRF_BOINK_AUDIO_H

#include <stdbool.h>
#include <stdint.h>

bool boink_audio_start(const uint8_t settings[68]);
bool boink_audio_play(void);
void boink_audio_bounce(void);
void boink_audio_poll(void);
void boink_audio_stop(void);

#endif
