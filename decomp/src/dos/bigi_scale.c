#include "bigi_assets.h"

enum { ScanlineRuns = 0x3389c, VerticalRuns = 0x33b20, BackBuffer = 0x11604 };

/* BIGI decimates by alternating groups of samples to keep and skip. It
   centers the first group with half of the 16.16 period. */
static unsigned make_runs(uint16_t *table, unsigned source, unsigned scaled)
{
    unsigned runs = 0;
    if (source == scaled) {
        table[runs++] = 1;
        table[runs++] = source;
    } else if (scaled == source / 2) {
        table[runs++] = 1;
        for (unsigned i = 0; i < source; ++i)
            table[runs++] = 1;
    } else {
        unsigned period = (source << 16) / scaled - 0x10000;
        unsigned keep = scaled > source / 2;
        if (keep) {
            unsigned quotient, remainder;
            /* One more than UINT32_MAX is the numerator of the reciprocal. */
            __asm__ ("divl %2" : "=a"(quotient), "=d"(remainder)
                     : "rm"(period), "0"(0u), "1"(1u) : "cc");
            period = quotient;
        }
        table[runs++] = keep;
        unsigned phase = period / 2, used = 0;
        if (phase < 0x10000)
            phase += period;
        while (used < source) {
            unsigned n = phase >> 16;
            if (n > source - used)
                n = source - used;
            if (n) {
                table[runs++] = n;
                used += n;
            }
            if (used < source) {
                table[runs++] = 1;
                ++used;
            }
            phase = (phase & 0xffff) + period;
        }
    }
    return runs;
}

/* The ASIZ zoom uses a second kind of scanline program. Each input run
   either advances the source or copies its pixels contiguously to ES:EDI. */
static void build_sprite_row(uint8_t *code, const uint16_t *runs, unsigned count)
{
    unsigned keep = runs[0];
    for (unsigned i = 1; i < count; ++i, keep ^= 1) {
        unsigned n = runs[i];
        if (!keep) {
            while (n--)
                *code++ = 0x46;  /* inc esi */
        } else {
            while (n >= 4) {
                *code++ = 0xa5;  /* movsd */
                n -= 4;
            }
            if (n >= 2) {
                *code++ = 0x66;
                *code++ = 0xa5;
            }
            if (n & 1)
                *code++ = 0xa4;
        }
    }
    *code = 0xc3;
}

static void scale_sprite(BigiImage image, unsigned width, unsigned height, int top)
{
    unsigned original_w = FIELD(uint16_t, RawWidth), original_h = FIELD(uint16_t, RawHeight);
    uint16_t *horizontal = (uint16_t *)DATA(ScanlineRuns);
    uint16_t *vertical = (uint16_t *)DATA(VerticalRuns);
    unsigned h_count = make_runs(horizontal, original_w, width);
    uint8_t *sampler = DATA(0x33fe0);
    build_sprite_row(sampler, horizontal, h_count);
    unsigned v_count = make_runs(vertical, original_h, height);
    uint8_t *src = POINTER(ZoomSource), *out = DATA(BackBuffer);
    unsigned rows = height;
    if (height > 200) {
        if (top < 0) {
            src += -top * original_w;
            rows -= -top;
        }
        if (top + (int)height >= 200)
            rows -= top + height - 200;
    }
    if (rows > 200)
        rows = 200;
    unsigned show_row = vertical[0];
    for (unsigned v = 1; v < v_count && rows; ++v, show_row ^= 1) {
        if (!show_row) {
            src += original_w * vertical[v];
            continue;
        }
        for (unsigned y = 0; y < vertical[v] && rows; ++y, --rows, src += original_w) {
            uint8_t *in = src;
            __asm__ volatile ("call *%2" : "+S"(in), "+D"(out) : "rm"(sampler) : "cc", "memory");
        }
    }
    copy_bytes((void *)(0xa0140u - I32(VideoAdjustment)), POINTER(Screen), 640);
}

/* Byte run pairs store a transparent count and an opaque count followed by
   its pixels. Insert a zero-length opposite run when a count would exceed 255. */
