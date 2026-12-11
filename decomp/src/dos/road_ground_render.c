#include "road_ground_render.h"

enum {
    TRACK_POSITION = 0x684f2, TRACK_END = 0x684f6, TRACK_START = 0x684fe,
    VIEW_DISTANCE = 0x481d4, TRACK_SCALE = 0x31228, SCALE_CURSOR = 0x310a4,
    EDGE_CURSOR = 0x54318, DISTANCE = 0x30fd2, SEGMENT_LENGTH = 0x30fd6,
    LATERAL_ADJUSTMENT = 0x30fde, TEXTURE_STEP = 0x5430c, PIXEL_STEP = 0x54310,
    SPAN_COLOR = 0x54314, LE_PIXEL_LOOP = 0x537c6, TEXTURE_MODE = 0x531b5,
    SEGMENT_BYTES = 64, PROJECTION_SCALE = 51200,
    TEXTURE_BYTES = 0x5000, TEXTURE_STRIDE = 640, LAST_TEXTURE = 23,
};

extern uint32_t road_raster_textured_span(uintptr_t entry, uint8_t *destination,
                                         const uint8_t *source, unsigned texture_stride,
                                         uint32_t pixel_step);

static uint32_t swap_halves(uint32_t value)
{
    return (value << 16) | (value >> 16);
}

static int32_t project(int32_t coordinate, int32_t distance)
{
    return (int32_t)((uint32_t)coordinate << 6) / distance;
}

static const uint8_t *next_section(uint8_t *base, const uint8_t *section)
{
    const uint8_t *next = section + ROW_BYTES;
    return next < ground_pointer(base, TRACK_END) ? next : base + TRACK_START;
}

static void emit_road_rows(uint8_t *base, const uint8_t *section, int32_t near_distance,
                           int32_t length, const uint8_t *scale, struct GroundRegisters *regs)
{
    const uint8_t *next = next_section(base, section);
    int32_t rise = ground_read32(base, SKY_SLOPE);
    int32_t height = ground_read32(base, CAMERA_Y);
    int32_t near_height = height - (int16_t)ground_read16(section, 2);
    int32_t far_height = height - (int16_t)ground_read16(next, 2);
    int32_t blend = (int32_t)((uint32_t)(far_height - near_height) << 16);
    blend = (int32_t)((int64_t)blend * (SEGMENT_BYTES - length) / SEGMENT_BYTES) >> 16;
    near_height += blend + ((rise * (near_distance - SEGMENT_BYTES)) >> 16);
    far_height += (rise * (near_distance - SEGMENT_BYTES + length)) >> 16;

    int32_t far_distance = near_distance + length;
    int32_t limit = ground_read32(base, VIEW_DISTANCE);
    int32_t capped_distance = far_distance < limit ? far_distance : limit - 1;
    int32_t near_y = project(near_height, near_distance);
    int32_t far_y = project(far_height, capped_distance);
    uint8_t *edge = ground_pointer(base, EDGE_CURSOR);
    int16_t bottom = far_y + 101;
    int16_t previous = ground_read16(edge - 4, 0);
    ground_write16(edge, 0, bottom <= previous ? bottom : previous);
    ground_write16(edge, 2, capped_distance);
    ground_write32(base, EDGE_CURSOR, (uintptr_t)(edge + 4));
    regs->edx = (uint32_t)bottom;
    regs->ebx = far_y;
    if (near_y <= far_y || near_y < -100 || far_y > 99)
        return;

    int32_t height_rows = near_y - far_y;
    int32_t near_width = PROJECTION_SCALE / near_distance;
    int32_t far_width = PROJECTION_SCALE / capped_distance;
    uint32_t width_delta = swap_halves(near_width - far_width) / (unsigned)height_rows;
    uint32_t width = swap_halves(near_width);
    int32_t lateral = ground_read32(base, CAMERA_X);
    int32_t near_center = project(lateral, near_distance) + 160;
    int32_t far_center = project(lateral, far_distance) + 160;
    int32_t center_delta = (int32_t)swap_halves(near_center - far_center) / height_rows;
    uint32_t center = swap_halves(near_center);
    uint8_t *rows = base + ROW_TABLE;
    uint8_t *record = rows + (near_y + 100) * ROW_BYTES;

    for (int32_t i = 0; i < height_rows; ++i, record -= ROW_BYTES) {
        struct RoadRow *row = (void *)record;
        if (row->surface[0] == UINT16_MAX) {
            for (unsigned k = 0; k < 3; ++k)
                row->surface[k] = ground_read16(section, 4 + 2 * k);
            row->width = width >> 16;
            int32_t depth = PROJECTION_SCALE / row->width;
            int32_t shade = (depth - SEGMENT_BYTES) / -160 + 3;
            row->shade = shade > 0 ? shade : 0;
            int32_t remainder = depth - near_distance + SEGMENT_BYTES - length;
            if (remainder > 63)
                remainder = 63;
            row->texture_row = (uint32_t)remainder >> 1;
            const uint8_t *sample = scale + (remainder - (SEGMENT_BYTES - length)) * 2;
            int32_t offset = (int16_t)ground_read16(sample, 0)
                           + (int16_t)ground_read16(base, LATERAL_ADJUSTMENT);
            row->left = project(offset, depth) + ((int32_t)center >> 16) - (row->width >> 1);
        }
        width -= width_delta;
        center -= center_delta;
        if (record <= rows + ROW_BYTES || record > rows + ROAD_ROWS * ROW_BYTES)
            ground_write16(record - 12, 0, UINT16_MAX);
    }
    regs->edi = (uintptr_t)record;
    regs->ebx = width;
    regs->edx = center_delta;
    regs->ecx = 0;
}

