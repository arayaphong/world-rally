#include <stdint.h>

#include "road_opponent_state.h"

typedef uint16_t LeWord __attribute__((aligned(1)));

struct HudRegisters {
    uint32_t edi, esi, ebp, esp, ebx, edx, ecx, eax;
};

enum {
    PITCH = 320, FRAMEBUFFER = 0x665,
    MAP_CODE = 0x4a31e, MAP_POSITIONS = 0x4b51e,
    MAP_X = 224, MAP_Y = 60, MAP_WIDTH = 96, CAR_DISTANCE = 0x24,
    TRACK_POSITION = 0x684d8, MINIMAP_ARGUMENT = 0x4a0b8,
    HUMAN_MARKER = 0x4a30c, CAR_MARKERS = 0x4a30e, MARKER_INSET = 2 * PITCH + 2,
    NOTICE_CURSOR = 0x4a189, NOTICES = 0x4a18d,
    FONT = 0x14389, FONT_WIDTH = 0x1438d, GLYPH_VARIANT = 0x14391,
    TEXT_FONT = 0x14628, MESSAGE_FONT = 0x174bc, ICON_FONT = 0x1b938,
};

extern void road_scene_text(const uint8_t *text, uint8_t *pixels);
extern void road_scene_copy_outline(struct HudRegisters *registers, const uint8_t *colors,
                                    const uint8_t *copy, uint8_t *pixels, unsigned row_skip);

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

static void use_font(uint8_t *base, unsigned table, unsigned width, unsigned variant)
{
    write32(base, FONT, (uintptr_t)(base + table));
    write32(base, FONT_WIDTH, width);
    write32(base, GLYPH_VARIANT, variant);
}

void road_hud_draw_minimap(uint8_t *base, struct HudRegisters *registers)
{
    const uint8_t *track = (const void *)(uintptr_t)read32(base, TRACK_POSITION);
    uint32_t argument = 4u * read16(track, 0);
    write32(base, MINIMAP_ARGUMENT, argument);

    uint8_t *pixels = (void *)(uintptr_t)read32(base, FRAMEBUFFER);
    uint8_t *map = pixels + MAP_Y * PITCH + MAP_X;
    const uint8_t *asset = base + MAP_CODE;
    const uint8_t *body = asset + 8;
    road_scene_copy_outline(registers, body + read32(asset, 0), body + read32(asset, 4),
                            map, PITCH - MAP_WIDTH);

    const uint8_t *car = base + CAR_TABLE;
    const uint8_t *marker = base + CAR_MARKERS;
    /* Each slot has its own marker code. The last human-controlled slot is
       drawn after all other cars, including when their positions coincide. */
    for (unsigned slot = 0; slot < CARS; ++slot, car += CAR_BYTES, marker += 2) {
        int32_t distance = read32(car, CAR_DISTANCE);
        const uint8_t *position = base + MAP_POSITIONS + (distance / 64) * 2;
        uint8_t *point = map + position[1] * PITCH + position[0];
        registers->eax = read32(car, CAR_FLAGS);
        if (registers->eax & HUMAN_CONTROL) {
            registers->ebp = (uintptr_t)point;
        } else {
            use_font(base, TEXT_FONT, 8, 0x63);
            road_scene_text(marker, point - MARKER_INSET);
        }
    }
    uint8_t *human = (void *)(uintptr_t)registers->ebp;
    use_font(base, TEXT_FONT, 8, 0x63);
    road_scene_text(base + HUMAN_MARKER, human - MARKER_INSET);

    registers->edi = (uintptr_t)(human - MARKER_INSET);
    registers->esi = (uintptr_t)car;
    registers->ebx = (uintptr_t)marker;
    registers->edx = argument;
    registers->ecx = 0;
}

void road_hud_draw_notices(uint8_t *base, struct HudRegisters *registers)
{
    const uint8_t *cursor = base + NOTICES;
    unsigned count = (read32(base, NOTICE_CURSOR) - (uintptr_t)cursor) / 4u;
    for (unsigned i = 0; i < count; ++i, cursor += 4) {
        const uint8_t *notice = (const void *)(uintptr_t)read32(cursor, 0);
        switch (read16(notice, 0)) {
        case 0:
            use_font(base, MESSAGE_FONT, 16, 0x2b);
            break;
        case 1:
            use_font(base, TEXT_FONT, 8, 0x63);
            break;
        case 2:
            use_font(base, ICON_FONT, 32, 0x16);
            break;
        }
        uint8_t *pixels = (void *)(uintptr_t)read32(base, FRAMEBUFFER);
        pixels += read16(notice, 4) * PITCH + read16(notice, 2);
        const uint8_t *text = notice + 6;
        road_scene_text(text, pixels);
        registers->eax = (uintptr_t)text;
        registers->edi = (uintptr_t)pixels;
    }
    registers->esi = (uintptr_t)cursor;
    registers->ecx = 0;
    write32(base, NOTICE_CURSOR, (uintptr_t)(base + NOTICES));
}
