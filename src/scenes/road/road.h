#pragma once
#include "module_abi.h"
#include <array>
#include <cstdint>
#include <optional>
#include <vector>

namespace scotland {
constexpr int width = 320, height = 200, section = 64, cars = 8;
using RoadFrame = std::array<uint8_t, width * height>;

struct Image {
    unsigned w{}, h{};
    std::vector<uint8_t> pixels;
};
struct Object {
    unsigned id;
    int x, y, z;
};
struct Obstacle {
    unsigned id;
    int left, top, right, bottom, near, far;
    bool bump;
};
enum class TyreSpray { none = -1, dust, water };
struct Surface {
    double speed_factor;
    TyreSpray spray;
    unsigned water_depth;
};
struct Segment {
    unsigned group;
    int elevation;
    std::array<unsigned, 3> surface;
    int heading;
    Surface surface_at(double lateral) const;
};
struct CarImpact {
    static constexpr int size = 24, frames = 4, ticks_per_frame = 4;
    int start_tick{};
    int x{}, y{};
    bool visible{};
};
struct Course {
    unsigned graphics_mode{};
    std::array<int16_t, 512> view_sine{};
    std::vector<Segment> rows;
    std::vector<std::vector<Object>> groups;
    std::vector<std::vector<Obstacle>> obstacles;
    int obstacle_reach{};
    std::vector<uint8_t> minimap_positions;
    Image ground, sky, skyline;
    std::array<uint8_t, 800> sky_header{};
    std::vector<Image> body, objects, textures;
    std::array<std::vector<Image>, 2> body_with_tyres;
    std::array<std::vector<Image>, 4> body_with_engine;
    std::array<std::array<Image, 18>, 2> tyre_sprites;
    std::vector<std::vector<std::array<int, 2>>> object_sizes;
    std::array<std::vector<Image>, cars> driver;
    std::array<uint8_t, 768> palette{};
    std::array<wrf_key, 6> bindings{};
    std::vector<uint8_t> impact_sprites;
    uint8_t music_volume{};
    uint8_t steering_view{};
    bool effects_enabled{};
    bool dust_enabled{};
    bool textured{true};
    std::vector<uint8_t> font8, lap_digits, speed_digits, icons, font16, outline;
    void load(const wrf_host_v2 &host);
    int length() const { return (int)rows.size() * section; }
    const Segment& segment_at(int index) const;
    double elevation_at(double position) const;
    double heading_at(double position) const;
};
void present_road_view(RoadFrame& world, RoadFrame& displayed, const Course& course, double steering);
struct Car {
    int id{}, lap{};
    bool alternate_color{};
    double steering_limit{1};
    double progress{}, lateral{}, steer{};
    uint32_t speed{}, lap_start{}, best_lap{};
    uint32_t water_depth{}; // 16.16, in world units.
    int spray_timer{};
    TyreSpray spray{TyreSpray::none};
};
struct Camera {
    int x{}, y{}, slope{}, yaw{}; // Additive lateral offset, absolute height, 16.16 pitch and yaw.
    int target_yaw{}, ticks{};
    int fly_in{200 * 65536};
    int64_t front_scroll{}, back_scroll{}; // Pixel positions with 17 fractional bits (3/2 parallax).
    std::array<int, 12> steering_history{};
    bool at_grid() const { return fly_in <= 2 * 65536; }
    void advance(const Course& course, const Car& car);
};
struct Race {
    Course course;
    Camera camera;
    std::array<Car, cars> field{};
    int player{}, ticks{}, countdown{210}, limit{4}, rank{8}, credits{1};
    bool paused{}, quit_selected{}, finished{};
    std::array<uint8_t, WRF_KEY_COUNT> keys{};
    std::array<uint8_t, width * height> frame{};
    uint32_t input{};
    std::optional<CarImpact> car_impact;
    void step();
    void draw();
    bool draw_if_changed();

private:
    bool blocked_ahead{}, on_bump{};
    std::optional<unsigned> last_contact;
    // Values that can affect the displayed frame during the stationary countdown.
    // During the race, ticks also advance the HUD clock.
    std::optional<std::array<int, 13>> drawn_state;
};
}
