#pragma once
#include "module_abi.h"
#include <array>
#include <cstddef>
#include <cstdint>
#include <mdspan>
#include <optional>
#include <span>
#include <string_view>
#include <vector>

namespace wrf {

struct Color {
    std::uint8_t r{}, g{}, b{};
    bool operator==(const Color&) const = default;
};
using Palette = std::array<Color, 256>;
static_assert(sizeof(Palette) == WRF_PALETTE_BYTES);

// Palette indices by row and column: view[y, x]. A view does not own them.
// The unsigned size turns a negative row or column into one that the tests catch as too large.
using PixelView = std::mdspan<const std::uint8_t, std::dextents<std::size_t, 2>>;
using MutablePixelView = std::mdspan<std::uint8_t, std::dextents<std::size_t, 2>>;
constexpr int height_of(PixelView view) { return static_cast<int>(view.extent(0)); }
constexpr int width_of(PixelView view) { return static_cast<int>(view.extent(1)); }
// Some pixels of one row, for loops over the whole screen. They are faster than view[y, x] for every pixel.
constexpr auto row_of(auto view, int y, int x, int count) { return std::span(&view[y, x], std::size_t(count)); }

inline constexpr int screen_width = WRF_FRAME_WIDTH, screen_height = WRF_FRAME_HEIGHT;

// The picture that the player sees.
class Frame {
public:
    auto&& operator[](this auto&& self, int y, int x) { return self.view()[y, x]; }
    MutablePixelView view() { return MutablePixelView(pixels_.data(), screen_height, screen_width); }
    PixelView view() const { return PixelView(pixels_.data(), screen_height, screen_width); }
    std::span<std::uint8_t> pixels() { return pixels_; }
    std::span<const std::uint8_t> pixels() const { return pixels_; }
    void clear(std::uint8_t color = 0) { pixels_.fill(color); }
    bool operator==(const Frame&) const = default;

private:
    std::array<std::uint8_t, std::size_t{screen_width} * screen_height> pixels_{};
};

struct Image {
    int width{}, height{};
    Palette palette{};
    std::vector<std::uint8_t> pixels;

    MutablePixelView view() { return MutablePixelView(pixels.data(), height, width); }
    PixelView view() const { return PixelView(pixels.data(), height, width); }
};

// Equal pictures one below the other, such as the glyphs of a font.
struct Strip {
    int width{}, height{}, count{};
    std::vector<std::uint8_t> pixels;

    PixelView operator[](int index) const
    {
        const auto all = std::mdspan(pixels.data(), std::dextents<std::size_t, 3>(count, height, width));
        return PixelView(&all[index, 0, 0], height, width);
    }
};

// Nothing if the file is damaged or not an 8-bit indexed PNG.
std::optional<Image> decode_png(std::span<const std::uint8_t> file);

// All drawing below leaves out what lies outside the target.

// Draw every pixel except those of color 0.
void draw(MutablePixelView target, PixelView image, int left, int top);
// Draw the image stretched to width and height, also without color 0.
void draw_scaled(MutablePixelView target, PixelView image, int left, int top, int width, int height);
// Fill the target with copies of the image, starting at its column x and row y.
void draw_tiled(MutablePixelView target, PixelView image, int x, int y);
void fill(MutablePixelView target, int left, int top, int width, int height, std::uint8_t color);

// Draw one line of text. Characters that the font lacks leave a gap.
void draw_text(MutablePixelView target, const Strip& font, int left, int top, std::string_view text);
void draw_centered(MutablePixelView target, const Strip& font, int top, std::string_view text);

// The colors of a VGA screen, which has 64 levels, made darker by that many levels.
Palette vga_palette(const Palette& palette, int darker = 0);

}  // namespace wrf
