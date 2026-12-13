#include <stdint.h>

#include "road_opponent_state.h"

typedef uint16_t LeWord __attribute__((aligned(1)));

struct HudRegisters {
    uint32_t edi, esi, ebp, esp, ebx, edx, ecx, eax;
};

enum {
    PITCH = 320, FRAMEBUFFER = 0x665,
    FONT = 0x14389, FONT_WIDTH = 0x1438d, GLYPH_VARIANT = 0x14391,
    TEXT_FONT = 0x14628, SPEED_FONT = 0x1aa74, RANK_FONT = 0x1b938,
    TEXT_COLOR = 0x63, SPEED_COLOR = 0x0b, RANK_COLOR = 0x16,
    RANK = 0x6806c, TOTAL_TICKS = 0x6806e, LAP_TICKS = 0x68072, BEST_TICKS = 0x68076,
    CLOCK = 0x14200, BEST_FLASH = 0x49dc5, BEST_STATE = 0x5bc13,
    SPEED = 0x68068, CREDIT_COUNTER = 0x2499c, SPEED_UNIT = 0x4a0be, CREDIT_LABEL = 0x49f6d,
    TOTAL_LABEL = 0x4998e, TOTAL_SEPARATORS = 0x499d7, LAP_LABEL = 0x49afe,
    LAP_SEPARATORS = 0x49b49, BEST_LABEL = 0x49c70, BEST_SEPARATORS = 0x49cdd,
    RANK_ICON = 0x4a0c0, TRACK_POSITION = 0x684d8, MINIMAP_ARGUMENT = 0x4a0b8,
    CAR_FINISH_RANK = 0xe4, PLAYER = 2,
    CAR_LATERAL = 0x44, CAMERA_LATERAL = 0x30ff4, NEARBY_STATE = 0x5bc11,
    CAR_NAME_INDEX = 0xb6, DRIVER_NAMES = 0x470f1, DRIVER_MARKER = 0x470ee,
};

extern void road_hud_text(const uint8_t *text, uint8_t *pixels);
extern void road_hud_number(int32_t value, unsigned digits, uint8_t *pixels);
extern void road_hud_glyph(struct HudRegisters *registers, const uint8_t *data,
                           const uint8_t *draw, uint8_t *pixels, unsigned row_skip);

static uint32_t read32(const uint8_t *base, unsigned offset)
{
    return *(const LeDword *)(base + offset);
}

static uint16_t read16(const uint8_t *base, unsigned offset)
{
    return *(const LeWord *)(base + offset);
}

static void write32(uint8_t *base, unsigned offset, uint32_t value)
{
    *(LeDword *)(base + offset) = value;
}

static void use_font(uint8_t *base, unsigned table, unsigned width, unsigned color)
{
    write32(base, FONT, (uintptr_t)(base + table));
    write32(base, FONT_WIDTH, width);
    write32(base, GLYPH_VARIANT, color);
}

static void draw_clock(uint8_t *base, uint8_t *pixels, unsigned row, unsigned separators,
                       unsigned ticks_address, struct HudRegisters *registers)
{
    road_hud_text(base + separators, pixels + row * PITCH + 4);
    int32_t ticks = read32(base, ticks_address);
    int32_t seconds = ticks / 70;
    uint32_t fraction = ((uint32_t)(ticks % 70) * 0x16db6u) >> 16;
    road_hud_number(fraction, 2, pixels + row * PITCH + 52);
    road_hud_number(seconds % 60, 2, pixels + row * PITCH + 28);
    road_hud_number(seconds / 60, 2, pixels + row * PITCH + 4);

    registers->eax = seconds / 60;
    registers->edx = seconds % 60;
    registers->ebx = 60;
}

