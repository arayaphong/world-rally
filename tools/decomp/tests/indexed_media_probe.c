/* Read 8.3 names from LIST.BIN and write five little-endian dwords per input. */
#include "../../../src/shared/indexed_media.h"

#if !__STDC_HOSTED__
#include "../src/dos/dos_le.h"

static int input_open(const char *path) { return dos_call(0x3d00, 0, 0, path); }
static int output_open(const char *path) { return dos_call(0x3c00, 0, 0, path); }
static int input_read(int fd, void *buffer, unsigned size) { return dos_call(0x3f00, fd, size, buffer); }
static int output_write(int fd, const void *buffer, unsigned size) { return dos_call(0x4000, fd, size, buffer); }
static void file_close(int fd) { dos_call(0x3e00, fd, 0, 0); }
#else
#include <fcntl.h>
#include <unistd.h>

static int input_open(const char *path) { return open(path, O_RDONLY); }
static int output_open(const char *path) { return open(path, O_WRONLY | O_CREAT | O_TRUNC, 0644); }
static int input_read(int fd, void *buffer, unsigned size) { return read(fd, buffer, size); }
static int output_write(int fd, const void *buffer, unsigned size) { return write(fd, buffer, size); }
static void file_close(int fd) { close(fd); }
#endif

static uint8_t data[256 * 1024];
static uint8_t pixels[1024];

static const uint32_t FNV_OFFSET = UINT32_C(2166136261);

static uint32_t hash(uint32_t value, const uint8_t *bytes, size_t size)
{
    for (size_t i = 0; i < size; ++i)
        value = (value ^ bytes[i]) * UINT32_C(16777619);
    return value;
}

static bool probe_raw(size_t size, uint32_t result[5])
{
    struct indexed_raw raw;
    if (!indexed_raw_read(data, size, &raw))
        return false;
    result[0] = raw.width;
    result[1] = raw.height;
    result[2] = raw.pixel_count;
    result[3] = hash(FNV_OFFSET, raw.palette, INDEXED_PALETTE_BYTES);
    result[4] = hash(FNV_OFFSET, raw.pixels, raw.pixel_count);
    return true;
}

static bool probe_par(size_t size, uint32_t result[5])
{
    size_t offset = 0;
    uint32_t width = 0;
    uint32_t height = 0;
    uint32_t on_zero = FNV_OFFSET;
    uint32_t on_white = FNV_OFFSET;
    do {
        struct indexed_par_row row;
        if (!indexed_par_row_read(data, size, offset, &row) || row.width > sizeof(pixels) ||
            (height != 0 && row.width != width))
            return false;
        width = row.width;
        ++height;
        for (size_t x = 0; x < width; ++x)
            pixels[x] = 0;
        if (indexed_par_row_copy(&row, pixels, width - 1) ||
            !indexed_par_row_copy(&row, pixels, width))
            return false;
        on_zero = hash(on_zero, pixels, width);
        for (size_t x = 0; x < width; ++x)
            pixels[x] = 255;
        if (!indexed_par_row_copy(&row, pixels, width))
            return false;
        on_white = hash(on_white, pixels, width);
        offset = row.next_offset;
    } while (offset < size);

    result[0] = width;
    result[1] = height;
    result[2] = width * height;
    result[3] = on_zero;
    result[4] = on_white;
    return true;
}

static int probe(const char *path, bool is_raw, unsigned output)
{
    int file = input_open(path);
    if (file < 0)
        return 1;
    size_t size = 0;
    int count;
    do {
        count = input_read(file, data + size, 4096);
        if (count < 0)
            break;
        size += count;
    } while (count > 0 && size <= sizeof(data) - 4096);
    file_close(file);
    if (count != 0)
        return 2;

    uint32_t result[5] = {0};
    bool valid = is_raw ? probe_raw(size, result) : probe_par(size, result);
    if (!valid) {
        for (unsigned i = 0; i < 5; ++i)
            result[i] = 0;
    }
    return output_write(output, result, sizeof(result)) != sizeof(result);
}

int main(void)
{
    int names = input_open("LIST.BIN");
    int output = output_open("MEDIA.OUT");
    if (names < 0 || output < 0)
        return 1;

    char record[14];
    int count;
    int status = 0;
    while ((count = input_read(names, record, sizeof(record))) == sizeof(record)) {
        if (record[13] != '\0' || probe(record + 1, record[0] == 'R', output) != 0) {
            status = 2;
            break;
        }
    }
    file_close(output);
    file_close(names);
    return status != 0 || count != 0;
}
