#pragma once
#include <cstdint>
#include <png.h>
#include <vector>

using Bytes = std::vector<std::uint8_t>;

// A PNG whose pixels are 0 and 1 like a chessboard.
inline Bytes make_png(int color_type, int depth, unsigned width, unsigned height)
{
    png_structp png = png_create_write_struct(PNG_LIBPNG_VER_STRING, nullptr, nullptr, nullptr);
    png_infop info = png_create_info_struct(png);
    Bytes file;
    png_set_write_fn(png, &file, [](png_structp p, png_bytep data, png_size_t size) {
        auto& out = *static_cast<Bytes*>(png_get_io_ptr(p));
        out.insert(out.end(), data, data + size);
    }, nullptr);
    png_set_IHDR(png, info, width, height, depth, color_type, PNG_INTERLACE_NONE, PNG_COMPRESSION_TYPE_DEFAULT,
                 PNG_FILTER_TYPE_DEFAULT);
    const png_color palette[] = {{1, 2, 3}, {40, 50, 60}};
    if (color_type == PNG_COLOR_TYPE_PALETTE) png_set_PLTE(png, info, palette, 2);
    png_write_info(png, info);
    for (unsigned y = 0; y < height; ++y) {
        Bytes row(width * 3);
        for (unsigned x = 0; x < width; ++x) row[x] = (x + y) % 2;
        png_write_row(png, row.data());
    }
    png_write_end(png, nullptr);
    png_destroy_write_struct(&png, &info);
    return file;
}
