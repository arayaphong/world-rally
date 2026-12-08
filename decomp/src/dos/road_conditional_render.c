#include <stdint.h>

typedef uint16_t RenderWord __attribute__((aligned(1)));
typedef uint32_t RenderDword __attribute__((aligned(1)));

enum {
    FRAME_WIDTH = 320, BACK_BUFFER = 0x665, TIMER_STEP = 0x14200,
    CAMERA_Y = 0x30ff8, SHADOW_X_PHASE = 0x45bb3, SHADOW_FRAME = 0x45bb5,
    SHADOW_X = 0x45bb7, SHADOW_Y = 0x45bb9, SHADOW_PERIOD = 0x45bbd,
    SHADOW_TICK = 0x45bbf, SHADOW_WIDTH = 0x45bc1, SHADOW_HEIGHT = 0x45bc3,
    SHADOW_OFFSETS = 0x45bc5, SHADOW_SPANS = 0x64552,
    IMPACT_ASSET = 0x64572, IMPACT_TICK = 0x64810, IMPACT_FRAME = 0x64814,
    IMPACT_X = 0x64818, IMPACT_Y = 0x6481c,
    DRIVER_X = 0x241fd, DRIVER_Y = 0x24201, DRIVER_WIDTHS = 0x24310,
    DRIVER_KIND = 0x24334, DRIVER_POSE_Y = 0x2433c, DRIVER_FRAME = 0x2433e,
    DRIVER_SIDE = 0x24340, DRIVER_OFFSETS = 0x24342, DRIVER_ASSETS = 0x64556,
};

extern void road_conditional_blit(uintptr_t code, const uint8_t *source,
                                  uint8_t *destination, uint32_t stride);

static uint16_t read16(const uint8_t *base, unsigned offset)
{
    return *(const RenderWord *)(base + offset);
}

static uint32_t read32(const uint8_t *base, unsigned offset)
{
    return *(const RenderDword *)(base + offset);
}

static void write16(uint8_t *base, unsigned offset, uint16_t value)
{
    *(RenderWord *)(base + offset) = value;
}

static void write32(uint8_t *base, unsigned offset, uint32_t value)
{
    *(RenderDword *)(base + offset) = value;
}

static uint8_t *pointer(const uint8_t *base, unsigned offset)
{
    return (uint8_t *)(uintptr_t)read32(base, offset);
}

void road_draw_shadow(uint8_t *base)
{
    int16_t period = read16(base, SHADOW_PERIOD);
    if (period == -1)
        return;

    int16_t tick = read16(base, SHADOW_TICK) + 1;
    if (tick > period)
        tick = 0;
    write16(base, SHADOW_TICK, tick);
    if (tick != 0)
        return;

    int16_t phase = -read16(base, SHADOW_X_PHASE);
    write16(base, SHADOW_X_PHASE, phase);
    unsigned frame = read16(base, SHADOW_FRAME);
    int height = read16(base, SHADOW_HEIGHT);
    const int8_t *offset = (const int8_t *)(base + SHADOW_OFFSETS + 2 * frame);
    int row = (int32_t)read32(base, CAMERA_Y) + 108 - height
              - (int16_t)read16(base, SHADOW_Y) + offset[1];
    if (row >= 0 && row <= 198) {
        int x = offset[0] + phase + (int16_t)read16(base, SHADOW_X)
                + 164 - read16(base, SHADOW_WIDTH) / 2;
        uint8_t *line = pointer(base, BACK_BUFFER) + row * FRAME_WIDTH + x;
        const uint8_t *span = pointer(base, SHADOW_SPANS) + 4 * frame * height;
        int rows = row + height <= 199 ? height : 199 - row;
        for (int i = 0; i < rows; ++i, span += 4, line += FRAME_WIDTH) {
            uint8_t *first = line + read16(span, 0);
            unsigned count = read16(span, 2);
            for (unsigned j = 0; j < count; ++j)
                first[j] = 0x3f;
        }
    }
    write16(base, SHADOW_PERIOD, UINT16_MAX);
}

/* Each COD frame pairs the pixel stream with its loaded raster routine.
   Offsets are relative to the data following the asset's frame table. */
static void draw_cod(const uint8_t *asset, unsigned entry, unsigned header,
                     uint8_t *destination, uint32_t stride)
{
    const uint8_t *pixels = asset + header + read32(asset, entry);
    uintptr_t code = (uintptr_t)(asset + header + read32(asset, entry + 4));
    road_conditional_blit(code, pixels, destination, stride);
}

void road_draw_impact(uint8_t *base)
{
    uint32_t frame = read32(base, IMPACT_FRAME);
    int x = read32(base, IMPACT_X);
    if (frame == UINT32_MAX || x < -160 || x > 160)
        return;
    int row = (int32_t)read32(base, IMPACT_Y) + 87;
    if (row < 2 || row > 199)
        return;

    uint8_t *destination = pointer(base, BACK_BUFFER) + row * FRAME_WIDTH + x + 148;
    draw_cod(pointer(base, IMPACT_ASSET), 8 * frame, 32, destination, 296);
    uint32_t tick = read32(base, IMPACT_TICK) + read32(base, TIMER_STEP);
    if ((int32_t)tick < 4) {
        write32(base, IMPACT_TICK, tick);
    } else {
        write32(base, IMPACT_TICK, 0);
        ++frame;
        write32(base, IMPACT_FRAME, (int32_t)frame < 4 ? frame : UINT32_MAX);
    }
}

void road_draw_driver(uint8_t *base)
{
    int x = read32(base, DRIVER_X);
    uint32_t kind = read32(base, DRIVER_KIND);
    unsigned frame = read16(base, DRIVER_FRAME);
    if (x < -160 || x > 160 || kind == UINT32_MAX || frame == UINT16_MAX)
        return;

    unsigned side = read16(base, DRIVER_SIDE);
    unsigned offsets = DRIVER_OFFSETS + 216 * kind + 8 * frame + 4 * side;
    x += (int16_t)read16(base, offsets) + 72;
    int row = (int32_t)read32(base, DRIVER_Y) + (int16_t)read16(base, offsets + 2)
              + (int16_t)read16(base, DRIVER_POSE_Y) + 93;
    int position = row * FRAME_WIDTH + x;
    if (position >= 59200)
        return;

    unsigned entry = 16 * (frame % 9) + (side != 0 ? 8 : 0);
    uint8_t *destination = pointer(base, BACK_BUFFER) + position;
    draw_cod(pointer(base, DRIVER_ASSETS + 4 * kind), entry, 144,
             destination, FRAME_WIDTH - read32(base, DRIVER_WIDTHS + 4 * kind));
}
