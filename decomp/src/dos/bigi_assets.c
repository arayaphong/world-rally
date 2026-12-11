#include "bigi_assets.h"

extern void bigi_copy_from_vga(void);
extern unsigned bigi_load_file(const uint8_t *name, uint8_t *out);

static uint8_t *align_next(uint8_t *end)
{
    return (uint8_t *)(((uintptr_t)end + 4) & ~3u);
}

static unsigned be16(const uint8_t *p)
{
    return ((unsigned)p[0] << 8) | p[1];
}

/* Extend each PAR with 200 transparent rows. The last source row links
   directly into this tail, so scrolling beyond the sprite stays transparent. */
static unsigned index_rows(uint8_t *raw, unsigned size, uint32_t *rows, uint32_t *blank)
{
    for (unsigned i = 0; i < 200; ++i) {
        uint32_t *row = blank + i * 6;
        row[0] = i == 199 ? 0 : (uintptr_t)(row + 6) - (uintptr_t)raw;
        row[1] = row[3] = row[4] = 0;
        row[2] = 0x1fff;
        row[5] = 0x1fff0000;
    }
    unsigned count = 1;
    rows[0] = 0;
    uint32_t *link = (uint32_t *)raw;
    while ((uint8_t *)link - raw <= (int)size - 4 && *link != UINT32_MAX) {
        if (count >= 460 || *link > size - 4 || *link <= (uintptr_t)link - (uintptr_t)raw)
            break;
        rows[count++] = *link;
        link = (uint32_t *)(raw + *link);
    }
    if (size < 4 || *link != UINT32_MAX) {
        /* The 660-entry row index reserves its final 200 slots for clipping. */
        __asm__ volatile ("int $0x21" : : "a"(0x4c02) : "cc", "memory");
        __builtin_unreachable();
    }
    *link = (uintptr_t)blank - (uintptr_t)raw;
    for (unsigned i = 0; i < 200; ++i)
        rows[count + i] = (uintptr_t)(blank + i * 6) - (uintptr_t)raw;
    return count;
}

static void load_sprites(BigiImage image, unsigned names, unsigned pointers,
                         unsigned first, unsigned count, unsigned size_slot)
{
    uint8_t *start = POINTER(ArenaCursor);
    uint8_t *cursor = start;
    for (unsigned i = 0; i < count; ++i) {
        uint8_t *raw = cursor;
        POINTER(pointers + 4 * i) = raw;
        unsigned bytes = bigi_load_file(POINTER(names + 4 * i), raw);
        cursor += bytes;
        unsigned entry = SpriteDescriptors + (first + i) * 20;
        POINTER(entry + 4) = raw;
        POINTER(entry + 12) = cursor;
        cursor += 0xa50;
        POINTER(entry + 16) = cursor;
        cursor += 0x12c0;
        POINTER(0x79150) = raw;
        POINTER(0x79154) = POINTER(entry + 16);
        POINTER(0x79158) = POINTER(entry + 12);
        I32(entry + 8) = index_rows(raw, bytes, (uint32_t *)POINTER(entry + 12),
                                    (uint32_t *)POINTER(entry + 16));
    }
    POINTER(ArenaCursor) = align_next(cursor);
    I32(size_slot) = cursor - start;
}

static unsigned load_raw(BigiImage image, const uint8_t *name, unsigned pointer_slot,
                         unsigned width_slot, unsigned height_slot, uint8_t *raw)
{
    POINTER(pointer_slot) = raw;
    unsigned size = bigi_load_file(name, raw);
    if (width_slot) {
        I32(width_slot) = be16(raw + 8);
        I32(height_slot) = be16(raw + 10);
    }
    if (raw == POINTER(ArenaCursor))
        POINTER(ArenaCursor) = align_next(raw + size);
    return size;
}

static void palette(BigiImage image, unsigned raw_slot, unsigned target)
{
    uint8_t *dst = DATA(target);
    const uint8_t *src = POINTER(raw_slot) + 32;
    for (unsigned i = 0; i < 768; ++i)
        dst[i] = src[i] >> 2;
    POINTER(TargetPalette) = dst;
}

static void load_art(BigiImage image)
{
    POINTER(ArenaCursor) = align_next(POINTER(ArenaBase));
    load_sprites(image, 0x768f4, 0x76933, 11, 2, 0x3381d);
    I32(0x3381d) += load_raw(image, POINTER(0x768fc), 0x7693b, 0, 0, POINTER(ArenaCursor));
    load_raw(image, DATA(0x76963), 0x76975, 0x76979, 0x7697d, DATA(0x37d80));
    I32(0x33821) = load_raw(image, DATA(0x769a9), 0x769b9, 0x769bd, 0x769c1, POINTER(ArenaCursor));
    I32(0x3383d) = load_raw(image, DATA(0x76c54), 0x76c63, 0x76c67, 0x76c6b, POINTER(ArenaCursor));
    load_sprites(image, 0x769c5, 0x76a6c, 0, 7, 0x33825);
    I32(0x33829) = load_raw(image, POINTER(0x769c5 + 28), 0x76a6c + 28, 0x76a8c + 28,
                            0x76aac + 28, POINTER(ArenaCursor));
    bigi_prepare_zoom(image, POINTER(0x76a6c + 28));
    load_sprites(image, 0x76b58, 0x76b6c, 7, 1, 0x33831);
    load_sprites(image, 0x76b9c, 0x76bb0, 8, 1, 0x33835);
    load_sprites(image, 0x76be0, 0x76c0c, 9, 2, 0x33839);
    bigi_prepare_masks(image);
    palette(image, 0x7693b, OpeningPalette);
    palette(image, 0x76975, ScenePalette);
    for (unsigned i = 0; i < 3; ++i) {
        U8(ScenePalette + 0x2dc + i) = 0;
        U8(ScenePalette + 0x2df + i) = 63;
        U8(ScenePalette + 0x2f1 + i) = 63;
    }
}

static void out_dac(uint16_t port, uint8_t value)
{
    __asm__ volatile ("outb %0, %w1" : : "a"(value), "d"(port));
}

void bigi_blank_display(BigiImage image)
{
    clear_screen((void *)(0xa0000u - I32(VideoAdjustment)));
    out_dac(0x3c8, 0);
    for (unsigned i = 0; i < 768; ++i)
        out_dac(0x3c9, U8(0x10043 + i) >> 2);
}

void bigi_prepare(BigiImage image)
{
    bigi_blank_display(image);
    bigi_copy_from_vga();
    U8(0x10022) = 0;
    I32(0x320ff) = 19;
    POINTER(Screen) = DATA(0x11604);
    load_art(image);
    bigi_blank_display(image);
    bigi_scene_open(image);
    I32(Phase) = 0;
    for (unsigned i = 0; i < 12; ++i)
        U8(0x31cf8 + i) = 0;
    for (unsigned i = 0; i < 5; ++i)
        U8(0x3135f + i * 2) = 0;
    I32(0x7ba9c) = 0;
    out_dac(0x3c8, 0);
    for (unsigned i = 0; i < 3; ++i)
        out_dac(0x3c9, 0);
}
