#include "indexed_png.h"

#include <cstring>
#include <png.h>
#include <setjmp.h>
#include <utility>

namespace {
struct png_cursor {
    const uint8_t *data;
    size_t size;
    size_t pos;
};

struct png_reader {
    png_structp png = png_create_read_struct(PNG_LIBPNG_VER_STRING, nullptr, nullptr, nullptr);
    png_infop info = png ? png_create_info_struct(png) : nullptr;

    png_reader() = default;
    png_reader(const png_reader &) = delete;
    png_reader &operator=(const png_reader &) = delete;
    ~png_reader() { png_destroy_read_struct(&png, &info, nullptr); }
};

void read_from_memory(png_structp png, png_bytep out, png_size_t count)
{
    auto *cursor = static_cast<png_cursor *>(png_get_io_ptr(png));
    if (count > cursor->size - cursor->pos)
        png_error(png, "unexpected end of PNG buffer");
    memcpy(out, cursor->data + cursor->pos, count);
    cursor->pos += count;
}

/* libpng reports an error by jumping back here, which runs no destructors.
   Everything that owns memory therefore belongs to the caller. */
bool read_image(png_structp png, png_infop info, png_cursor &cursor, indexed_png &out, std::vector<png_bytep> &rows)
{
    if (setjmp(png_jmpbuf(png)))
        return false;
    png_set_read_fn(png, &cursor, read_from_memory);
    png_set_sig_bytes(png, 8);
    png_read_info(png, info);

    out.width = png_get_image_width(png, info);
    out.height = png_get_image_height(png, info);
    if (png_get_color_type(png, info) != PNG_COLOR_TYPE_PALETTE || png_get_bit_depth(png, info) != 8 ||
        out.width == 0 || out.height == 0 || out.width > SIZE_MAX / out.height)
        png_error(png, "expected 8-bit indexed PNG");

    png_colorp colors = nullptr;
    int count = 0;
    if (png_get_PLTE(png, info, &colors, &count) != PNG_INFO_PLTE || !colors || count <= 0 || count > 256)
        png_error(png, "invalid PNG palette");
    for (int i = 0; i < count; ++i) {
        out.palette[i * 3 + 0] = colors[i].red;
        out.palette[i * 3 + 1] = colors[i].green;
        out.palette[i * 3 + 2] = colors[i].blue;
    }

    out.pixels.resize(size_t(out.width) * out.height);
    rows.resize(out.height);
    for (unsigned y = 0; y < out.height; ++y)
        rows[y] = out.pixels.data() + size_t(y) * out.width;
    png_read_image(png, rows.data());
    png_read_end(png, nullptr);
    return true;
}
}  // namespace

bool indexed_png_decode(const uint8_t *data, size_t size, indexed_png &image)
{
    if (!data || size < 8 || png_sig_cmp(data, 0, 8) != 0)
        return false;
    png_reader reader;
    if (!reader.info)
        return false;
    png_cursor cursor{data, size, 8};
    indexed_png out{};
    std::vector<png_bytep> rows;
    if (!read_image(reader.png, reader.info, cursor, out, rows))
        return false;
    image = std::move(out);
    return true;
}
