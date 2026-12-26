#include "indexed_png.h"
#include "make_png.h"
#include "require.h"
#include <cstdint>
#include <cstring>

namespace {
constexpr unsigned width = 7, height = 5;

Bytes make_png(int color_type, int depth) { return ::make_png(color_type, depth, width, height); }

bool rejected(const Bytes& file)
{
    // An exact copy lets AddressSanitizer see a read past the end.
    const Bytes copy(file.begin(), file.end());
    indexed_png image{};
    image.width = 99;
    const bool decoded = indexed_png_decode(copy.data(), copy.size(), image);
    return !decoded && image.width == 99 && image.pixels.empty();
}
}  // namespace

int main()
{
    const Bytes good = make_png(PNG_COLOR_TYPE_PALETTE, 8);
    indexed_png image{};
    require(indexed_png_decode(good.data(), good.size(), image), "an indexed PNG decodes");
    require(image.width == width && image.height == height && image.pixels.size() == width * height, "size");
    require(image.palette[0] == 1 && image.palette[5] == 60 && image.palette[6] == 0, "palette");
    for (unsigned i = 0; i < image.pixels.size(); ++i)
        require(image.pixels[i] == (i % width + i / width) % 2, "pixels");

    for (std::size_t size = 0; size < good.size(); ++size)
        require(rejected(Bytes(good.begin(), good.begin() + size)), "a cut PNG is rejected");
    require(rejected(make_png(PNG_COLOR_TYPE_RGB, 8)), "true colour is rejected");
    require(rejected(make_png(PNG_COLOR_TYPE_GRAY, 8)), "grey is rejected");
    require(rejected(make_png(PNG_COLOR_TYPE_PALETTE, 1)), "other depths are rejected");
    Bytes damaged = good;
    damaged[damaged.size() - 20] ^= 0x55; // in the compressed pixels, or their checksum
    require(rejected(damaged), "a wrong checksum is rejected");
}
