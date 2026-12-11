#include "road_ground_render.h"

enum {
    ROW_CURSOR = 0x30614, SKY_ORIGIN_Y = 0x30618, OVERLAY = 0x3061c, BACKGROUND = 0x30620,
    OVERLAY_MOTION = 0x30624, BACKGROUND_MOTION = 0x30628,
    OVERLAY_FRACTION = 0x30634, BACKGROUND_FRACTION = 0x30638,
    DESTINATION = 0x30644, OVERLAY_COPY = 0x30648, SCREEN_PITCH = 0x3064c,
    ROW_COUNT = 0x30650, OVERLAY_X = 0x30654, OVERLAY_X_FRACTION = 0x30658,
    OVERLAY_Y = 0x3065c, BACKGROUND_COPY = 0x30660, BACKGROUND_WIDTH = 0x30664,
    BACKGROUND_HEIGHT = 0x30668, BACKGROUND_X = 0x3066c, BACKGROUND_X_FRACTION = 0x30670,
    BACKGROUND_Y = 0x30674, WRAP_WIDTH = 0x30678, BACKGROUND_Y_REMAINING = 0x3067c,
    OVERLAY_WIDTH = 0x30680, OVERLAY_HEIGHT = 0x30684, OVERLAY_INDEX = 0x30688,
    REPEAT_TOP = 0x309ac, OVERLAY_ROW_HEADER = 20, TERMINAL_RUN = 0x3fff, FIRST_SKY_SURFACE = 24,
};

struct SkySpan {
    const uint8_t *origin;
    const uint8_t *cursor;
    unsigned remaining;
    unsigned opaque;
    unsigned terminal;
};

static unsigned run_width(const uint8_t *run)
{
    return ground_read32(run, 0) >> 16;
}

/* Maintains the compressed row's cached cursor as the camera moves horizontally. */
static void seek_overlay(uint8_t *row, int32_t x)
{
    int32_t previous = ground_read32(row, 16);
    int32_t delta = x - previous;
    if (delta == 0)
        return;
    uint8_t *runs = row + OVERLAY_ROW_HEADER;
    uint32_t offset = ground_read32(row, 4);
    int32_t left = ground_read32(row, 8);
    if (delta > 0) {
        while (left + delta > (int32_t)run_width(runs + offset)) {
            delta += left - run_width(runs + offset);
            if (offset == 0) {
                left = run_width(runs);
                delta = 0;
                row[12] = row[13];
                break;
            }
            row[12] = ~row[12];
            offset -= 4 + (row[12] ? ground_read16(runs + offset, 0) : 0);
            left = 0;
        }
        left += delta;
    } else if (x < 0) {
        if (previous > 0)
            delta = x;
        while (left + delta <= 0) {
            delta += left;
            row[12] = ~row[12];
            offset += 4 + (row[12] ? 0 : run_width(runs + offset));
            left = run_width(runs + offset);
        }
        left += delta;
    }
    ground_write32(row, 4, offset);
    ground_write32(row, 8, left);
    ground_write32(row, 16, x);
}

static void load_span(struct SkySpan *span, unsigned left)
{
    unsigned length = run_width(span->cursor);
    span->cursor += 4;
    if (span->opaque)
        span->cursor += length - left;
    span->terminal = !span->opaque && left >= TERMINAL_RUN;
    span->remaining = span->terminal ? left - TERMINAL_RUN : left;
}

static void next_span(struct SkySpan *span)
{
    if (span->terminal) {
        span->cursor = span->origin;
        span->opaque = span->origin[-7];
    } else {
        span->opaque = !span->opaque;
    }
    load_span(span, run_width(span->cursor));
}

static void paint_sky(uint8_t *pixels, const uint8_t *background, unsigned width, struct SkySpan *span)
{
    while (width) {
        while (span->remaining == 0)
            next_span(span);
        unsigned length = span->remaining < width ? span->remaining : width;
        const uint8_t *source = span->opaque ? span->cursor : background;
        uint8_t *target = pixels;
        unsigned dwords = length / 4;
        /* Keep the raster copy's instruction cost close to the DOS blitter. */
        __asm__ volatile("rep movsl" : "+D"(target), "+S"(source), "+c"(dwords) : : "memory");
        for (unsigned i = length & 3; i != 0; --i)
            *target++ = *source++;
        if (span->opaque)
            span->cursor += length;
        pixels += length;
        background += length;
        width -= length;
        span->remaining -= length;
    }
}

static void paint_wrap(uint8_t *pixels, const uint8_t *background, int32_t width, struct SkySpan *span)
{
    if (width > 0) {
        paint_sky(pixels, background, width, span);
    } else {
        /* The clipped LE repeat can have a negative width after a large
           camera step. Its signed comparison skips the dwords and the byte
           copy still uses the low two bits of the width. */
        while (span->remaining == 0)
            next_span(span);
        const uint8_t *source = span->opaque ? span->cursor : background;
        unsigned length = (uint32_t)width & 3;
        for (unsigned i = 0; i < length; ++i)
            pixels[i] = source[i];
    }
}

