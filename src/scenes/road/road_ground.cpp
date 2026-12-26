#include "road_ground.h"
#include <algorithm>
#include <bit>
#include <cstddef>
#include <span>

namespace road {
namespace {
constexpr int fixed = 65536;
constexpr int projection_scale = 51200; // the width of the road on the screen is this divided by the depth
constexpr int tile_height = 32;

// ROAD divides a turn into 1440 units.
int angle_of(const Segment& segment) { return -(segment.heading >> 3); }

// The same angle, less than half a turn from another one. A unit is one of the 1440 parts.
int nearest_angle(int angle, int other, int unit)
{
    const int half_turn = 720 * unit;
    if (angle - other >= half_turn) return angle - 2 * half_turn;
    if (angle - other <= -half_turn) return angle + 2 * half_turn;
    return angle;
}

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
        const int tile = row.segment->surface[side];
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

RoadGeometry::RoadGeometry(const TrackData& track, int position, const Camera& camera)
{
    bend(track, position, camera.yaw);
    lay_rows(track, position, camera);
}

void RoadGeometry::bend(const TrackData& track, int position, int yaw)
{
    const int index = position / section, passed = position % section;
    int angle = angle_of(track.segment_at(index));
    const int next_angle = nearest_angle(angle_of(track.segment_at(index + 1)), angle, 1);
    const int road_yaw = angle * fixed + (next_angle - angle) * (fixed / section) * passed;
    const int view_angle = nearest_angle(yaw, road_yaw, fixed) / section;

    // The road starts at the depth 64 with no bend. ROAD keeps the fraction that it has there.
    std::int64_t x = 0;
    int depth = section - passed;
    for (int i = 0; i <= view_distance / section; ++i, depth += section) {
        angle = nearest_angle(angle_of(track.segment_at(index + i)), angle, 1);
        const int increment = angle * (fixed / section) - view_angle;
        const auto part = std::span(curve_).subspan(depth, section);
        for (auto& bent : part) {
            x += increment;
            bent = static_cast<std::int16_t>(x >> 16);
        }
        if (i == 0) {
            const int offset = curve_[section];
            x -= std::int64_t{offset} * fixed;
            for (auto& bent : part) bent = static_cast<std::int16_t>(bent - offset);
        }
    }
}

void RoadGeometry::lay_rows(const TrackData& track, int position, const Camera& camera)
{
    int near = section;
    int length = section - position % section;
    first_end_ = near + length;
    int horizon = height - 1;
    for (int i = position / section; near < view_distance - section; ++i) {
        const Segment& segment = track.segment_at(i);
        const int start_height = camera.y - segment.elevation;
        const int end_height = camera.y - track.segment_at(i + 1).elevation;
        const auto slope_at = [&](int depth) { return static_cast<int>(std::int64_t{camera.slope} * (depth - section) >> 16); };
        const int near_height = start_height + ((end_height - start_height) * (section - length) >> 6) + slope_at(near);
        const int far = near + length;
        const int far_height = end_height + slope_at(far);
        horizon = std::min(horizon, 101 + far_height * 64 / std::min(far, view_distance - 1));
        horizons_[horizon_count_++] = horizon;
        lay_segment(segment, near, length, near_height, far_height, camera.x);
        near = far;
        length = section;
    }
}

void RoadGeometry::lay_segment(const Segment& segment, int near, int length, int near_height, int far_height, int camera_x)
{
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
        if (row.segment) continue; // a nearer hill hides this one
        row.segment = &segment;
        row.width = after(near_width, width_step, bottom - y);
        row.depth = projection_scale / row.width;
        const int passed = section - length; // of this segment, before the near end
        const int along = std::min(row.depth - near + passed, section - 1);
        row.tile_row = along / 2;
        row.shade = std::max(0, (row.depth - section) / -160 + 3);
        row.left = after(near_middle, middle_step, bottom - y) + center(near + along - passed) * 64 / row.depth - row.width / 2;
    }
}

int RoadGeometry::center(int depth) const { return curve_[std::clamp(depth, 0, static_cast<int>(curve_.size()) - 1)]; }

int RoadGeometry::clip_y(int depth) const
{
    if (depth < first_end_) return height - 1;
    return horizons_[std::min((depth - first_end_) / section, horizon_count_ - 1)];
}

void draw_ground(wrf::MutablePixelView target, const RoadGeometry& geometry, wrf::PixelView tiles, bool textured)
{
    for (int y = 0; const GroundRow& row : geometry.rows()) {
        if (row.segment) draw_row(wrf::row_of(target, y, 0, width), row, tiles, textured);
        ++y;
    }
}

}  // namespace road
