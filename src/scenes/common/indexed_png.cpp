#include "indexed_png.h"

#include <png.h>
#include <setjmp.h>
#include <stdlib.h>
#include <string.h>

struct png_cursor {
    const uint8_t *data;
    size_t size;
    size_t pos;
};

static void read_from_memory(png_structp png, png_bytep out, png_size_t count)
{
    struct png_cursor *cursor = (struct png_cursor *)png_get_io_ptr(png);
    if (!cursor || count > cursor->size - cursor->pos)
        png_error(png, "unexpected end of PNG buffer");
    memcpy(out, cursor->data + cursor->pos, count);
    cursor->pos += count;
}

bool indexed_png_decode(const uint8_t *data, size_t size, struct indexed_png *image)
{
    if (!data || !image || size < 8 || png_sig_cmp(data, 0, 8) != 0)
        return false;

    png_structp png = png_create_read_struct(PNG_LIBPNG_VER_STRING, NULL, NULL, NULL);
    if (!png)
        return false;
    png_infop info = png_create_info_struct(png);
    if (!info) {
        png_destroy_read_struct(&png, NULL, NULL);
        return false;
    }

    uint8_t * volatile pixels = NULL;
    png_bytep * volatile rows = NULL;
    if (setjmp(png_jmpbuf(png))) {
        free((void *)rows);
        free((void *)pixels);
        png_destroy_read_struct(&png, &info, NULL);
        return false;
    }

    struct png_cursor cursor = { data, size, 8 };
    png_set_read_fn(png, &cursor, read_from_memory);
    png_set_sig_bytes(png, 8);
    png_read_info(png, info);

    png_uint_32 width = png_get_image_width(png, info);
    png_uint_32 height = png_get_image_height(png, info);
    int bit_depth = png_get_bit_depth(png, info);
    int color_type = png_get_color_type(png, info);
    if (color_type != PNG_COLOR_TYPE_PALETTE || bit_depth != 8 ||
        width == 0 || height == 0 || width > SIZE_MAX / height) {
        png_error(png, "expected 8-bit indexed PNG");
    }

    png_colorp plte = NULL;
    int num_palette = 0;
    if (png_get_PLTE(png, info, &plte, &num_palette) != PNG_INFO_PLTE ||
        !plte || num_palette <= 0 || num_palette > 256) {
        png_error(png, "invalid PNG palette");
    }

    indexed_png out{};
    out.width = (unsigned)width;
    out.height = (unsigned)height;
    out.pixel_count = (size_t)width * height;
    for (int i = 0; i < num_palette; ++i) {
        out.palette[i * 3 + 0] = plte[i].red;
        out.palette[i * 3 + 1] = plte[i].green;
        out.palette[i * 3 + 2] = plte[i].blue;
    }

    auto *pixel_buf = static_cast<uint8_t *>(malloc(out.pixel_count));
    auto *row_buf = static_cast<png_bytep *>(malloc((size_t)height * sizeof(png_bytep)));
    if (!pixel_buf || !row_buf) {
        free(row_buf);
        free(pixel_buf);
        png_error(png, "out of memory");
    }
    pixels = pixel_buf;
    rows = row_buf;
    for (png_uint_32 y = 0; y < height; ++y)
        row_buf[y] = pixel_buf + (size_t)y * width;

    png_read_image(png, row_buf);
    png_read_end(png, NULL);
    png_destroy_read_struct(&png, &info, NULL);
    free(row_buf);

    out.pixels = pixel_buf;
    *image = out;
    return true;
}

void indexed_png_free(struct indexed_png *image)
{
    if (!image)
        return;
    free(image->pixels);
    *image = {};
}
