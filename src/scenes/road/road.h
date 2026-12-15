#pragma once
#include "module_abi.h"
#include "road_walls.h"
#include <array>
#include <cstdint>
#include <optional>
#include <string>
#include <vector>

namespace road {
constexpr int width = 320, height = 200, section = 64, cars = 8;
using RoadFrame = std::array<uint8_t, width * height>;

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
};
struct Position {
    double lateral{}, progress{};
};
struct CollisionState {
    bool blocked_ahead{}, on_bump{};
    std::optional<unsigned> last_contact;
};
struct WeaponState {
    std::array<uint8_t, cars> held{};
};
struct CarImpact {
    static constexpr int size = 24, frames = 4, ticks_per_frame = 4;
    int start_tick{};
    int x{}, y{};
    bool visible{};
};
enum class RaceEventKind : uint8_t {
    countdown_light,
    car_impact,
    track_contact,
    bump,
    tyre_spray,
    lap_advance,
    weapon_pickup
};
struct RaceEvent {
    RaceEventKind kind{};
    int tick{};
    unsigned id{};
    int x{}, y{};
    double distance{}, lateral{};
    uint32_t speed_before{}, speed_after{};
    TyreSpray spray{TyreSpray::none};
    bool flag{};
};

struct CourseConfig;
std::vector<uint8_t> read_course_asset(const wrf_host_v2& host, const std::string& path);

struct TrackData {
    std::string name;
    std::vector<Segment> rows;
    std::vector<std::vector<Object>> groups;
    std::vector<std::vector<Obstacle>> obstacles;
    std::vector<Wall> walls;
    std::array<Surface, 8> surfaces{};
    int obstacle_reach{};
    uint8_t steering_view{3};
    bool dust_enabled{true};
    unsigned sky_width{width};
    unsigned skyline_width{width};

    void load(const wrf_host_v2& host, const CourseConfig& config);
    int length() const { return int(rows.size()) * section; }
    const Segment& segment_at(int index) const;
    Surface surface_at(const Segment& segment, double lateral) const;
    double elevation_at(double position) const;
    double heading_at(double position) const;
};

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
    void advance(const TrackData& track, const Car& car);
};

struct RaceSimulation {
    TrackData track;
    Camera camera;
    std::array<Car, cars> field{};
    int player{}, ticks{}, countdown{210}, limit{4}, rank{8}, credits{1};
    bool finished{};
    uint32_t input{};
    std::optional<CarImpact> car_impact;
    CollisionState collision;
    WeaponState weapons;
    std::vector<RaceEvent> events;

    void step();
};
}  // namespace road
