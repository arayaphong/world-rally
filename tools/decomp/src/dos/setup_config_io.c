#include "setup_menu.h"

enum {
    CFG_PATH = 0x42d6, CFG_BYTES = 68,
    PROGRAM_DIRECTORY = 0xff64, MEDIA_DIRECTORY = 0xff68, CFG_MISSING = 0xff6c,
    RALLY_MODE = 0x32116,
    LANGUAGE_PATHS = 0x4283, KEY_LABEL_PATHS = 0x42b2,
    LANGUAGE_BUFFER = 0x36921, LANGUAGE_LIMIT = 0x37d21, LANGUAGE_LENGTH = 0x37d25,
    KEYS_BUFFER = 0x37e1d, KEYS_LIMIT = 0x3861d, KEYS_LENGTH = 0x38621,
    LONG_LABELS = 0x13a1, MENU_LABELS = 0x2615, KEY_LABELS = 0x3c87,
    LONG_LABEL_STRIDE = 337, MENU_LABEL_STRIDE = 41, KEY_LABEL_STRIDE = 6,
    LABEL_PADDING = 40,
};

extern void setup_select_directory(const void *path);
extern void setup_resource_open(const void *path);
extern int setup_resource_readable_config(const void *path);
extern void setup_resource_close(void);
extern void setup_resource_create(const void *path);
extern unsigned setup_resource_size(void);
extern void setup_resource_read(void *data, unsigned count);
extern void setup_resource_write(const void *data, unsigned count);

static const void *pointer(const uint8_t *base, unsigned offset)
{
    return (const void *)(uintptr_t)read32(base, offset);
}

static void return_to_media(uint8_t *base)
{
    if (read32(base, RALLY_MODE) != 1)
        setup_select_directory(pointer(base, MEDIA_DIRECTORY));
}

void setup_load_config(uint8_t *base)
{
    setup_select_directory(pointer(base, PROGRAM_DIRECTORY));
    int available = setup_resource_readable_config(base + CFG_PATH);
    write32(base, CFG_MISSING, !available);
    if (available) {
        setup_resource_open(base + CFG_PATH);
        setup_resource_read(base, CFG_BYTES);
        setup_resource_close();
    }
    return_to_media(base);
}

void setup_store_config(uint8_t *base)
{
    setup_select_directory(pointer(base, PROGRAM_DIRECTORY));
    setup_resource_create(base + CFG_PATH);
    setup_resource_write(base, CFG_BYTES);
    setup_resource_close();
    return_to_media(base);
}

static const uint8_t *quote(const uint8_t *cursor, const uint8_t *end)
{
    while (cursor < end && *cursor != '"')
        ++cursor;
    return cursor == end ? end : cursor + 1;
}

/* Every slot is supplied by the game's table. Decode only the quoted records
   from the selected DOS file. The tail sentinel ends the destination table. */
static const uint8_t *load_labels(const uint8_t *cursor, const uint8_t *end, uint8_t *slot,
                                 unsigned stride, unsigned pad)
{
    while (read32(slot, 0) != UINT32_MAX) {
        cursor = quote(cursor, end);
        if (cursor == end)
            break;
        const uint8_t *next = quote(cursor, end);
        if (pad)
            __builtin_memset(slot, ' ', LABEL_PADDING);
        if (next == end) {
            cursor = end;
            break;
        }
        unsigned length = next - cursor - 1;
        if (length >= stride - 2 * pad)
            return end;
        for (unsigned i = 0; i < length; ++i)
            slot[pad + i] = cursor[i];
        if (pad)
            __builtin_memset(slot + pad + length, ' ', LABEL_PADDING);
        slot[length + 2 * pad] = 0;
        slot += stride;
        cursor = next;
    }
    return cursor;
}

static int load_resource(uint8_t *base, unsigned index, unsigned paths, unsigned buffer, unsigned capacity,
                         unsigned length)
{
    if (index >= 2)
        return 0;
    setup_resource_open(pointer(base, paths + 4 * index));
    unsigned size = setup_resource_size();
    if (size > read32(base, capacity)) {
        setup_resource_close();
        return 0;
    }
    write32(base, length, size);
    setup_resource_read(base + buffer, size);
    setup_resource_close();
    return 1;
}

int setup_load_language(uint8_t *base, unsigned index)
{
    if (!load_resource(base, index, LANGUAGE_PATHS, LANGUAGE_BUFFER, LANGUAGE_LIMIT, LANGUAGE_LENGTH))
        return 0;
    const uint8_t *end = base + LANGUAGE_BUFFER + read32(base, LANGUAGE_LENGTH);
    const uint8_t *rest = load_labels(base + LANGUAGE_BUFFER, end, base + LONG_LABELS,
                                      LONG_LABEL_STRIDE, LABEL_PADDING);
    load_labels(rest, end, base + MENU_LABELS, MENU_LABEL_STRIDE, 0);
    return 1;
}

int setup_load_key_names(uint8_t *base, unsigned index)
{
    if (!load_resource(base, index, KEY_LABEL_PATHS, KEYS_BUFFER, KEYS_LIMIT, KEYS_LENGTH))
        return 0;
    const uint8_t *end = base + KEYS_BUFFER + read32(base, KEYS_LENGTH);
    load_labels(base + KEYS_BUFFER, end, base + KEY_LABELS, KEY_LABEL_STRIDE, 0);
    return 1;
}
