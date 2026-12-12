#include <stdint.h>

enum {
    VGA_DAC_INDEX = 0x3c8,
    VGA_DAC_DATA = 0x3c9,
    WIDTH = 320,
    HEIGHT = 200,
    CHANNELS = 3,
    PALETTE_BYTES = 256 * CHANNELS,
    TILE_EDGE = 16,
    TILE_COLUMNS = WIDTH / TILE_EDGE,
    TILE_ROWS = (HEIGHT + TILE_EDGE - 1) / TILE_EDGE,
    BACK_BUFFER = 0xc85,
    FADE_MODE = 0x2e26f,
    FADE_LATCH = 0x2e27f,
    FADE_SPEED = 0x2e283,
    FADE_SHADE = 0x2e284,
    PALETTE_SOURCE = 0x2e28e,
    FADE_DESTINATION = 0x2e29a,
    ELAPSED = 0x14820,
};

typedef uint32_t Unaligned32 __attribute__((aligned(1), may_alias));

static inline Unaligned32 *word(uint8_t *image, unsigned offset)
{
    return (Unaligned32 *)(image + offset);
}

static inline void out8(uint16_t port, uint8_t value)
{
    __asm__ volatile ("outb %b0, %w1" : : "a"(value), "Nd"(port) : "memory");
}

void intro2_copy_frame(uint8_t *target, const uint8_t *source)
{
    __builtin_memcpy(target, source, WIDTH * HEIGHT);
}

void intro2_clear_frame(uint8_t *target)
{
    __builtin_memset(target, 0, WIDTH * HEIGHT);
}

uint8_t intro2_upload_dac(unsigned first, unsigned count, const uint8_t *data, unsigned shift)
{
    uint8_t component = first;
    out8(VGA_DAC_INDEX, first);
    for (unsigned index = 0; index < CHANNELS * count; ++index) {
        component = data[index] >> shift;
        out8(VGA_DAC_DATA, component);
    }
    return component;
}

void intro2_quantize_palette(uint8_t *image)
{
    uint8_t *colors = (uint8_t *)(uintptr_t)*word(image, PALETTE_SOURCE);
    for (unsigned index = 0; index < PALETTE_BYTES; ++index)
        colors[index] >>= 2;
}

void intro2_reset_fade(uint8_t *image)
{
    for (unsigned offset = FADE_MODE; offset <= FADE_LATCH; offset += 4)
        *word(image, offset) = 0;
    image[FADE_SPEED] = 4;
}

void intro2_step_fade(uint8_t *image)
{
    unsigned mode = *word(image, FADE_MODE);
    if (!mode)
        return;

    const int darken = mode == 2;
    uint8_t shade = image[FADE_SHADE];
    if (*word(image, FADE_LATCH) != 1) {
        *word(image, FADE_LATCH) = 1;
        shade = darken ? 0 : 63;
    }
    /* The legacy counter wraps in eight bits and compares as signed.
       Reaching the endpoint keeps the effect active until it overshoots. */
    const uint8_t step = image[FADE_SPEED] * *word(image, ELAPSED);
    shade = darken ? shade + step : shade - step;
    if (darken ? (int8_t)shade > 63 : (int8_t)shade < 0) {
        shade = darken ? 63 : 0;
        *word(image, FADE_MODE) = 0;
        *word(image, FADE_LATCH) = 0;
    }
    image[FADE_SHADE] = shade;
    const uint8_t *colors = (const uint8_t *)(uintptr_t)*word(image, PALETTE_SOURCE);
    uint8_t *faded = image + FADE_DESTINATION;
    for (unsigned index = 0; index < PALETTE_BYTES; ++index) {
        const uint8_t result = colors[index] - shade;
        faded[index] = (int8_t)result < 0 ? 0 : result;
    }
    intro2_upload_dac(0, 256, faded, 0);
}

/* Two equally sized indexed layers. Each tile selects an opaque source,
   using the mask and the already expanded, scrollable textures supplied
   by the caller. The last tile row occupies the back buffer's padding. */
void intro2_copy_background(uint8_t *image)
{
    uint8_t *dest = (uint8_t *)(uintptr_t)*word(image, BACK_BUFFER);
    const uint8_t *tiles = image + 0x23dcc;
    const unsigned stride[] = {*word(image, 0x23d78), *word(image, 0x23dae)};
    const uint8_t *layer[] = {
        (const uint8_t *)(uintptr_t)(*word(image, 0x23d84)
            + ((int32_t)*word(image, 0x23d60) >> 16)
            + stride[0] * ((int32_t)*word(image, 0x23d6c) >> 16)),
        (const uint8_t *)(uintptr_t)(*word(image, 0x23dba)
            + ((int32_t)*word(image, 0x23d96) >> 16)
            + stride[1] * ((int32_t)*word(image, 0x23da2) >> 16)),
    };
    for (unsigned tile_y = 0; tile_y < TILE_ROWS; ++tile_y) {
        unsigned tile_x = 0;
        unsigned selected = tiles[0] != 0;
        do {
            unsigned next = tile_x + 1;
            while (next < TILE_COLUMNS && tiles[next] == selected)
                ++next;
            const unsigned x = tile_x * TILE_EDGE;
            const unsigned dwords = (next - tile_x) * (TILE_EDGE / 4);
            for (unsigned y = 0; y < TILE_EDGE; ++y) {
                uint8_t *row = dest + y * WIDTH + x;
                const uint8_t *pixels = layer[selected] + y * stride[selected] + x;
                unsigned count = dwords;
                __asm__ volatile ("rep movsl" : "+D"(row), "+S"(pixels), "+c"(count) : : "memory");
            }
            tile_x = next;
            selected ^= 1;
        } while (tile_x < TILE_COLUMNS);
        tiles += TILE_COLUMNS;
        dest += TILE_EDGE * WIDTH;
        layer[0] += TILE_EDGE * stride[0];
        layer[1] += TILE_EDGE * stride[1];
    }
    *word(image, 0x24456) = (uintptr_t)layer[0];
    *word(image, 0x2445a) = (uintptr_t)layer[1];
}
