#ifndef WRF_DOS_WAV_PLAYBACK_H
#define WRF_DOS_WAV_PLAYBACK_H

/* Freestanding interfaces implemented by tools/wav-patch/wav.c and solo.c.
   A card argument of zero selects stand-alone Sound Blaster Pro playback. */
void wav_start(unsigned track, unsigned card, unsigned rate, unsigned volume);
void wav_poll(void);
void wav_volume(unsigned volume);
void wav_stop(void);

#endif
