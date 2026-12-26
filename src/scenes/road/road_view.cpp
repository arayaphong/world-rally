// Scotland's final framebuffer presentation (ROAD +0x49729, +0x4826d).
#include "road_render.h"

#include <algorithm>
#include <cmath>
#include <initializer_list>

namespace road {
namespace {
// The normal race view uses the final entry of the screen-shift table (320 dwords).
constexpr int shift_rows = 4;

struct EdgeStrip { int start, rows; };

void extend_columns(RoadFrame& frame, std::initializer_list<EdgeStrip> strips, int neighbor)
{
    for (auto strip : strips)
        for (int i = 0; i < strip.rows; ++i) {
            int pixel = strip.start + i * width;
            frame[pixel] = frame[pixel + neighbor];
        }
}

// The tilted sampler crosses the ends of source scanlines. ROAD fills these strips
// from their neighbors, outside in, before reading the zoomed image.
void repair_corners(RoadFrame& frame, unsigned mode, int angle)
{
    if (mode == 2 && angle >= 0) {
        extend_columns(frame, {{0xc1bf,30},{0xca7e,20}}, 1);
        extend_columns(frame, {{0x1900,34},{0x1901,20},{0x1902,6}}, -1);
    } else if (mode == 2) {
        extend_columns(frame, {{0xc300,28},{0xd341,16}}, -1);
        extend_columns(frame, {{0x18ff,36},{0x18fe,22}}, 1);
    } else if (mode == 3 && angle >= 3) {
        extend_columns(frame, {{0xa8bf,43},{0xb3fe,34},{0xbdfd,26},{0xca7c,16},{0xd6fb,6}}, 1);
        extend_columns(frame, {{0x1f40,52},{0x1f41,44},{0x1f42,34},{0x1f43,26},{0x1f44,15},{0x1f45,7}}, -1);
    } else if (mode == 3 && angle < -3) {
        extend_columns(frame, {{0xa8c0,44},{0xb401,35},{0xbe02,27},{0xca83,17},{0xd704,7}}, -1);
        extend_columns(frame, {{0x1f3f,52},{0x1f3e,44},{0x1f3d,34},{0x1f3c,26},{0x1f3b,15},{0x1f3a,7}}, 1);
    }
}
}

unsigned rotation_mode(const wrf::Setup& setup) { return std::min<unsigned>(setup.rotation, 3); }

void present_road_view(RoadFrame& world, RoadFrame& displayed, const CommonAssets& common, unsigned mode, double steering)
{
    displayed.fill(0);
    if (!mode) {
        std::copy_n(world.begin() + (1 + shift_rows) * width, (198 - shift_rows) * width,
                    displayed.begin() + width);
        return;
    }
    const int limit = int(mode) * 3;
    const int angle = std::clamp(int(std::floor(steering * 2)), -limit, limit);
    repair_corners(world, mode, angle);
    const int dx = common.view_sine[(angle + 128) & 511] * 250 / 256;
    const int dy = common.view_sine[angle & 511] * 250 / 256;
    std::array<int, width> column;
    for (int x = 0; x < width; ++x)
        column[x] = (((x+1)*dx) >> 8) + (((x+1)*dy) >> 8) * width;
    const auto [min_it, max_it] = std::minmax_element(column.begin(), column.end());
    const int min_col = *min_it, max_col = *max_it;

    int start_x = width/2 * 256 - dx*160 + dy*100;
    int start_y = height/2 * 256 - dy*160 - dx*100;
    const int world_size = int(world.size());
    for (int y = 1; y <= 196 - shift_rows; ++y, start_x -= dy, start_y += dx) {
        const int first = (2 + shift_rows + (start_y >> 8)) * width + (start_x >> 8);
        uint8_t* dst = displayed.data() + y * width;
        const int lo = first + min_col, hi = first + max_col;
        if (mode >= 2 ? (lo >= width && hi < (height - 1) * width)
                                      : (lo >= 0 && hi < world_size)) {
            for (int x = 0; x < width; ++x)
                dst[x] = world[first + column[x]];
            continue;
        }
        for (int x = 0; x < width; ++x) {
            int sample = first + column[x];
            // Modes 2/3 extend the top and bottom rows into sampler padding.
            if (mode >= 2) {
                if (sample < width) {
                    int sx = sample % width;
                    if (sx < 0) sx += width;
                    sample = width + sx;
                } else if (sample >= (height - 1) * width) {
                    sample = (height - 2) * width + (sample % width);
                }
            } else if (sample < 0 || sample >= world_size) {
                continue;
            }
            dst[x] = world[sample];
        }
    }
}
}
