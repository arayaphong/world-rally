#include "road_sky.h"
#include "simd_blit.h"
#include <algorithm>
#include <cstddef>
#include <cstdint>

namespace road {
namespace {
// The column of a picture at the left edge of the screen.
int first_column(int left, int picture_width)
{
    const int column = -left % picture_width;
    return column < 0 ? column + picture_width : column;
}
}  // namespace

int skyline_left(const Camera& camera) { return std::min(0, static_cast<int>(camera.front_scroll >> 17)); }
int sky_left(const Camera& camera) { return static_cast<int>(camera.back_scroll >> 17); }

void draw_sky(wrf::MutablePixelView target, wrf::PixelView sky, wrf::PixelView skyline, const Camera& camera)
{
    const int sky_width = wrf::width_of(sky), skyline_width = wrf::width_of(skyline);
    const int sky_start = first_column(sky_left(camera), sky_width);
    const int skyline_start = first_column(skyline_left(camera), skyline_width);
    // The camera climbs or looks down: both pictures move down, the sky a little further.
    const int rise = camera.y * 64 + static_cast<int>(std::int64_t{camera.slope} * 2560 >> 10);
    const int sky_top = rise / 2048, skyline_top = rise / 2368;
    for (int y = 0; y < wrf::height_of(target); ++y) {
        // Above and below a picture its first and last rows go on.
        const int sky_row = std::clamp(y - sky_top, 0, wrf::height_of(sky) - 1);
        const int skyline_row = std::clamp(y - skyline_top, 0, wrf::height_of(skyline) - 1);
        int sky_x = sky_start, skyline_x = skyline_start;
        for (int x = 0; x < wrf::width_of(target);) {
            const int count = std::min({wrf::width_of(target) - x, sky_width - sky_x, skyline_width - skyline_x});
            wrf_simd_blend_sky_u8(&target[y, x], &skyline[skyline_row, skyline_x], &sky[sky_row, sky_x],
                                  static_cast<std::size_t>(count));
            x += count;
            sky_x = (sky_x + count) % sky_width;
            skyline_x = (skyline_x + count) % skyline_width;
        }
    }
}

}  // namespace road
