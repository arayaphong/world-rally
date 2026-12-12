#include <stdint.h>

typedef uint32_t Unaligned32 __attribute__((aligned(1), may_alias));
#define WORD(at) (*(Unaligned32 *)(image + (at)))

enum { RAM = 0x70000, FRAME = 64000, PADDED = 320 * 208, STRIDE = 352 };
extern void emit(uint8_t *image, const void *data, unsigned bytes);
extern void blit(void), clear_frame(void), background(void), step_fade(void);
extern void reset_fade(void), quantize(void);
extern void call_rgb8(unsigned first, unsigned count, const uint8_t *data, uint32_t *registers);
extern void call_rgb6(unsigned first, unsigned count, const uint8_t *data, uint32_t *registers);

static void read_palette(uint8_t *dac)
{
    unsigned count = 768;
    __asm__ volatile ("outb %%al, %%dx" : : "a"(0), "d"(0x3c7));
    __asm__ volatile ("rep insb" : "+D"(dac), "+c"(count) : "d"(0x3c9) : "memory");
}

static void vga_result(uint8_t *image)
{
    uint8_t *buffer = image + RAM + 1;
    uint8_t *viewport = image + RAM + 0x11001;
    for (unsigned i = 0; i < FRAME; ++i) {
        buffer[i] = (uint8_t)(i ^ (i >> 8));
        viewport[i] = 255;
    }
    buffer[-1] = buffer[FRAME] = 0x46;
    viewport[-1] = viewport[FRAME] = 0xf1;
    WORD(0xc85) = (uintptr_t)buffer;
    WORD(0x79e) = 0xa0000 - (uintptr_t)viewport;
    blit();
    emit(image, viewport - 1, FRAME + 2);
    clear_frame();
    emit(image, buffer - 1, FRAME + 2);
}

static void tile_results(uint8_t *image)
{
    uint8_t *pixels1 = image + RAM + 0x11001;
    uint8_t *pixels2 = image + RAM + 0x25001;
    uint8_t *buffer = image + RAM + 1;
    for (unsigned i = 0; i < STRIDE * 240; ++i) {
        pixels1[i] = (uint8_t)(19 * i + (i >> 7));
        pixels2[i] = (uint8_t)(29 * i + (i >> 6) + 12);
    }
    WORD(0x23d84) = (uintptr_t)pixels1;
    WORD(0x23dba) = (uintptr_t)pixels2;
    WORD(0x23d78) = WORD(0x23dae) = STRIDE;
    WORD(0x23d68) = WORD(0x23d9e) = 16;
    WORD(0x23d74) = WORD(0x23daa) = 12;
    WORD(0x23d64) = (uint32_t)-0x10000;
    WORD(0x23d70) = 0x20000;
    WORD(0x23d9a) = 0x18000;
    WORD(0x23da6) = (uint32_t)-0x20000;
    WORD(0x14820) = 3;
    for (unsigned shape = 0; shape < 4; ++shape) {
        for (unsigned tile = 0; tile < 20 * 13; ++tile)
            image[0x23dcc + tile] = shape == 3 ? (tile + tile / 20) % 7 : shape;
        WORD(0x23d60) = (shape + 2) * 0x10000;
        WORD(0x23d6c) = (shape + 7) * 0x10000;
        WORD(0x23d96) = (shape + 5) * 0x10000;
        WORD(0x23da2) = shape * 0x10000;
        buffer[-1] = buffer[PADDED] = 0xf5;
        background();
        emit(image, buffer - 1, FRAME + 1);
        emit(image, buffer + FRAME, PADDED - FRAME + 1);
        uint32_t scroll[6] = {WORD(0x23d60), WORD(0x23d6c), WORD(0x23d96), WORD(0x23da2),
                              WORD(0x24456) - (uintptr_t)pixels1,
                              WORD(0x2445a) - (uintptr_t)pixels2};
        emit(image, scroll, sizeof(scroll));
    }
}

static void palette_results(uint8_t *image)
{
    uint8_t *color = image + RAM;
    uint8_t *dac = image + RAM + 0x1000;
    for (unsigned i = 0; i < 768; ++i)
        color[i] = (uint8_t)(13 * i + 25);
    uint32_t registers[3];
    call_rgb8(0x48c0fb00, 256, color, registers);
    emit(image, registers, sizeof(registers));
    read_palette(dac);
    emit(image, dac, 768);
    WORD(0x2e28e) = (uintptr_t)color;
    quantize();
    call_rgb6(0x48c0fbfd, 4, color, registers);
    emit(image, registers, sizeof(registers));
    emit(image, color, 768);
    read_palette(dac);
    emit(image, dac, 768);

    reset_fade();
    emit(image, image + 0x2e26f, 22);
    const unsigned cases[][4] = {{0, 0, 0, 1}, {1, 0, 0, 0}, {1, 0, 0, 3}, {1, 1, 3, 1},
                                 {2, 0, 0, 2}, {2, 1, 59, 1}, {2, 1, 63, 1}, {2, 1, 12, 36}};
    for (unsigned i = 0; i < sizeof(cases) / sizeof(cases[0]); ++i) {
        WORD(0x2e26f) = cases[i][0];
        WORD(0x2e27f) = cases[i][1];
        image[0x2e284] = cases[i][2];
        WORD(0x14820) = cases[i][3];
        step_fade();
        emit(image, image + 0x2e26f, 22);
        read_palette(dac);
        emit(image, dac, 768);
    }
}

int check_vga(uint8_t *image)
{
    vga_result(image);
    tile_results(image);
    palette_results(image);
    return 0;
}
