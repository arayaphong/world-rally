// The last step of a picture of the race (ROAD +0x49729, +0x4826d).
#include "road_view.h"
#include <algorithm>
#include <array>
#include <cmath>
#include <initializer_list>

namespace road {
namespace {
constexpr int width = wrf::screen_width, height = wrf::screen_height;
// The normal view uses the last entry of the screen-shift table, which is 320 dwords.
constexpr int shift_rows = 4;

// The first pixel and the number of rows of a column that has nothing to show.
struct Gap { int x, y, rows; };

// Fill the gaps in order with the pixel before or after. After the last pixel of a row comes the next row.
void fill_gaps(std::span<std::uint8_t> pixels, std::initializer_list<Gap> gaps, int neighbor)
{
    for (const auto [x, y, rows] : gaps)
        for (int row = y; row < y + rows; ++row)
            pixels[row * width + x] = pixels[row * width + x + neighbor];
}

// Reading along a slope crosses the ends of the rows. ROAD first fills the corners, from the outside in.
void fill_corners(std::span<std::uint8_t> pixels, int mode, int angle)
{
    if (mode == 2 && angle >= 0) {
        fill_gaps(pixels, {{319, 154, 30}, {318, 161, 20}}, 1);
        fill_gaps(pixels, {{0, 20, 34}, {1, 20, 20}, {2, 20, 6}}, -1);
    } else if (mode == 2) {
        fill_gaps(pixels, {{0, 156, 28}, {1, 169, 16}}, -1);
        fill_gaps(pixels, {{319, 19, 36}, {318, 19, 22}}, 1);
    } else if (mode == 3 && angle >= 3) {
        fill_gaps(pixels, {{319, 134, 43}, {318, 143, 34}, {317, 151, 26}, {316, 161, 16}, {315, 171, 6}}, 1);
        fill_gaps(pixels, {{0, 25, 52}, {1, 25, 44}, {2, 25, 34}, {3, 25, 26}, {4, 25, 15}, {5, 25, 7}}, -1);
    } else if (mode == 3 && angle < -3) {
        fill_gaps(pixels, {{0, 135, 44}, {1, 144, 35}, {2, 152, 27}, {3, 162, 17}, {4, 172, 7}}, -1);
        fill_gaps(pixels, {{319, 24, 52}, {318, 24, 44}, {317, 24, 34}, {316, 24, 26}, {315, 24, 15}, {314, 24, 7}}, 1);
    }
}

// The rows of the world that a turned picture may read. The outermost ones go on above and below.
struct Rows {
    int first, last;

    bool hold(int low, int high) const { return low >= first * width && high < (last + 1) * width; }
    int inside(int pixel) const
    {
        const int x = (pixel % width + width) % width;
        if (pixel < first * width) return first * width + x;
        if (pixel >= (last + 1) * width) return last * width + x;
        return pixel;
    }
};
}  // namespace

int rotation_mode(const wrf::Setup& setup) { return std::min<int>(setup.rotation, 3); }

void draw_turned(wrf::Frame& target, wrf::Frame& world, std::span<const std::int16_t, 512> sine, int mode, double steering)
{
    target.clear();
    const auto source = world.pixels();
    if (!mode) {
        std::ranges::copy(source.subspan((1 + shift_rows) * width, (198 - shift_rows) * width),
                          target.pixels().subspan(width).begin());
        return;
    }
    const int angle = std::clamp(static_cast<int>(std::floor(steering * 2)), -3 * mode, 3 * mode);
    fill_corners(source, mode, angle);
    // One step to the right on the screen in the world, in 1/256 pixels. The view is 256/250 times as large.
    const int dx = sine[(angle + 128) & 511] * 250 / 256;
    const int dy = sine[angle & 511] * 250 / 256;
    std::array<int, width> offsets; // of the pixels of one row from its start
    for (int x = 0; x < width; ++x) offsets[x] = ((x + 1) * dx >> 8) + ((x + 1) * dy >> 8) * width;
    const auto [lowest, highest] = std::ranges::minmax(offsets);
    const Rows rows = mode == 1 ? Rows{0, height - 1} : Rows{1, height - 2};

    int start_x = width / 2 * 256 - dx * 160 + dy * 100;
    int start_y = height / 2 * 256 - dy * 160 - dx * 100;
    for (int y = 1; y <= 196 - shift_rows; ++y, start_x -= dy, start_y += dx) {
        const int start = (2 + shift_rows + (start_y >> 8)) * width + (start_x >> 8);
        const auto line = target.pixels().subspan(y * width, width);
        if (rows.hold(start + lowest, start + highest))
            for (int x = 0; x < width; ++x) line[x] = source[start + offsets[x]];
        else
            for (int x = 0; x < width; ++x) line[x] = source[rows.inside(start + offsets[x])];
    }
}

}  // namespace road
