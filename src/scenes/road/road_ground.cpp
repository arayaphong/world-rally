#include "road_ground.h"
#include <algorithm>
#include <bit>
#include <cstddef>
#include <cstdint>
#include <span>

namespace road {
namespace {
constexpr int fixed = 65536;
constexpr int projection_scale = 51200; // the width of the road on the screen is this divided by the depth
constexpr int tile_height = 32;

int swap_words(int number) { return static_cast<int>(std::rotl(static_cast<std::uint32_t>(number), 16)); }

// Draw pixels of one row of a tile. They start at an offset of source.
void draw_tile_row(std::span<std::uint8_t> target, std::span<const std::uint8_t> source, std::uint32_t step, int shade)
{
    // ROAD keeps the color in the low byte of the fraction, so the shade of a bright color carries into it.
    // It starts with the address of the entry into its unrolled loop. 0x171000 is the measured DOS/4GW object base.
    constexpr std::uint32_t loop_address = 0x171000 + 0x537c6;
    const std::uint32_t increment = step << 16 | static_cast<std::uint32_t>(shade);
    std::uint32_t fraction = loop_address + 9 * (width - static_cast<std::uint32_t>(target.size()));
    std::size_t at = 0;
    for (auto& pixel : target) {
        fraction = (fraction & 0xffffff00) | source[at];
        const std::uint32_t next = fraction + increment;
        pixel = static_cast<std::uint8_t>(next);
        at += (step >> 16) + (next < fraction);
        fraction = next;
    }
}

void draw_row(std::span<std::uint8_t> target, const GroundRow& row, wrf::PixelView tiles, bool textured)
{
    const std::span all_tiles(tiles.data_handle(), tiles.size());
    const int tile_width = wrf::width_of(tiles);
    const std::uint32_t step = (static_cast<std::uint32_t>(tile_width) << 16) / row.width;
    int left = row.left % row.width;
    if (left > 0) left -= row.width;
    for (; left < width; left += row.width) {
        const int side = left < row.left ? 0 : left == row.left ? 1 : 2;
        const int tile = row.road->surface[side];
        if (tile >= wrf::height_of(tiles) / tile_height) continue;
        const int first = std::max(left, 0), end = std::min(left + row.width, width);
        const auto pixels = target.subspan(first, end - first);
        const auto colors = all_tiles.subspan(tile * tile_height * tile_width);
        if (textured)
            draw_tile_row(pixels, colors.subspan(row.tile_row * tile_width + ((first - left) * step >> 16)), step, row.shade);
        else
            std::ranges::fill(pixels, static_cast<std::uint8_t>(colors[0] + row.shade));
    }
}
}  // namespace

RoadGeometry::RoadGeometry(const WorldView& view) : view_(view)
{
    const ViewCamera& camera = view.camera;
    int near = section;
    int length = section - view.passed;
    first_end_ = near + length;
    int horizon = height - 1;
    for (int i = 0; near < view_distance - section; ++i) {
        const int start_height = camera.y - view.row(i).elevation;
        const int end_height = camera.y - view.row(i + 1).elevation;
        const auto slope_at = [&](int depth) { return static_cast<int>(std::int64_t{camera.slope} * (depth - section) >> 16); };
        const int near_height = start_height + ((end_height - start_height) * (section - length) >> 6) + slope_at(near);
        const int far = near + length;
        const int far_height = end_height + slope_at(far);
        horizon = std::min(horizon, 101 + far_height * 64 / std::min(far, view_distance - 1));
        horizons_[horizon_count_++] = horizon;
        lay_row(view.row(i), near, length, near_height, far_height);
        near = far;
        length = section;
    }
}

void RoadGeometry::lay_row(const ViewRow& road, int near, int length, int near_height, int far_height)
{
    const int camera_x = view_.camera.x;
    const int far = near + length, visible_far = std::min(far, view_distance - 1);
    const int bottom = 100 + near_height * 64 / near;
    const int top = 100 + far_height * 64 / visible_far;
    if (bottom <= top || bottom < 0 || top >= height) return;

    // The width and the middle of the road change evenly from row to row.
    const int near_width = projection_scale / near, far_width = projection_scale / visible_far;
    const int near_middle = width / 2 + camera_x * 64 / near, far_middle = width / 2 + camera_x * 64 / far;
    const int width_step = (near_width - far_width) * fixed / (bottom - top);
    const int middle_step = swap_words(near_middle - far_middle) / (bottom - top);
    const auto after = [](int start, int step, int count) {
        return static_cast<int>((std::int64_t{start} * fixed - std::int64_t{count} * step) >> 16);
    };
    for (int y = std::min(bottom, height - 2); y > top && y >= 0; --y) {
        GroundRow& row = rows_[y];
        if (row.road) continue; // a nearer hill hides this one
        row.road = &road;
        row.width = after(near_width, width_step, bottom - y);
        row.depth = projection_scale / row.width;
        const int passed = section - length; // of this row, before the near end
        const int along = std::min(row.depth - near + passed, section - 1);
        row.tile_row = along / 2;
        row.shade = std::max(0, (row.depth - section) / -160 + 3);
        row.left = after(near_middle, middle_step, bottom - y) + view_.bend_at(near + along - passed) * 64 / row.depth - row.width / 2;
    }
}

int RoadGeometry::clip_y(int depth) const
{
    if (depth < first_end_) return height - 1;
    return horizons_[std::min((depth - first_end_) / section, horizon_count_ - 1)];
}

void draw_ground(wrf::MutablePixelView target, const RoadGeometry& geometry, wrf::PixelView tiles, bool textured)
{
    for (int y = 0; const GroundRow& row : geometry.rows()) {
        if (row.road) draw_row(wrf::row_of(target, y, 0, width), row, tiles, textured);
        ++y;
    }
}

}  // namespace road
