#include "image.h"
#include "indexed_png.h"
#include "simd_blit.h"
#include <algorithm>
#include <bit>
#include <stdexcept>
#include <utility>

namespace wrf {
namespace {
// The part of a line that starts at the given place and lies inside the target.
struct Range { int first, last; };

Range visible(int start, int length, int limit) { return {std::max(0, start), std::min(limit, start + length)}; }

constexpr std::string_view font_order =
    "0123456789abcdefghijklmnopqrstuvwxyz .,':!?()-+[]/%"
    "\234<>\357`|$;ABCDEFGHIJKLMNOPQRSTUVWXYZ_&@#^{}*=~\1\2\3\4";

constexpr auto glyphs = [] {
    std::array<int, 256> table;
    table.fill(-1);
    for (std::size_t i = 0; i < font_order.size(); ++i)
        table[static_cast<unsigned char>(font_order[i])] = static_cast<int>(i);
    return table;
}();

// The same as draw(), whose vector code takes longer to start than a glyph takes to draw.
void draw_glyph(MutablePixelView target, PixelView glyph, int left, int top)
{
    const auto [x0, x1] = visible(left, width_of(glyph), width_of(target));
    const auto [y0, y1] = visible(top, height_of(glyph), height_of(target));
    for (int y = y0; y < y1; ++y)
        for (int x = x0; x < x1; ++x)
            if (const auto color = glyph[y - top, x - left]) target[y, x] = color;
}
}  // namespace

std::optional<Image> decode_png(std::span<const std::uint8_t> file)
{
    indexed_png png{};
    if (!indexed_png_decode(file.data(), file.size(), png)) return std::nullopt;
    Image image{static_cast<int>(png.width), static_cast<int>(png.height), {}, std::move(png.pixels)};
    image.palette = std::bit_cast<Palette>(png.palette);
    return image;
}

void draw(MutablePixelView target, PixelView image, int left, int top)
{
    const auto [x0, x1] = visible(left, width_of(image), width_of(target));
    const auto [y0, y1] = visible(top, height_of(image), height_of(target));
    if (x0 >= x1) return;
    for (int y = y0; y < y1; ++y)
        wrf_simd_blit_masked_u8(&target[y, x0], &image[y - top, x0 - left], static_cast<std::size_t>(x1 - x0));
}

void draw_scaled(MutablePixelView target, PixelView image, int left, int top, int width, int height)
{
    const auto [x0, x1] = visible(left, width, width_of(target));
    const auto [y0, y1] = visible(top, height, height_of(target));
    for (int y = y0; y < y1; ++y) {
        const int row = (y - top) * height_of(image) / height;
        for (int x = x0; x < x1; ++x)
            if (const auto color = image[row, (x - left) * width_of(image) / width]) target[y, x] = color;
    }
}

void draw_tiled(MutablePixelView target, PixelView image, int x, int y)
{
    const int width = width_of(image), height = height_of(image);
    if (width <= 0 || height <= 0) throw std::invalid_argument("an empty image cannot fill the screen");
    if (x < 0 || y < 0) throw std::invalid_argument("a tiled image starts at one of its own pixels");
    for (int row = 0; row < height_of(target); ++row) {
        const int source_row = (y + row) % height;
        int source = x % width;
        for (int column = 0; column < width_of(target);) {
            const int count = std::min(width - source, width_of(target) - column);
            std::copy_n(&image[source_row, source], count, &target[row, column]);
            column += count;
            source = 0;
        }
    }
}

void fill(MutablePixelView target, int left, int top, int width, int height, std::uint8_t color)
{
    const auto [x0, x1] = visible(left, width, width_of(target));
    const auto [y0, y1] = visible(top, height, height_of(target));
    if (x0 >= x1) return;
    for (int y = y0; y < y1; ++y) std::fill_n(&target[y, x0], x1 - x0, color);
}

void draw_text(MutablePixelView target, const Strip& font, int left, int top, std::string_view text)
{
    for (const char character : text) {
        const int glyph = glyphs[static_cast<unsigned char>(character)];
        if (glyph >= 0 && glyph < font.count) draw_glyph(target, font[glyph], left, top);
        left += font.width;
    }
}

void draw_centered(MutablePixelView target, const Strip& font, int top, std::string_view text)
{
    draw_text(target, font, (width_of(target) - static_cast<int>(text.size()) * font.width) / 2, top, text);
}

Palette vga_palette(const Palette& palette, int darker)
{
    const auto level = [darker](std::uint8_t channel) {
        const int dac = std::max(0, (channel >> 2) - darker);
        return static_cast<std::uint8_t>(dac << 2 | dac >> 4);
    };
    Palette shown;
    std::ranges::transform(palette, shown.begin(),
                           [&](Color c) { return Color{level(c.r), level(c.g), level(c.b)}; });
    return shown;
}

}  // namespace wrf
