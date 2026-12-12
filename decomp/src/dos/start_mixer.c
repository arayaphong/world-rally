/* C versions of the six unrolled scan-throughs in START's SB mixer. The DOS
   driver selects the voice, DMA half, gain row and extent of each run. */
#include <stdint.h>
#include "hiscore_scene.h"

typedef struct {
    uintptr_t edi, esi, ebp, esp, ebx, edx, ecx, eax;
} MixerRegisters;

void start_mix_samples(uint8_t *image, MixerRegisters *r, uintptr_t end)
{
    unsigned count = ((uintptr_t)image + end - *word(image, 0x40dd9)) / 14;
    uint16_t *output = (uint16_t *)r->edi;
    const uint8_t *sample = (uint8_t *)r->esi;
    const uint8_t *gain = (uint8_t *)(r->eax & ~255u);
    uint32_t fraction = r->ecx;
    for (unsigned i = 0; i < count; ++i) {
        output[i] += gain[*sample];
        uint32_t next = fraction + r->edx;
        sample += r->ebp + (next < fraction);
        fraction = next;
    }
    r->edi = (uintptr_t)(output + count);
    r->esi = (uintptr_t)sample;
    r->ecx = fraction;
}

void start_mix_padding(uint8_t *image, MixerRegisters *r)
{
    unsigned count = ((uintptr_t)image + 0x4bc44 - *word(image, 0x40dd9)) / 6;
    uint16_t *output = (uint16_t *)r->edi;
    for (unsigned i = 0; i < count; ++i)
        output[i] += (uint16_t)r->eax;
}

void start_mix_pcm(uint8_t *image, MixerRegisters *r, unsigned bits)
{
    const uint16_t *mix = (const uint16_t *)r->esi;
    const unsigned shift = r->ecx & 31;
    const unsigned frames = *word(image, 0x38f3c);
    if (bits == 8) {
        uint8_t *dma = (uint8_t *)r->edi;
        for (unsigned i = 0; i < frames; ++i)
            dma[i] = mix[i] >> shift;
    } else {
        uint16_t *dma = (uint16_t *)r->edi;
        for (unsigned i = 0; i < frames; ++i)
            dma[i] = ((uint32_t)mix[i] << shift) - 0x8000;
    }
}