void road_hud_draw_rank(uint8_t *base, struct HudRegisters *registers)
{
    const uint8_t *position = (const void *)(uintptr_t)read32(base, TRACK_POSITION);
    write32(base, MINIMAP_ARGUMENT, 4u * read16(position, 0));

    uint8_t *pixels = (void *)(uintptr_t)read32(base, FRAMEBUFFER);
    unsigned rank = read16(base, RANK);
    use_font(base, RANK_FONT, 32, RANK_COLOR);
    road_hud_number(rank, 1, pixels + 6 * PITCH + 269);

    const uint8_t *font = base + RANK_FONT;
    const uint8_t *entry = font + base[RANK_ICON] * 8u;
    unsigned variant_offset = RANK_COLOR * 8u;
    registers->eax = rank;
    road_hud_glyph(registers, font + read32(entry, 0) + variant_offset,
                   font + read32(entry, 4) + variant_offset, pixels + 3 * PITCH + 144, PITCH - 32);

    use_font(base, TEXT_FONT, 8, TEXT_COLOR);
    road_hud_text(base + TOTAL_LABEL, pixels + 6 * PITCH + 4);
    draw_clock(base, pixels, 16, TOTAL_SEPARATORS, TOTAL_TICKS, registers);
    road_hud_text(base + LAP_LABEL, pixels + 25 * PITCH + 4);
    draw_clock(base, pixels, 34, LAP_SEPARATORS, LAP_TICKS, registers);
    road_hud_text(base + BEST_LABEL, pixels + 43 * PITCH + 4);

    uint32_t countdown = read32(base, BEST_FLASH);
    if ((int32_t)countdown > 0) {
        uint32_t elapsed = read32(base, CLOCK);
        write32(base, BEST_FLASH, countdown - elapsed);
        registers->eax = elapsed;
        if ((int16_t)read16(base, BEST_STATE) <= -4)
            return;
    }
    draw_clock(base, pixels, 52, BEST_SEPARATORS, BEST_TICKS, registers);
}

static void draw_nearby_drivers(uint8_t *base, uint8_t *pixels, struct HudRegisters *registers)
{
    const uint8_t *car = base + CAR_TABLE;
    for (unsigned left = CARS; left; --left, car += CAR_BYTES) {
        if ((read32(car, CAR_FLAGS) & PLAYER) && read32(car, CAR_FINISH_RANK) != UINT32_MAX) {
            registers->esi = (uintptr_t)car;
            registers->ecx = left;
            return;
        }
    }

    const struct Rank *rank = (const void *)(base + RANKING);
    unsigned place = read16(base, RANK);
    registers->ecx = 0;
    /* ROAD's live and finish ranks are zero-based eight-car positions. */
    if (place >= CARS)
        return;
    int32_t progress = rank[place].progress;
    registers->ebp = progress;
    for (unsigned next = place + 1; ; ++next) {
        registers->esi = (uintptr_t)(rank + next);
        if (next == CARS)
            return;

        uint32_t behind = rank[next].progress;
        registers->ebx = behind + 128;
        if ((int32_t)registers->ebx < progress)
            return;
        registers->ebx = behind + 10;
        if ((int32_t)registers->ebx > progress || (int16_t)read16(base, NEARBY_STATE) < 0)
            continue;

        car = rank[next].car;
        registers->ebx = (uintptr_t)car;
        int32_t x = read32(car, CAR_LATERAL) + read32(base, CAMERA_LATERAL) + 140u;
        if (x < 0)
            x = 0;
        if (x > 280)
            x = 280;
        uint8_t *label = pixels + 182 * PITCH + x;
        road_hud_text(base + DRIVER_NAMES + read16(car, CAR_NAME_INDEX) * 6u, label);
        uint8_t *marker = label + 8 * PITCH + 12;
        road_hud_text(base + DRIVER_MARKER, marker);
        registers->eax = (uintptr_t)(base + DRIVER_MARKER);
        registers->edi = (uintptr_t)marker;
    }
}

void road_hud_draw_speed(uint8_t *base, struct HudRegisters *registers)
{
    uint8_t *pixels = (void *)(uintptr_t)read32(base, FRAMEBUFFER);
    use_font(base, SPEED_FONT, 16, SPEED_COLOR);
    road_hud_number(read32(base, SPEED), 3, pixels + 176 * PITCH + 248);
    uint8_t *unit = pixels + 176 * PITCH + 298;
    road_hud_text(base + SPEED_UNIT, unit);
    registers->edi = (uintptr_t)unit;

    use_font(base, TEXT_FONT, 8, TEXT_COLOR);
    road_hud_text(base + CREDIT_LABEL, pixels + 181 * PITCH + 8);
    registers->eax = ~read32(base, CREDIT_COUNTER);
    road_hud_number(registers->eax, 1, pixels + 180 * PITCH + 44);
    draw_nearby_drivers(base, pixels, registers);
}