static void apply_motion(uint8_t *base, unsigned x, unsigned fraction, unsigned motion, unsigned subpixel)
{
    uint32_t previous = ground_read32(base, fraction);
    uint32_t delta = ground_read32(base, subpixel);
    ground_write32(base, fraction, previous - delta);
    ground_write32(base, x, ground_read32(base, x) - ground_read32(base, motion) - (previous < delta));
    ground_write32(base, motion, 0);
    ground_write32(base, subpixel, 0);
}

void road_draw_sky(uint8_t *base, struct GroundRegisters *regs)
{
    int32_t tilt = ((int32_t)ground_read32(base, SKY_SLOPE) * 2560) >> 10;
    int32_t vertical = ((uint32_t)ground_read32(base, CAMERA_Y) << 6) + tilt;
    int32_t origin = ground_read32(base, SKY_ORIGIN_Y);
    int32_t overlay_y = vertical / 2368 + origin;
    int32_t back_y = vertical / 2048 + origin;
    ground_write32(base, OVERLAY_Y, overlay_y);
    ground_write32(base, BACKGROUND_Y, back_y);
    apply_motion(base, OVERLAY_X, OVERLAY_X_FRACTION, OVERLAY_MOTION, OVERLAY_FRACTION);
    apply_motion(base, BACKGROUND_X, BACKGROUND_X_FRACTION, BACKGROUND_MOTION, BACKGROUND_FRACTION);

    uint8_t *overlay = ground_pointer(base, OVERLAY);
    const uint8_t *background = ground_pointer(base, BACKGROUND);
    uint8_t *pixels = ground_pointer(base, FRAMEBUFFER);
    ground_write32(base, OVERLAY_COPY, (uintptr_t)overlay);
    ground_write32(base, BACKGROUND_COPY, (uintptr_t)background);
    ground_write32(base, DESTINATION, (uintptr_t)pixels);
    ground_write32(base, SCREEN_PITCH, SCREEN_WIDTH);
    ground_write32(base, ROW_COUNT, SCREEN_HEIGHT);

    int32_t background_width = ground_read32(base, BACKGROUND_WIDTH);
    int32_t background_height = ground_read32(base, BACKGROUND_HEIGHT);
    const uint8_t *back_row = background;
    if (back_y < 0) {
        if (back_y <= -background_height)
            back_y = 1 - background_height;
        back_row += -back_y * background_width;
    } else if (back_y > background_height) {
        back_y = background_height;
    }

    int32_t back_x = ground_read32(base, BACKGROUND_X);
    if (back_x > 0)
        back_x -= background_width;
    if (back_x <= -background_width)
        back_x += background_width;
    ground_write32(base, BACKGROUND_X, back_x);
    back_row -= back_x;

    int32_t overlay_width = ground_read32(base, OVERLAY_WIDTH);
    int32_t overlay_x = ground_read32(base, OVERLAY_X);
    if (overlay_x <= -overlay_width)
        overlay_x += overlay_width;
    if (overlay_x > 0)
        overlay_x -= overlay_width;
    ground_write32(base, OVERLAY_X, overlay_x);

    uint8_t *row = overlay;
    int32_t repeat_top = 0;
    if (overlay_y > 0) {
        repeat_top = overlay_y < SCREEN_HEIGHT ? overlay_y : SCREEN_HEIGHT;
    } else {
        int32_t height = ground_read32(base, OVERLAY_HEIGHT);
        unsigned skip = -overlay_y <= height ? -overlay_y : height;
        row += ground_read32(base, OVERLAY_INDEX + skip * 4);
    }

    const uint8_t *record = base + ROW_TABLE;
    for (unsigned y = 0; y < SCREEN_HEIGHT; ++y, record += ROW_BYTES, pixels += SCREEN_WIDTH) {
        seek_overlay(row, overlay_x);
        int32_t wrap = -back_x;
        ground_write32(base, WRAP_WIDTH, wrap);
        uint8_t *next = overlay + ground_read32(row, 0);
        if (repeat_top) {
            --repeat_top;
            next = row;
        }

        int16_t surface = ground_read16(record, 0);
        if (surface == -1 || surface >= FIRST_SKY_SURFACE) {
            const uint8_t *runs = row + OVERLAY_ROW_HEADER;
            struct SkySpan span = {runs, runs + ground_read32(row, 4), 0, row[12], 0};
            load_span(&span, ground_read32(row, 8));
            int32_t first = SCREEN_WIDTH - wrap;
            paint_wrap(pixels, back_row, first, &span);
            if (wrap) {
                paint_wrap(pixels + first, back_row + first - SCREEN_WIDTH, wrap, &span);
                ground_write32(base, WRAP_WIDTH, 0);
            }
        }

        regs->ebp = (uintptr_t)(row + OVERLAY_ROW_HEADER);
        row = next;
        back_row += background_width;
        if (back_y > 0 || (back_y < 0 && back_row >= background + background_height * background_width)) {
            back_y += back_y < 0 ? 1 : -1;
            back_row -= background_width;
        }
    }
    ground_write32(base, REPEAT_TOP, repeat_top);
    ground_write32(base, ROW_CURSOR, (uintptr_t)record);
    ground_write32(base, BACKGROUND_Y_REMAINING, back_y);
    regs->esi = (uintptr_t)row;
    regs->ebx = (uintptr_t)back_row;
    regs->edi = (uintptr_t)pixels;
    regs->ecx = 0;
}
