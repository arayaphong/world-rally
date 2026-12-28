#include "ground_colors.h"
#include "course_strip.h"
#include <algorithm>
#include <cmath>
#include <format>

namespace road {
namespace {
constexpr int tile_height = 32, cell_width = 16, cell_height = tile_height / GroundTile::parts;

struct Sum {
    std::array<double, 3> color{};
    int count{};

    void add(const std::array<double, 3>& more, int times)
    {
        for (std::size_t i = 0; i < color.size(); ++i) color[i] += more[i] * times;
        count += times;
    }
    std::array<double, 3> mean() const { return {color[0] / count, color[1] / count, color[2] / count}; }
    MeshColor shown() const
    {
        MeshColor result;
        for (std::size_t i = 0; i < color.size(); ++i) result[i] = static_cast<std::uint8_t>(std::lround(mean()[i]));
        return result;
    }
};

double difference(const std::array<double, 3>& a, const std::array<double, 3>& b) { return std::hypot(a[0] - b[0], a[1] - b[1], a[2] - b[2]); }

std::array<double, 3> cell_color(const wrf::Image& picture, int left, int top)
{
    Sum sum;
    for (int y = top; y < top + cell_height; ++y)
        for (int x = left; x < left + cell_width; ++x) {
            const wrf::Color color = picture.palette[picture.view()[y, x]];
            sum.add({double(color.r), double(color.g), double(color.b)}, 1);
        }
    return sum.mean();
}

GroundTile tile_at(const wrf::Image& picture, int top)
{
    constexpr double alike = 11; // cells next to each other that make up one run
    constexpr float width = 2 * CourseStrip::road_half_width;
    const float unit = width / static_cast<float>(picture.width);
    GroundTile tile;
    Sum whole;
    for (int part = 0; part < GroundTile::parts; ++part) {
        auto& runs = tile.runs[static_cast<std::size_t>(part)];
        Sum run;
        int start = 0;
        const auto finish = [&](int end) { runs.push_back({static_cast<float>(start) * unit, static_cast<float>(end) * unit, run.shown()}); };
        for (int x = 0; x + cell_width <= picture.width; x += cell_width) {
            const auto color = cell_color(picture, x, top + part * cell_height);
            whole.add(color, 1);
            if (run.count && difference(color, run.mean()) > alike) {
                finish(x);
                run = {};
                start = x;
            }
            run.add(color, 1);
        }
        finish(picture.width);
    }
    tile.average = whole.shown();
    return tile;
}
}  // namespace

GroundColors load_ground(const wrf::Host& host, std::string_view level)
{
    const auto picture = wrf::load_image(host, std::format("assets/BACK/BLOX{}.png", level));
    GroundColors ground{picture.palette, {}};
    for (int top = 0; top + tile_height <= picture.height; top += tile_height) ground.tiles.push_back(tile_at(picture, top));
    return ground;
}

}  // namespace road
