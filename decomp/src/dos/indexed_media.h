#ifndef WRF_INDEXED_MEDIA_H
#define WRF_INDEXED_MEDIA_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

enum { INDEXED_PALETTE_BYTES = 256 * 3 };

struct indexed_raw {
    unsigned width;
    unsigned height;
    const uint8_t *palette;
    const uint8_t *pixels;
    size_t pixel_count;
};

struct indexed_par_row {
    size_t width;
    size_t next_offset; /* File size at the last row. */
    const uint8_t *runs;
    const uint8_t *runs_end;
};

/* Views borrow bytes from the input. An invalid record leaves the view untouched. */
bool indexed_raw_read(const uint8_t *data, size_t size, struct indexed_raw *image);
bool indexed_par_row_read(const uint8_t *data, size_t size, size_t offset,
                          struct indexed_par_row *row);

/* Copy the literal runs of a validated row. Transparent pixels preserve dst. */
bool indexed_par_row_copy(const struct indexed_par_row *row, uint8_t *dst, size_t size);
void indexed_par_row_overlay(const struct indexed_par_row *row, uint8_t *dst, size_t size,
                             int x);

#endif
