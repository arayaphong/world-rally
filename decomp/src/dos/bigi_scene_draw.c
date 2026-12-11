#include "bigi_scene.h"

struct __attribute__((packed)) par_row {
    uint32_t next;
    int offset, left;
    uint8_t opaque, initial, reserved[2];
    int x;
    uint8_t runs[];
};

struct par_layer {
    uint8_t *pixels;
    struct par_row *row;
    int x;
};

struct run_cursor {
    const uint8_t *run;
    unsigned left;
    uint8_t opaque;
};

static unsigned run_width(const uint8_t *run)
{
    return BIGI_VALUE(uint16_t, run + 2);
}

static struct par_layer layer(BigiImage image, unsigned index, int x, int y)
{
    unsigned record = 0x78948 + index * 20;
    uint8_t *pixels = POINTER(record + 4);
    unsigned h = I32(record + 8);
    unsigned start = y > 0 ? h + (y < 200 ? 200 - y : 0) :
                             ((unsigned)-y < h ? (unsigned)-y : h);
    uint8_t *rows = POINTER(record + 12);
    return (struct par_layer){pixels, (void *)(pixels + BIGI_VALUE(uint32_t, rows + 4 * start)), x};
}

/* The original row header caches the span containing the left screen edge.
 * Both layers can reference the same mutable row: sample the rear one first. */
static struct run_cursor seek_row(struct par_layer *layer)
{
    struct par_row *row = layer->row;
    int delta = layer->x - row->x;
    int left = row->left;
    const uint8_t *run = row->runs + row->offset;
    if (delta > 0) {
        left += delta;
        while (left > (int)run_width(run)) {
            if (!row->offset) {
                left = run_width(run);
                row->opaque = row->initial;
                break;
            }
            left -= run_width(run);
            row->opaque = ~row->opaque;
            row->offset -= 4 + (row->opaque ? BIGI_VALUE(uint16_t, run) : 0);
            run = row->runs + row->offset;
        }
    } else if (delta < 0) {
        left += delta;
        while (left <= 0) {
            row->opaque = ~row->opaque;
            row->offset += 4 + (row->opaque ? 0 : run_width(run));
            run = row->runs + row->offset;
            left += run_width(run);
        }
    }
    row->left = left;
    row->x = layer->x;
    layer->row = (void *)(layer->pixels + row->next);
    return (struct run_cursor){run, left, row->opaque};
}

static void advance(struct run_cursor *c, unsigned count)
{
    c->left -= count;
    if (!c->left) {
        c->run += 4 + (c->opaque ? run_width(c->run) : 0);
        c->left = run_width(c->run);
        c->opaque = ~c->opaque;
    }
}

static const uint8_t *literal(const struct run_cursor *c)
{
    return c->run + 4 + run_width(c->run) - c->left;
}

void bigi_draw_layers(BigiImage image, unsigned front, unsigned rear)
{
    struct par_layer foreground = layer(image, front, I32(FrameX), I32(FrameY));
    struct par_layer behind = layer(image, rear, I32(RearX), I32(RearY));
    int pitch = I32(BackStride);
    const uint8_t *background = POINTER(BackPixels) - I32(BackY) * pitch - I32(BackX);
    uint8_t *dst = POINTER(Screen);
    for (unsigned y = 0; y < 200; ++y, dst += 320, background += pitch) {
        struct run_cursor b = seek_row(&behind);
        struct run_cursor f = seek_row(&foreground);
        for (unsigned x = 0; x < 320;) {
            unsigned n = f.left < b.left ? f.left : b.left;
            if (n > 320 - x)
                n = 320 - x;
            const uint8_t *source = f.opaque ? literal(&f) : b.opaque ? literal(&b) : background + x;
            copy_bytes(dst + x, source, n);
            x += n;
            if (x < 320) {
                advance(&f, n);
                advance(&b, n);
            }
        }
    }
}

void bigi_draw_mask(BigiImage image, const int16_t *mask, const uint8_t *back, unsigned pitch)
{
    uint8_t *dst = POINTER(Screen);
    for (unsigned y = 0; y < 200; ++y, back += pitch, dst += 320) {
        unsigned x = 0;
        for (;;) {
            int copy = *mask++;
            if (copy == -1)
                break;
            if ((unsigned)copy <= 320) {
                copy_bytes(dst + x, back + x, copy);
                x += copy;
            }
            int skip = *mask++;
            if (skip == -1)
                break;
            if ((unsigned)skip <= 320)
                x += skip;
        }
    }
}

/* ASIZ9's precomputed cels store a table of absolute row pointers and
 * alternating byte-sized skip and literal counts. */
void bigi_draw_sprite(BigiImage image, const uint8_t *sprite, int x, int y)
{
    int height = BIGI_VALUE(int16_t, sprite + 2);
    const uint8_t *const *rows = BIGI_VALUE(const uint8_t *const *, sprite + 4);
    if (height > 200)
        height = 200;
    for (int line = y < 0 ? -y : 0; line < height && line + y < 200; ++line) {
        uint8_t *dst = POINTER(Screen) + (y + line) * 320;
        const uint8_t *p = rows[line], *end = rows[line + 1];
        int column = x;
        while (p < end) {
            column += *p++;
            if (p == end || column >= 320)
                break;
            int n = *p++;
            int first = column < 0 ? -column : 0;
            int last = column + n > 320 ? 320 - column : n;
            if (last > first)
                copy_bytes(dst + column + first, p + first, last - first);
            column += n;
            p += n;
        }
    }
}
