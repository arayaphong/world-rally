#include "road_assets.h"
#include "little_endian.h"
#include "road_course_config.h"
#include <algorithm>
#include <format>
#include <stdexcept>
#include <string>
#include <string_view>
#include <utility>

namespace road {
namespace {
Sprite without_palette(wrf::Image image) { return {image.width, image.height, std::move(image.pixels)}; }

Sprite load_sprite(const wrf::Host& host, const std::string& path, int width, int height)
{
    return without_palette(wrf::load_image(host, path, width, height));
}

// The pictures 00.png, 01.png and so on of a folder.
std::vector<Sprite> load_folder(const wrf::Host& host, std::string_view folder, unsigned count)
{
    std::vector<Sprite> sprites;
    sprites.reserve(count);
    for (unsigned i = 0; i < count; ++i)
        sprites.push_back(without_palette(wrf::load_image(host, std::format("{}/{:02}.png", folder, i))));
    return sprites;
}

std::array<std::int16_t, 512> load_view_sine(const wrf::Host& host)
{
    constexpr const char* path = "assets/DATA/SIN512.BIN";
    const wrf::Bytes file = host.read(path);
    if (file.size() != 1280) throw std::runtime_error(std::format("{}: invalid sine table", path));
    std::array<std::int16_t, 512> sine;
    for (std::size_t i = 0; i < sine.size(); ++i) sine[i] = static_cast<std::int16_t>(wrf::load_le<std::uint16_t>(file, 2 * i));
    return sine;
}

// Two bytes for each row. The file may go on after the last row.
std::vector<Point> load_minimap_points(const wrf::Host& host, const std::string& path, std::size_t rows)
{
    const wrf::Bytes file = host.read(path);
    if (file.size() < 2 * rows) throw std::runtime_error(std::format("{}: truncated minimap points", path));
    std::vector<Point> points;
    points.reserve(rows);
    for (std::size_t i = 0; i < rows; ++i) points.push_back({file[2 * i], file[2 * i + 1]});
    return points;
}
}  // namespace

CommonAssets::CommonAssets(const wrf::Host& host)
    : view_sine(load_view_sine(host)),
      body(load_folder(host, "assets/DATA/CARS/base", poses)),
      small_font(wrf::load_small_font(host)),
      large_font(wrf::load_large_font(host)),
      lap_digits(wrf::load_strip(host, "assets/DATA/FONT8X16.png", 8, 16, 11)),
      speed_digits(wrf::load_strip(host, "assets/DATA/SPD16X16.png", 16, 16, 11)),
      icons(wrf::load_strip(host, "assets/DATA/FNT32X32.png", 32, 32, 22)),
      impact(wrf::load_strip(host, "assets/DATA/IMPACT1.png", CarImpact::size, CarImpact::size, CarImpact::frames))
{
    for (std::size_t i = 0; i < body_with_tyres.size(); ++i)
        body_with_tyres[i] = load_folder(host, std::format("assets/DATA/CARS/tyres{}", i), poses);
    for (std::size_t i = 0; i < body_with_engine.size(); ++i)
        body_with_engine[i] = load_folder(host, std::format("assets/DATA/CARS/engine{}", i), poses);
    for (std::size_t i = 0; i < driver.size(); ++i)
        driver[i] = load_folder(host, std::format("assets/DATA/HERO{}", i), poses);
}

TyreSprites::TyreSprites(const wrf::Host& host)
    : frames{wrf::load_strip(host, "assets/DATA/DUST.png", 176, 51, 18),
             wrf::load_strip(host, "assets/DATA/DUST2.png", 152, 40, 18)}
{
}

// ROAD +0x343d8 keeps the size of the step before until the longer side has shrunk by four pixels.
ScaledSprite::ScaledSprite(Sprite picture) : picture_(std::move(picture))
{
    const auto [width, height] = Size{picture_.width, picture_.height};
    sizes_.reserve((view_distance - section) / depth_step + 1);
    Size size{width, height};
    for (int depth = section; depth <= view_distance; depth += depth_step) {
        const Size next{std::max(1, width * section / depth), std::max(1, height * section / depth)};
        const int shrunk = next.width >= next.height ? size.width - next.width : size.height - next.height;
        if (shrunk >= 4) size = next;
        sizes_.push_back(size);
    }
}

CourseAssets load_assets(const wrf::Host& host, const CourseConfig& config, const TrackData& track, RoadResources kept)
{
    if (!kept.common) kept.common = std::make_shared<CommonAssets>(host);
    if (track.setup.dust && !kept.spray) kept.spray = std::make_shared<TyreSprites>(host);

    const auto level = config.level;
    CourseAssets assets;
    assets.shared = std::move(kept);
    wrf::Image ground = wrf::load_image(host, std::format("assets/BACK/BLOX{}.png", level), 640, 512);
    assets.palette = wrf::vga_palette(ground.palette);
    assets.ground = without_palette(std::move(ground));
    assets.sky = load_sprite(host, std::format("assets/BACK/SKY{}AP2.png", level), width, config.sky_height);
    assets.skyline = load_sprite(host, std::format("assets/BACK/SKY{}AP1.png", level), width, config.sky_height);
    assets.objects.reserve(config.object_count);
    for (Sprite& picture : load_folder(host, std::format("assets/OBJS/OBJS{}", level), config.object_count))
        assets.objects.emplace_back(std::move(picture));
    assets.textures = load_folder(host, std::format("assets/TEXT/TEXT{}", level), config.texture_count);
    assets.minimap = load_sprite(host, std::format("assets/MAP/LEVEL{}.png", level), 96, 96);
    assets.minimap_points = load_minimap_points(host, std::format("assets/MAP/LEVEL{}.POS", level), track.rows.size());
    return assets;
}

}  // namespace road
