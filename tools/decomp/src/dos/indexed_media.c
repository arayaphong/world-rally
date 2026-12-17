#include "indexed_media.h"

enum { RAW_HEADER = 32, RAW_PIXELS = RAW_HEADER + INDEXED_PALETTE_BYTES };
enum { PAR_ROW_HEADER = 20, RUN_HEADER = 4, LEFT_GUARD = 0x1ffe, RIGHT_GUARD = 0x1fff };

static unsigned be16(const uint8_t *bytes)
{
    return (unsigned)bytes[0] << 8 | bytes[1];
}

static unsigned le16(const uint8_t *bytes)
{
    return bytes[0] | (unsigned)bytes[1] << 8;
}

static uint32_t le32(const uint8_t *bytes)
{
    return le16(bytes) | (uint32_t)le16(bytes + 2) << 16;
}

bool indexed_raw_read(const uint8_t *data, size_t size, struct indexed_raw *image)
{
    static const uint8_t signature[] = { 'm', 'h', 'w', 'a', 'n', 'h', 0, 4 };
    if (size < RAW_PIXELS)
        return false;
    for (size_t i = 0; i < sizeof(signature); ++i) {
        if (data[i] != signature[i])
            return false;
    }

    unsigned width = be16(data + 8);
    unsigned height = be16(data + 10);
    size_t pixel_count = size - RAW_PIXELS;
    if (width == 0 || height == 0 || width > pixel_count / height ||
        (size_t)width * height != pixel_count || be16(data + 12) != 256)
        return false;

    *image = (struct indexed_raw){ width, height, data + RAW_HEADER, data + RAW_PIXELS,
                                  pixel_count };
    return true;
}

bool indexed_par_row_read(const uint8_t *data, size_t size, size_t offset,
                          struct indexed_par_row *row)
{
    if (offset > size || size - offset < PAR_ROW_HEADER + RUN_HEADER)
        return false;

    uint32_t link = le32(data + offset);
    size_t next = link == UINT32_MAX ? size : link;
    if (next > size || (link != UINT32_MAX && next == size) || next <= offset ||
        next - offset < PAR_ROW_HEADER + RUN_HEADER)
        return false;

    size_t start = offset + PAR_ROW_HEADER;
    size_t at = start;
    size_t length = 0;
    unsigned last = 0;
    bool literal = false;
    while (next - at >= RUN_HEADER) {
        unsigned run = le16(data + at + 2);
        if (run == 0 || run > SIZE_MAX - length || (at == start && run < LEFT_GUARD))
            return false;
        at += RUN_HEADER;
        if (literal) {
            if (run > next - at)
                return false;
            at += run;
        }
        length += run;
        last = run;
        literal = !literal;
    }
    /* A transparent last span closes the row. A blank row has both guards in one span. */
    if (!literal || last < RIGHT_GUARD || length <= LEFT_GUARD + RIGHT_GUARD)
        return false;

    *row = (struct indexed_par_row){ length - LEFT_GUARD - RIGHT_GUARD, next,
                                     data + start, data + at };
    return true;
}

bool indexed_par_row_copy(const struct indexed_par_row *row, uint8_t *dst, size_t size)
{
    if (size < row->width)
        return false;

    const uint8_t *run = row->runs;
    size_t x = le16(run + 2) - LEFT_GUARD;
    run += RUN_HEADER;
    while (run < row->runs_end) {
        unsigned count = le16(run + 2);
        run += RUN_HEADER;
        for (unsigned i = 0; i < count; ++i)
            dst[x + i] = run[i];
        run += count;
        x += count + le16(run + 2);
        run += RUN_HEADER;
    }
    return true;
}

void indexed_par_row_overlay(const struct indexed_par_row *row, uint8_t *dst, size_t size,
                             int x)
{
    const uint8_t *run = row->runs;
    size_t offset = le16(run + 2) - LEFT_GUARD;
    size_t left_crop = x < 0 ? 0u - (unsigned)x : 0;
    size_t left_margin = x > 0 ? (unsigned)x : 0;
    if (left_margin >= size)
        return;
    dst += left_margin;
    size -= left_margin;
    run += RUN_HEADER;
    while (run < row->runs_end) {
        size_t count = le16(run + 2);
        run += RUN_HEADER;
        size_t start = offset < left_crop ? left_crop - offset : 0;
        size_t column = offset + start - left_crop;
        if (column >= size)
            break;
        if (start < count) {
            size_t length = count - start;
            if (length > size - column)
                length = size - column;
            for (size_t i = 0; i < length; ++i)
                dst[column + i] = run[start + i];
        }
        run += count;
        offset += count + le16(run + 2);
        run += RUN_HEADER;
    }
}