static uint8_t *encode_row(uint8_t *out, const uint8_t *src, unsigned width)
{
    unsigned left = width;
    unsigned opaque = 0;
    while (left) {
        uint8_t *length = out++;
        unsigned n = 0;
        while (n < 255 && left && ((*src != 0) == opaque)) {
            if (opaque)
                *out++ = *src;
            ++src;
            ++n;
            --left;
        }
        *length = n;
        opaque ^= 1;
    }
    return out;
}

void bigi_prepare_zoom(BigiImage image, uint8_t *raw)
{
    unsigned source_w = (raw[8] << 8) | raw[9], source_h = (raw[10] << 8) | raw[11];
    FIELD(uint16_t, RawWidth) = source_w;
    FIELD(uint16_t, RawHeight) = source_h;
    POINTER(ZoomSource) = raw + 800;
    uint8_t *arena = POINTER(ArenaCursor), *cursor = arena;
    uint8_t *frame = DATA(ZoomFrames);
    uint16_t *lookup = (uint16_t *)DATA(ZoomLookup);
    unsigned previous_w = 0xfff, previous_h = 0xfff;
    for (unsigned zoom = 64; zoom <= 2048; zoom += 32) {
        unsigned w = source_w * 64 / zoom, h = source_h * 64 / zoom;
        if (!w) w = 1;
        if (!h) h = 1;
        if (w >= h ? previous_w == w : previous_h == h) {
            *lookup = lookup[-1];
            ++lookup;
            continue;
        }
        *lookup++ = frame - DATA(ZoomFrames);
        previous_w = w;
        previous_h = h;
        int top = 100 - (int)(h / 2) + (int)(h / 8);
        scale_sprite(image, w, h, top);
        ((uint16_t *)frame)[0] = w;
        ((uint16_t *)frame)[1] = h;
        uint8_t **rows = (uint8_t **)cursor;
        cursor += 4 * (h + 1);
        *(uint8_t ***)(frame + 4) = rows;
        *(uint8_t **)(frame + 8) = cursor;
        frame += 12;
        unsigned count = h < 200 ? h : 200;
        for (unsigned i = 0; i < count; ++i) {
            *rows++ = cursor;
            cursor = encode_row(cursor, DATA(BackBuffer) + w * i, w);
        }
        *rows = cursor;
        if ((unsigned)(cursor - arena) >= 0x2ee000) {
            frame = DATA(ZoomFrames);
            cursor = arena;
        }
    }
    POINTER(0x37770) = DATA(ZoomFrames + 0x1c2c);
    POINTER(0x76c95) = DATA(ZoomLookup + 128);
    U8(0x76c93) = 1;
    I32(0x3382d) = cursor - arena;
    POINTER(ArenaCursor) = (uint8_t *)(((uintptr_t)cursor + 4) & ~3u);
}

/* Reference SCAS counts the last pixel as part of the current run when the
   first different byte is also the last byte in the row. */
static uint16_t *encode_mask(uint16_t *out, const uint8_t *frame)
{
    for (unsigned y = 0; y < 200; ++y) {
        unsigned left = 320;
        unsigned opaque = 0;
        while (left) {
            unsigned rest = left;
            const uint8_t *scan = frame;
            if (opaque)
                __asm__ volatile ("repne scasb" : "+D"(scan), "+c"(rest) : "a"(0) : "cc", "memory");
            else
                __asm__ volatile ("repe scasb" : "+D"(scan), "+c"(rest) : "a"(0) : "cc", "memory");
            if (rest)
                ++rest;
            *out++ = left - rest;
            frame += left - rest;
            left = rest;
            opaque ^= 1;
        }
        *out++ = 0xffff;
    }
    return out;
}

