#pragma once
#include "road.h"
#include <array>
#include <cstdint>
#include <optional>
#include <vector>

namespace road {

struct Image {
    unsigned w{}, h{};
    std::vector<uint8_t> pixels;
};

struct CourseAssets {
    uint32_t music_track{};
    unsigned graphics_mode{};
    std::array<int16_t, 512> view_sine{};
    std::vector<uint8_t> minimap_positions;
    Image ground, sky, skyline;
    std::vector<Image> body, objects, textures;
    std::array<std::vector<Image>, 2> body_with_tyres;
    std::array<std::vector<Image>, 4> body_with_engine;
    std::array<std::array<Image, 18>, 2> tyre_sprites;
    std::vector<std::vector<std::array<int, 2>>> object_sizes;
    std::array<std::vector<Image>, cars> driver;
    std::array<uint8_t, 768> palette{};
    std::array<wrf_key, 6> bindings{};
    std::array<uint8_t, 6> binding_bytes{};
    std::vector<uint8_t> impact_sprites;
    std::array<Image, CarImpact::frames> impact_frames{};
    uint8_t music_volume{};
    bool effects_enabled{};
    bool textured{true};
    std::vector<uint8_t> font8, lap_digits, speed_digits, icons, font16, outline;

    void load(const wrf_host_v2& host, const CourseConfig& config, const TrackData& track);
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