void road_prepare_rows(uint8_t *base, struct GroundRegisters *regs)
{
    uint8_t *rows = base + ROW_TABLE;
    ground_write32(base, EDGE_CURSOR, (uintptr_t)(base + EDGE_TABLE));
    for (unsigned i = 0; i < ROAD_ROWS; ++i)
        ground_write16(rows, i * ROW_BYTES, UINT16_MAX);
    ground_write16(base, LATERAL_ADJUSTMENT, 0);
    const uint8_t *section = ground_pointer(base, TRACK_POSITION);
    const uint8_t *scale = base + TRACK_SCALE;
    int32_t distance = SEGMENT_BYTES;
    int32_t length = SEGMENT_BYTES - ground_read32(base, CAMERA_SUBROW);
    int32_t limit = ground_read32(base, VIEW_DISTANCE) - SEGMENT_BYTES;
    regs->ecx = 0;
    regs->edi = (uintptr_t)rows;
    do {
        ground_write32(base, DISTANCE, distance);
        ground_write32(base, SEGMENT_LENGTH, length);
        ground_write32(base, SCALE_CURSOR, (uintptr_t)scale);
        emit_road_rows(base, section, distance, length, scale, regs);
        section = next_section(base, section);
        distance += length;
        scale += length * 2;
        length = SEGMENT_BYTES;
    } while (distance < limit);
    ground_write32(base, DISTANCE, distance);
    ground_write32(base, SCALE_CURSOR, (uintptr_t)scale);
    regs->eax = limit;
    regs->esi = (uintptr_t)section;
    regs->ebp = distance;
}

static uint8_t *texture_for(uint8_t *base, const struct RoadRow *row, unsigned column)
{
    uint8_t *texture = ground_pointer(base, ROAD_TEXTURES) + row->surface[column] * TEXTURE_BYTES;
    ground_write32(base, SPAN_COLOR, *texture * 0x01010101u);
    return texture + row->texture_row * TEXTURE_STRIDE;
}

static void draw_span(uint8_t *base, uint8_t *pixels, const uint8_t *texture, int32_t left,
                      unsigned width, uint32_t step, uint32_t pixel_step, uint32_t *last)
{
    int32_t right = left + width;
    if (left >= SCREEN_WIDTH || right <= 0)
        return;
    if (right > SCREEN_WIDTH)
        right = SCREEN_WIDTH;
    if (left < 0) {
        texture += (step * (uint32_t)-left) >> 16;
        left = 0;
    }
    unsigned count = right - left;
    if (ground_read32(base, TEXTURE_MODE) == 0) {
        uint32_t shade = (pixel_step & 255) * 0x01010101u;
        uint32_t color = ground_read32(base, SPAN_COLOR) + shade;
        unsigned i = 0;
        for (; i + 4 <= count; i += 4)
            ground_write32(pixels + left, i, color);
        for (; i < count; ++i)
            pixels[left + i] = color;
        *last = color;
        return;
    }
    /* LE enters a 9-byte-per-pixel instruction sequence through EAX. Its
       address supplies the initial fraction for the first ADC on the texture. */
    uintptr_t entry = (uintptr_t)(base + LE_PIXEL_LOOP) + 9 * (SCREEN_WIDTH - count);
    *last = road_raster_textured_span(entry, pixels + left, texture, step >> 16, pixel_step);
}

void road_draw_surface(uint8_t *base, struct GroundRegisters *regs)
{
    const struct RoadRow *rows = (const void *)(base + ROW_TABLE);
    uint8_t *pixels = ground_pointer(base, FRAMEBUFFER);
    for (unsigned y = 0; y < ROAD_ROWS; ++y, pixels += SCREEN_WIDTH) {
        const struct RoadRow *row = &rows[y];
        if (row->surface[0] == UINT16_MAX)
            continue;
        uint32_t step = 0x2800000u / row->width;
        uint32_t pixel_step = (step << 16) | row->shade;
        ground_write32(base, TEXTURE_STEP, step);
        ground_write32(base, PIXEL_STEP, pixel_step);
        int32_t start = row->left;
        while (start > 0)
            start -= (int16_t)row->width;
        if ((int16_t)start != row->left) {
            const uint8_t *texture = texture_for(base, row, 0);
            do {
                if ((int16_t)row->surface[0] <= LAST_TEXTURE)
                    draw_span(base, pixels, texture, start, row->width, step, pixel_step, &regs->eax);
                start += (int16_t)row->width;
            } while ((int16_t)start < row->left);
        }
        uint8_t *texture = texture_for(base, row, 1);
        if ((int16_t)row->surface[1] <= LAST_TEXTURE)
            draw_span(base, pixels, texture, start, row->width, step, pixel_step, &regs->eax);
        texture = texture_for(base, row, 2);
        regs->esi = (uintptr_t)texture;
        if ((int16_t)row->surface[2] <= LAST_TEXTURE)
            while ((start += (int16_t)row->width) < SCREEN_WIDTH)
                draw_span(base, pixels, texture, start, row->width, step, pixel_step, &regs->eax);
        regs->ebp = start;
    }
    regs->ebx = (uintptr_t)(rows + ROAD_ROWS);
    regs->edi = (uintptr_t)pixels;
    regs->ecx = 0;
}
