#include <stdint.h>

typedef uint16_t LeWord __attribute__((aligned(1)));
typedef uint32_t LeDword __attribute__((aligned(1)));

struct SavedRegisters {
    uint32_t edi, esi, ebp, esp, ebx, edx, ecx, eax;
};

enum {
    FRAMEBUFFER = 0x665, PITCH = 320,
    LAP = 0x68060, LAP_LIMIT = 0x5954e,
    FONT = 0x14389, FONT_WIDTH = 0x1438d, GLYPH_VARIANT = 0x14391,
    TEXT_FONT = 0x14628, NUMBER_FONT = 0x16c18,
    LAP_LABEL = 0x49e09, LAP_SEPARATOR = 0x4a0bc,
};

extern void road_lap_draw_text(const uint8_t *text, uint8_t *pixels);
extern void road_lap_draw_digit(unsigned value, uint8_t *pixels);

static void use_font(uint8_t *base, unsigned table, unsigned variant)
{
    *(LeDword *)(base + FONT) = (uintptr_t)(base + table);
    *(LeDword *)(base + FONT_WIDTH) = 8;
    *(LeDword *)(base + GLYPH_VARIANT) = variant;
}

void road_hud_draw_lap(uint8_t *base, struct SavedRegisters *registers)
{
    uint8_t *pixels = (void *)(uintptr_t)*(const LeDword *)(base + FRAMEBUFFER);
    use_font(base, TEXT_FONT, 0x63);
    road_lap_draw_text(base + LAP_LABEL, pixels + 74 * PITCH + 24);

    uint16_t lap = *(const LeWord *)(base + LAP);
    uint16_t limit = *(const LeWord *)(base + LAP_LIMIT);
    if ((int16_t)lap > (int16_t)limit)
        lap = limit;
    use_font(base, NUMBER_FONT, 0x0b);
    road_lap_draw_digit(lap, pixels + 83 * PITCH + 24);
    uint8_t *separator = pixels + 83 * PITCH + 32;
    road_lap_draw_text(base + LAP_SEPARATOR, separator);

    limit = *(const LeWord *)(base + LAP_LIMIT);
    use_font(base, NUMBER_FONT, 0x0b);
    road_lap_draw_digit(limit, pixels + 83 * PITCH + 40);

    /* The minimap continuation inherits the last number and separator position. */
    registers->eax = limit;
    registers->edi = (uintptr_t)separator;
}
