#include <stdint.h>
#include "hiscore_scene.h"

/* Register the MOD song (slots 1..31) or the menu sample bank (33..63).
   The card-specific code then uploads these addresses to GF1 or prepares
   the Sound Blaster mixer's loop buffers. */
static unsigned sample_bytes(const uint8_t *header)
{
    return ((unsigned)header[0] * 256 + header[1]) * 2;
}

int start_decode_module(uint8_t *image, const uint8_t *data, unsigned first)
{
    if (*((const Unaligned32 *)(data + 1080)) != 0x2e4b2e4d)
        return -1;
    unsigned max_pattern = 0;
    for (unsigned i = 0; i < 128; ++i) {
        unsigned p = data[952 + i];
        if (p > max_pattern)
            max_pattern = p;
    }
    const unsigned patterns = max_pattern + 1;
    if (patterns > 128)
        return -1;
    uintptr_t samples = (uintptr_t)data + 1084;
    if (first == 1) {
        image[0x398c4] = data[950];
        image[0x39946] = patterns;
        for (unsigned i = 0; i < 128; ++i)
            image[0x398c6 + i] = data[952 + i];
        for (unsigned i = 0; i < patterns; ++i)
            *word(image, 0x39948 + i*4) = samples + i*1024;
    }
    samples += patterns * 1024;
    unsigned length = 0;
    for (unsigned i = 0; i < 31; ++i) {
        const uint8_t *instrument = data + 20 + 30*i;
        unsigned slot = first+i;
        length = sample_bytes(instrument+22);
        unsigned loop = sample_bytes(instrument+26);
        unsigned span = sample_bytes(instrument+28);
        if (span <= 2)
            loop = span = 0;
        *word(image, 0x39b4c + slot*4) = samples;
        *word(image, 0x39c4c + slot*4) = length;
        *word(image, 0x39d4c + slot*4) = loop;
        *word(image, 0x39e4c + slot*4) = loop+span;
        image[0x39f4c+slot] = instrument[25];
        unsigned nibble = instrument[24] & 15;
        image[0x39f8c+slot] = (nibble ^ 8) - 8;
        samples += length;
    }
    return length;
}
