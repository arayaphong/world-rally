#include "road_ground.h"
#include <algorithm>

namespace scotland {
namespace {
constexpr int fixed = 65536, projection_scale = 51200;

int track_angle(const Segment& track) { return -(track.heading >> 3); }

// ROAD uses 1440 angular units per turn. Keep adjacent rows on the same turn.
int unwrap_angle(int angle, int around, int unit)
{
    int delta = angle - around;
    if (delta >= 720 * unit) return angle - 1440 * unit;
    if (delta <= -720 * unit) return angle + 1440 * unit;
    return angle;
}

int32_t swapped_words(int n)
{
    const uint32_t u = uint32_t(n);
    return int32_t((u << 16) | (u >> 16));
}
}

RoadGeometry::RoadGeometry(const Course& course, int position, int camera_x, int camera_y,
                           int slope, int yaw)
{
    const int index = position / section;
    const int sub = position % section;
    int angle = track_angle(course.segment_at(index));
    const int next_angle = unwrap_angle(track_angle(course.segment_at(index + 1)), angle, 1);
    const int local_yaw = angle * fixed + (next_angle - angle) * (fixed / section) * sub;
    const int view_angle = unwrap_angle(yaw, local_yaw, fixed) / section;

    // The 64 per-unit samples start ahead of the camera at z=64-sub.
    // ROAD anchors sample z=64 to x=0, retaining the fractional accumulator.
    int64_t x = 0;
    int depth = section - sub;
    for (int i = 0; i < view_distance / section + 1; ++i) {
        angle = unwrap_angle(track_angle(course.segment_at(index + i)), angle, 1);
        const int increment = angle * (fixed / section) - view_angle;
        for (int u = 0; u < section; ++u) {
            x += increment;
            curve[depth + u] = int16_t(x >> 16);
        }
        if (i == 0) {
            const int offset = curve[section];
            x -= int64_t(offset) * fixed;
            for (int u = 0; u < section; ++u)
                curve[depth + u] -= offset;
        }
        depth += section;
    }

    int near = section;
    int length = section - sub;
    first_far = near + length;
    int horizon = height - 1;
    for (int i = index; near < view_distance - section; ++i) {
        const Segment& track = course.segment_at(i);
        const int h0 = camera_y - track.elevation;
        const int h1 = camera_y - course.segment_at(i + 1).elevation;
        const int near_height = h0 + ((h1 - h0) * (section - length) >> 6)
                                  + (int64_t(slope) * (near - section) >> 16);
        const int far = near + length;
        const int far_height = h1 + (int64_t(slope) * (far - section) >> 16);
        const int far_capped = std::min(far, view_distance - 1);
        const int high = 100 + near_height * 64 / near;
        const int low = 100 + far_height * 64 / far_capped;
        horizon = std::min(horizon, low + 1);
        edges[edge_count++] = horizon;

        if (high > low && high >= 0 && low < height) {
            const int y_count = high - low;
            const int w0 = projection_scale / near;
            const int w1 = projection_scale / far_capped;
            const int c0 = width / 2 + camera_x * 64 / near;
            const int c1 = width / 2 + camera_x * 64 / far;
            const int width_step = (w0 - w1) * fixed / y_count;
            const int center_step = swapped_words(c0 - c1) / y_count;
            for (int y = std::min(high, height - 2); y > low && y >= 0; --y) {
                GroundRow& row = rows[y];
                if (row.track) continue;
                const int dy = high - y;
                row.track = &track;
                row.width = (int64_t(w0) * fixed - int64_t(dy) * width_step) >> 16;
                row.depth = projection_scale / row.width;
                const int sample = std::min(row.depth - near + section - length, section - 1);
                row.texture_y = sample / 2;
                row.shade = std::max(0, (row.depth - section) / -160 + 3);
                const int line_center = (int64_t(c0) * fixed - int64_t(dy) * center_step) >> 16;
                row.left = line_center + center(near + sample - (section - length)) * 64 / row.depth - row.width / 2;
            }
        }
        near = far;
        length = section;
    }
}

int RoadGeometry::center(int depth) const
{
    return curve[std::clamp(depth, 0, int(curve.size()) - 1)];
}

int RoadGeometry::clip_y(int depth) const
{
    if (depth < first_far) return height - 1;
    return edges[std::min((depth - first_far) / section, edge_count - 1)];
}

void paint_ground_row(const GroundRow& row, const Image& tiles, bool textured,
                      uint8_t* pixels, float* depths)
{
    if (!row.track) return;
    const int stride = int(tiles.w);
    const uint32_t step = (uint32_t(stride) << 16) / row.width;
    const uint32_t increment = (step << 16) | uint32_t(row.shade);
    const float reciprocal = 1.0f / row.depth;
    int start = row.left % row.width;
    if (start > 0) start -= row.width;
    for (; start < width; start += row.width) {
        const int side = start < row.left ? 0 : start == row.left ? 1 : 2;
        unsigned surface = row.track->surface[side];
        if (surface >= tiles.h / 32) continue;
        const int first = std::max(start, 0), end = std::min(start + row.width, width);
        const int base = surface * 32 * stride;
        if (!textured) {
            std::fill(pixels + first, pixels + end, uint8_t(tiles.pixels[base] + row.shade));
        } else {
            const uint8_t* source = tiles.pixels.data() + base + row.texture_y * stride +
                                    ((uint32_t(first - start) * step) >> 16);
            // ROAD starts the fractional sample at the entry into its unrolled loop.
            // 0x171000 is the measured DOS/4GW object base, not a host address.
            constexpr uint32_t raster_address = 0x171000u + 0x537c6u;
            uint32_t acc = raster_address + 9 * (width - (end - first));
            for (int x = first; x < end; ++x) {
                acc = (acc & 0xffffff00u) | *source;
                const uint32_t next = acc + increment;
                pixels[x] = uint8_t(next);
                if (x + 1 < end) source += (step >> 16) + (next < acc);
                acc = next;
            }
        }
        std::fill(depths + first, depths + end, reciprocal);
    }
}
}
