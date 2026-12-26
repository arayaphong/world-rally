#pragma once
#include "host.h"
#include "image.h"
#include "road.h"
#include <algorithm>
#include <array>
#include <cstddef>
#include <cstdint>
#include <memory>
#include <vector>

namespace road {

struct CourseConfig;

// How far ahead the race draws, in the units of the road.
constexpr int view_distance = 2624;

// A picture that takes the palette of the course.
struct Sprite {
    int width{}, height{};
    std::vector<std::uint8_t> pixels;

    wrf::PixelView view() const { return wrf::PixelView(pixels.data(), height, width); }
};

// What every race shows.
struct CommonAssets {
    explicit CommonAssets(const wrf::Host& host);

    static constexpr int poses = 27; // nine directions while the car climbs, drives level and descends
    std::array<std::int16_t, 512> view_sine{};
    std::vector<Sprite> body;
    std::array<std::vector<Sprite>, 2> body_with_tyres;  // by the turn of the wheels
    std::array<std::vector<Sprite>, 4> body_with_engine; // by the turn of the wheels and the shake of the engine
    std::array<std::vector<Sprite>, cars> driver;
    wrf::Strip small_font, large_font, lap_digits, speed_digits, icons, impact;
};

// Behind the wheels. The pictures of a direction are two, which take turns.
struct TyreSprites {
    explicit TyreSprites(const wrf::Host& host);

    std::array<wrf::Strip, 2> frames; // dust and water, see TyreSpray
};

// Only data that no course changes survives a race.
struct RoadResources {
    std::shared_ptr<const CommonAssets> common;
    std::shared_ptr<const TyreSprites> spray; // not loaded while the player has it switched off
};

struct Size { int width{}, height{}; };
struct Point { int x{}, y{}; };

// The picture of an object beside the road, and its size for each depth.
class ScaledSprite {
public:
    explicit ScaledSprite(Sprite picture);

    wrf::PixelView view() const { return picture_.view(); }
    Size size_at(int depth) const { return sizes_[static_cast<std::size_t>(std::max(0, depth - section) / depth_step)]; }

private:
    static constexpr int depth_step = 4;
    Sprite picture_;
    std::vector<Size> sizes_;
};

struct CourseAssets {
    RoadResources shared;
    wrf::Palette palette{};
    Sprite ground, sky, skyline;
    std::vector<ScaledSprite> objects;
    std::vector<Sprite> textures; // of the walls
    Sprite minimap;
    std::vector<Point> minimap_points; // one for each row of the road
};

// Throws if a file is missing or damaged. What an earlier race has kept is not loaded again.
CourseAssets load_assets(const wrf::Host& host, const CourseConfig& config, const TrackData& track, RoadResources kept = {});

}  // namespace road
