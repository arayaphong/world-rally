#include "hiscore_scene.h"
#include "start_graphics.h"

enum {
    BACKGROUND = 0x73, PALETTE = 0x77, SELECTION = 0x69b, LAST_ITEM = 0x69f,
    LABELS = 0x6a7, LABEL_X = 0x6d8, LABEL_Y = 0x6e8, FRAME = 0xd44,
    FONT_TABLE = 0x14d04, FONT_POINTER = 0x14a65, FONT_WIDTH = 0x14a69,
    FONT_COUNT = 0x14a6d, COPYRIGHT = 0x24f35,
    FADE_MODE = 0x23e1c, FADE_LATCH = 0x23e2c, FADE_STEP = 0x23e30,
    PALETTE_POINTER = 0x23e3b, STRIDE = 320, FONT_HEIGHT = 8
};

extern void hiscore_draw_text(uint8_t *, const uint8_t *, uint8_t *);
extern void hiscore_palette_write(const uint8_t *, unsigned, unsigned, unsigned);

static uint8_t *pointer(uint8_t *image, unsigned offset)
{
    return (uint8_t *)(uintptr_t)*word(image, offset);
}

void start_draw_menu(uint8_t *image)
{
    uint8_t *frame = pointer(image, FRAME);
    const uint8_t *background = pointer(image, BACKGROUND) + 800;
    /* A whole screen is copied each tick before text is composited. */
    unsigned dwords = STRIDE * 200 / 4;
    uint8_t *dest = frame;
    __asm__ volatile ("rep movsl" : "+S"(background), "+D"(dest), "+c"(dwords) : : "memory");

    *word(image, FONT_POINTER) = (uintptr_t)(image + FONT_TABLE);
    *word(image, FONT_WIDTH) = 8;
    *word(image, FONT_COUNT) = 99;
    for (unsigned i = 0; i <= *word(image, LAST_ITEM); ++i) {
        unsigned x = *word(image, LABEL_X + 4*i);
        unsigned y = *word(image, LABEL_Y + 4*i);
        uint8_t *label = frame + STRIDE*y + x;
        hiscore_draw_text(image, pointer(image, LABELS + 4*i), label);
        if (i == *word(image, SELECTION)) {
            /* This span starts at the label's X, including the wrap into the
               following scanline. Background pixels of index FBh count too. */
            for (unsigned j = 0; j < STRIDE * FONT_HEIGHT; ++j)
                if (label[j] == 0xfb)
                    label[j] = 0xeb;
        }
    }
    hiscore_draw_text(image, image + COPYRIGHT, frame + STRIDE*190 + 48);
}

void start_palette_init(uint8_t *image)
{
    uint8_t *palette = image + PALETTE;
    const uint8_t *raw = pointer(image, BACKGROUND) + 32;
    for (unsigned i = 0; i < 768; ++i)
        palette[i] = raw[i] >> 2;
    *word(image, PALETTE_POINTER) = (uintptr_t)palette;
    hiscore_palette_write(palette, 0, 256, 0);
    for (unsigned offset = FADE_MODE; offset <= FADE_LATCH; offset += 4)
        *word(image, offset) = 0;
    image[FADE_STEP] = 4;
}

void start_palette_tick(uint8_t *image)
{
    hiscore_palette_tick(image);
}

void start_black_dac(void)
{
    out8(0x3c8, 0);
    for (unsigned i = 0; i < 768; ++i)
        out8(0x3c9, 0);
}
