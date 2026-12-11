#include <stdint.h>

/* Both adapters retain all general registers. The retrace routine samples
   3DAh; the volume adapter passes this byte to the standalone WAV DAC. */
extern void bigi_audio_retrace(void);
extern void bigi_audio_set_volume(void);

int bigi_audio_fade(volatile uint8_t *volume)
{
    const int original = *volume;
    int level = original;
    for (; level >= 0; level -= 3) {
        bigi_audio_retrace();
        *volume = (uint8_t)level;
        bigi_audio_set_volume();
    }
    *volume = (uint8_t)original;
    return level;
}
