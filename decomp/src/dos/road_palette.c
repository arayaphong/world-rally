#include <stdint.h>

typedef uint16_t PaletteWord __attribute__((aligned(1)));
typedef uint32_t PaletteDword __attribute__((aligned(1)));

enum {
    VGA_ADDRESS = 0xa0000, FRAME_BYTES = 320 * 200, PALETTE_BYTES = 256 * 3,
    READ_INDEX = 0x3c7, WRITE_INDEX = 0x3c8, DAC_DATA = 0x3c9, VGA_STATUS = 0x3da,
    DATA_BASE = 0x155, BACK_BUFFER = 0x665, TIMER_STEP = 0x14200, TRACK_TICKS = 0x5294e,
    EXIT_TICKS = 0x593e2, EXIT_STATE = 0x59552, WORK_PALETTE = 0x595cc,
    RACE_PALETTE = 0x598cc, TRACK_COLOR_MODE = 0x5bc11, TRACK_ASSET = 0x64546,
};

static uint16_t read16(const uint8_t *base, unsigned offset)
{
    return *(const PaletteWord *)(base + offset);
}

static uint32_t read32(const uint8_t *base, unsigned offset)
{
    return *(const PaletteDword *)(base + offset);
}

static void write32(uint8_t *base, unsigned offset, uint32_t value)
{
    *(PaletteDword *)(base + offset) = value;
}

static uint8_t in8(uint16_t port)
{
    uint8_t value;
    __asm__ volatile("inb %w1, %0" : "=a"(value) : "d"(port));
    return value;
}

static void out8(uint16_t port, uint8_t value)
{
    __asm__ volatile("outb %0, %w1" : : "a"(value), "d"(port));
}

void road_palette_wait_retrace(void)
{
    if (in8(VGA_STATUS) & 8) {
        while (!(in8(VGA_STATUS) & 8)) {
        }
    }
    while (!(in8(VGA_STATUS) & 8)) {
    }
}

/* Submit the current color first. The decreased value belongs to the next
   update, including when the final update writes a black palette. */
__attribute__((noipa))
void road_palette_fade_step(uint8_t *palette, uint8_t step)
{
    out8(WRITE_INDEX, 0);
    for (unsigned i = 0; i < PALETTE_BYTES; ++i) {
        uint8_t color = palette[i];
        out8(DAC_DATA, color);
        uint8_t reduced = color - step;
        palette[i] = (int8_t)reduced < 0 ? 0 : reduced;
    }
}

void road_palette_enter(uint8_t *base)
{
    uint8_t *palette = base + WORK_PALETTE;
    for (unsigned color = 0; color < 256; ++color) {
        out8(READ_INDEX, color);
        palette[3 * color] = in8(DAC_DATA);
        palette[3 * color + 1] = in8(DAC_DATA);
        palette[3 * color + 2] = in8(DAC_DATA);
    }
    for (unsigned frame = 0; frame < 64; ++frame) {
        road_palette_wait_retrace();
        road_palette_fade_step(palette, 1);
    }
}

void road_palette_setup(uint8_t *base)
{
    road_palette_wait_retrace();
    void *vga = (void *)(uintptr_t)(VGA_ADDRESS - read32(base, DATA_BASE));
    void *buffer = (void *)(uintptr_t)read32(base, BACK_BUFFER);
    __builtin_memset(vga, 0, FRAME_BYTES);
    __builtin_memset(buffer, 0, FRAME_BYTES);

    road_palette_wait_retrace();
    out8(WRITE_INDEX, 0);
    for (unsigned i = 0; i < PALETTE_BYTES; ++i)
        out8(DAC_DATA, base[RACE_PALETTE + i]);
}

void road_palette_seed(uint8_t *base)
{
    __builtin_memcpy(base + WORK_PALETTE, base + RACE_PALETTE, PALETTE_BYTES);
}

int road_palette_exit_tick(uint8_t *base)
{
    if (read16(base, EXIT_STATE) == 0)
        return 0;
    uint32_t step = read32(base, TIMER_STEP);
    int32_t elapsed = read32(base, EXIT_TICKS) + step;
    write32(base, EXIT_TICKS, elapsed);
    if (elapsed >= 280)
        return 1;
    if (elapsed >= 200)
        road_palette_fade_step(base + WORK_PALETTE, step);
    return 0;
}

void road_palette_track(const uint8_t *base)
{
    const uint8_t *colors = (const uint8_t *)(uintptr_t)(read32(base, TRACK_ASSET) - 192);
    int red_only = (int16_t)read16(base, TRACK_TICKS) >= 16 && (int16_t)read16(base, TRACK_COLOR_MODE) >= 0;
    out8(WRITE_INDEX, 192);
    for (unsigned color = 0; color < 32; ++color, colors += 3) {
        out8(DAC_DATA, colors[0]);
        out8(DAC_DATA, red_only ? 0 : colors[1]);
        out8(DAC_DATA, red_only ? 0 : colors[2]);
    }
}
