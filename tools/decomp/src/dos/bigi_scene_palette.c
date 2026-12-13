#include "bigi_scene.h"

enum {
    FadeStarted = 0x36d88,
    Intensity = 0x36d8d, ChannelIntensity = 0x36d8e, AppliedIntensity = 0x36d91,
    ChannelLimit = 0x36d94, WorkPalette = 0x36da3, PartialFlash = 0x36d80
};

static int8_t clip(int8_t value, int8_t bound, int upper)
{
    return (upper ? value > bound : value < bound) ? bound : value;
}

void bigi_set_dac(const uint8_t *components, unsigned start, unsigned colors)
{
    __asm__ volatile ("outb %0,%w1" : : "a"((uint8_t)start), "d"(0x3c8));
    for (unsigned i = 0; i < colors * 3; ++i)
        __asm__ volatile ("outb %0,%w1" : : "a"(components[i]), "d"(0x3c9));
}

static void fade(BigiImage image, unsigned effect)
{
    if (!I32(effect))
        return;
    int rising = I32(effect) == 2;
    int dark = effect == Fader;
    int partial = effect == PartialFlash;
    unsigned first = partial ? I32(PaletteStart) : 0;
    unsigned count = partial ? I32(PaletteCount) : 256;
    int step = (rising ? 1 : -1) * (int)(uint8_t)(U8(FadeStep) * I32(Elapsed));
    int8_t v = I32(FadeStarted) == 1 ? (int8_t)U8(Intensity) : rising ? 0 : 63;
    I32(FadeStarted) = 1;
    if (dark)
        v += step;
    int8_t clipped = clip(v, rising ? 63 : 0, rising);
    if (v != clipped)
        I32(effect) = I32(FadeStarted) = 0;
    U8(Intensity) = clipped + (dark ? 0 : step);
    const uint8_t *src = POINTER(TargetPalette);
    for (unsigned i = first * 3; i < (first + count) * 3; ++i)
        U8(WorkPalette + i) = dark ? clip(src[i] - clipped, 0, 0)
                                   : clip(src[i] + clipped, 63, 1);
    /* The partial white flash reprograms the whole DAC, preserving scratch
     * palette entries outside its range. The tinted one writes a subrange. */
    bigi_set_dac(DATA(WorkPalette), 0, 256);
}

static void tint(BigiImage image)
{
    if (!I32(Tint))
        return;
    int rising = I32(Tint) == 2;
    int initializing = I32(FadeStarted) != 1;
    I32(FadeStarted) = 1;
    int step = (rising ? 1 : -1) * (int)(uint8_t)(U8(FadeStep) * I32(Elapsed));
    for (unsigned ch = 0; ch < 3; ++ch) {
        int8_t limit = U8(ChannelLimit + ch);
        int8_t v = initializing ? (rising ? 0 : limit) : U8(ChannelIntensity + ch);
        if (rising && v > limit) {
            I32(Tint) = I32(FadeStarted) = 0;
        } else if (!rising && v < 0) {
            I32(FadeStarted) = 0;
            v = 0;
        }
        U8(AppliedIntensity + ch) = v;
        U8(ChannelIntensity + ch) = v + step;
    }
    unsigned first = I32(PaletteStart), count = I32(PaletteCount);
    uint8_t *out = DATA(WorkPalette) + first * 3;
    const uint8_t *in = POINTER(TargetPalette) + first * 3;
    for (unsigned i = 0; i < count; ++i)
        for (unsigned ch = 0; ch < 3; ++ch)
            out[3*i+ch] = clip(in[3*i+ch] + U8(AppliedIntensity + ch), U8(ChannelLimit + ch), 1);
    bigi_set_dac(out, first, count);
}

void bigi_scene_fades(BigiImage image)
{
    fade(image, Fader);
    fade(image, Flash);
    fade(image, PartialFlash);
    tint(image);
}
