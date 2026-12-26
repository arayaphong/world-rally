#pragma once
#include "road.h"
#include <array>
#include <cstdint>
#include <memory>
#include <optional>
#include <vector>

namespace road {

struct CourseConfig;

struct Image {
    unsigned w{}, h{};
    std::vector<uint8_t> pixels;
};

struct CommonAssets {
    explicit CommonAssets(const wrf_host_v2& host);

    std::array<int16_t, 512> view_sine{};
    std::vector<Image> body;
    std::array<std::vector<Image>, 2> body_with_tyres;
    std::array<std::vector<Image>, 4> body_with_engine;
    std::array<std::vector<Image>, cars> driver;
    std::array<Image, CarImpact::frames> impact_frames{};
    std::vector<uint8_t> font8, lap_digits, speed_digits, icons, font16;
};

struct TyreSprites {
    explicit TyreSprites(const wrf_host_v2& host);
    std::array<std::array<Image, 18>, 2> frames;
};

// Only immutable, course-independent data survives a race.
struct RoadResources {
    std::shared_ptr<const CommonAssets> common;
    std::shared_ptr<const TyreSprites> spray;
};

struct CourseAssets {
    RoadResources shared;
    uint32_t music_track{};
    unsigned graphics_mode{};
    std::vector<uint8_t> minimap_positions, outline;
    Image ground, sky, skyline;
    std::vector<Image> objects, textures;
    std::vector<std::vector<std::array<int, 2>>> object_sizes;
    std::array<uint8_t, 768> palette{};
    std::array<wrf_key, 6> bindings{};
    std::array<uint8_t, 6> binding_bytes{};
    uint8_t music_volume{};
    bool effects_enabled{};
    bool textured{true};

    void load(const wrf_host_v2& host, const CourseConfig& config, const TrackData& track,
              RoadResources* cache = nullptr);
};

struct RoadOverlay {
    bool paused{};
    int pause_selection{0};
    bool demonstration{};
};

struct RoadRenderer {
    RoadFrame frame{};

    void draw(const RaceSimulation& sim, const CourseAssets& assets, const RoadOverlay& overlay);
    bool draw_if_changed(const RaceSimulation& sim, const CourseAssets& assets, const RoadOverlay& overlay);

private:
    // Values that can affect the displayed frame during the stationary countdown.
    // During the race, ticks also advance the HUD clock.
    std::optional<std::array<int, 17>> drawn_state;
};

void present_road_view(RoadFrame& world, RoadFrame& displayed, const CourseAssets& assets, double steering);

}  // namespace road
