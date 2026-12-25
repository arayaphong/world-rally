#include "indexed_png.h"
#include "require.h"
#include <cstdint>
#include <cstring>
#include <png.h>
#include <vector>

namespace {
using Bytes = std::vector<std::uint8_t>;
constexpr unsigned width = 7, height = 5;

Bytes make_png(int color_type, int depth)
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

bool rejected(const Bytes& file)
{
    // An exact copy lets AddressSanitizer see a read past the end.
    const Bytes copy(file.begin(), file.end());
    indexed_png image{};
    image.width = 99;
    const bool decoded = indexed_png_decode(copy.data(), copy.size(), &image);
    if (decoded) indexed_png_free(&image);
    return !decoded && image.width == 99 && !image.pixels;
}
}  // namespace

int main()
{
    const Bytes good = make_png(PNG_COLOR_TYPE_PALETTE, 8);
    indexed_png image{};
    require(indexed_png_decode(good.data(), good.size(), &image), "an indexed PNG decodes");
    require(image.width == width && image.height == height && image.pixel_count == width * height, "size");
    require(image.palette[0] == 1 && image.palette[5] == 60 && image.palette[6] == 0, "palette");
    for (unsigned i = 0; i < image.pixel_count; ++i)
        require(image.pixels[i] == (i % width + i / width) % 2, "pixels");
    indexed_png_free(&image);
    require(!image.pixels && !image.width, "free clears the image");
    indexed_png_free(&image);

    for (std::size_t size = 0; size < good.size(); ++size)
        require(rejected(Bytes(good.begin(), good.begin() + size)), "a cut PNG is rejected");
    require(rejected(make_png(PNG_COLOR_TYPE_RGB, 8)), "true colour is rejected");
    require(rejected(make_png(PNG_COLOR_TYPE_GRAY, 8)), "grey is rejected");
    require(rejected(make_png(PNG_COLOR_TYPE_PALETTE, 1)), "other depths are rejected");
    Bytes damaged = good;
    damaged[damaged.size() - 20] ^= 0x55; // in the compressed pixels, or their checksum
    require(rejected(damaged), "a wrong checksum is rejected");
}
