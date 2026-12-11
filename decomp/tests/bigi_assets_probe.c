#include "bigi_assets.h"

static void write_bytes(unsigned handle, const void *bytes, unsigned size)
{
    while (size) {
        unsigned n = size < 0xf000 ? size : 0xf000;
        unsigned result = 0x4000;
        __asm__ volatile ("int $0x21" : "+a"(result) : "b"(handle), "c"(n), "d"(bytes) : "cc", "memory");
        if ((result & 0xffff) != n) {
            __asm__ volatile ("int $0x21" : : "a"(0x4c0a) : "cc", "memory");
            __builtin_unreachable();
        }
        bytes = (const uint8_t *)bytes + n;
        size -= n;
    }
}

static void block(unsigned handle, unsigned tag, const void *bytes, unsigned size)
{
    uint32_t header[] = {tag, size};
    write_bytes(handle, header, sizeof(header));
    write_bytes(handle, bytes, size);
}

int write_assets(BigiImage image, unsigned handle)
{
    block(handle, 1, DATA(0x3381d), 44);
    block(handle, 2, DATA(OpeningPalette), 1536);
    for (unsigned i = 0; i < 13; ++i) {
        unsigned descriptor = SpriteDescriptors + 20 * i;
        unsigned n = I32(descriptor + 8) + 200;
        block(handle, 100 + i, POINTER(descriptor + 12), n * 4);
    }
    const uint16_t *lookup = (const uint16_t *)DATA(ZoomLookup);
    block(handle, 3, lookup, 63 * sizeof(*lookup));
    for (unsigned i = 0; i < 63; ++i) {
        uint8_t *f = DATA(ZoomFrames) + lookup[i];
        unsigned height = ((uint16_t *)f)[1];
        unsigned n = height < 200 ? height : 200;
        uint8_t **rows = *(uint8_t ***)(f + 4);
        block(handle, 200 + i, f, 4);
        block(handle, 300 + i, rows[0], rows[n] - rows[0]);
    }
    for (unsigned i = 0; i < 2; ++i) {
        unsigned count = i ? 128 : 9;
        uint8_t **frames = (uint8_t **)DATA(i ? 0x7b568 : 0x7b224);
        for (unsigned j = 0; j < count; ++j)
            block(handle, (i ? 500 : 400) + j, frames[j], frames[j+1] - frames[j]);
    }
    block(handle, 4, POINTER(Screen), 64000);
    return handle;
}