static void mask_sequence(BigiImage image, unsigned logo)
{
    const unsigned slot = logo ? 0x76c63 : 0x76a6c + 28;
    unsigned width = logo ? I32(0x76c67) : I32(0x76a8c + 28);
    unsigned height = logo ? I32(0x76c6b) : I32(0x76aac + 28);
    unsigned scale = logo ? 128 : 64, limit = logo ? 1 : 64;
    unsigned step = logo ? 1 : 4, distance = logo ? 128 : 96;
    uint8_t *pixels = POINTER(slot) + 800;
    uint16_t *cursor = (uint16_t *)POINTER(ArenaCursor);
    uint16_t **index = (uint16_t **)DATA(logo ? 0x7b568 : 0x7b224);
    *index = cursor;
    for (;;) {
        unsigned w = ((width * scale) << 16) / distance;
        unsigned h = ((height * scale) << 16) / distance;
        int y = logo ? 60 - (int)(h >> 17) : 100 - (int)(h >> 17) + (int)(h >> 19);
        int bottom = logo ? 60 + (int)(h >> 17) : y + (int)(h >> 16);
        clear_screen(POINTER(Screen));
        bigi_draw_zoom(image, 160 - (int)(w >> 17), y, 160 + (int)(w >> 17), bottom,
                       pixels, width, height);
        cursor = encode_mask(cursor, POINTER(Screen));
        *++index = cursor;
        if (distance == limit)
            break;
        distance -= step;
    }
    unsigned size_slot = logo ? 0x33845 : 0x33841;
    I32(size_slot) = (uint8_t *)cursor - POINTER(ArenaCursor);
    POINTER(ArenaCursor) = (uint8_t *)(((uintptr_t)cursor + 4) & ~3u);
    I32(logo ? PhaseState + 24 : PhaseState + 8) = 1;
}

void bigi_prepare_masks(BigiImage image)
{
    mask_sequence(image, 0);
    mask_sequence(image, 1);
}

/* Build one horizontal sampler per clipped rectangle. DOSBox charges for
   each guest instruction, so reusing the row routine for all scanlines also
   preserves the original preparation time. The largest row is 320 columns. */
static void zoom_row_code(uint8_t *out, unsigned count, unsigned xstep,
                          unsigned fraction, unsigned odd)
{
    unsigned part = fraction << 16;
    unsigned increment = xstep << 16;
    for (unsigned i = 0; i < count; ++i) {
        part += increment;
        /* AL/AH = [ESI], advance by EBX or EDX, the adjacent integer steps. */
        unsigned single = (odd && i == 0) || (i + 1 == count && !((i + odd) & 1));
        unsigned high = !single && ((i + odd) & 1);
        *out++ = 0x8a;
        *out++ = high ? 0x26 : 0x06;
        *out++ = 0x03;
        *out++ = part < increment ? 0xf2 : 0xf3;
        if (high) {
            *out++ = 0x66;
            *out++ = 0xab;
        } else if (single) {
            *out++ = 0xaa;
        }
    }
    *out = 0xc3;
}

void bigi_draw_zoom(BigiImage image, int x, int y, int right, int bottom,
                          const uint8_t *pixels, unsigned width, unsigned height)
{
    x = (int16_t)x;
    right = (int16_t)right;
    y = (int16_t)y;
    bottom = (int16_t)bottom;
    int left = x < 0 ? 0 : x, top = y < 0 ? 0 : y;
    int xmax = right > 320 ? 320 : right, ymax = bottom > 200 ? 200 : bottom;
    if (left >= xmax || top >= ymax)
        return;
    unsigned dx = (width << 16) / (unsigned)(right - x);
    unsigned dy = (height << 16) / (unsigned)(bottom - y);
    unsigned u = dx * (left - x), v = dy * (top - y);
    uint8_t *dst = POINTER(Screen) + 320 * top + left;
    uint8_t *sampler = DATA(0x35c30);
    zoom_row_code(sampler, xmax - left, dx, u, (uintptr_t)dst & 1);
    for (int row = top; row < ymax; ++row, dst += 320, v += dy) {
        const uint8_t *src = pixels + width * (v >> 16) + (u >> 16);
        uint8_t *out = dst;
        __asm__ volatile ("call *%2" : "+S"(src), "+D"(out)
                          : "rm"(sampler), "b"(dx >> 16), "d"((dx >> 16) + 1)
                          : "eax", "cc", "memory");
    }
}
