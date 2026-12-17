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

struct ObjectBox {
    int left{}, top{}, right{}, bottom{};
};
struct ObjectDescriptor {
    uint8_t kind{};
    uint8_t param{};
    uint8_t sound{};
    int depth{};
    int sprite_height{};
    std::vector<ObjectBox> boxes;
};
struct MovingObject {
    unsigned id{};
    int lateral{};
    int height{};
    int distance{};
    uint8_t type{0xff};
    uint8_t param{};
    int32_t lateral_motion{};
    int32_t forward_motion{};
    uint16_t lateral_fraction{};
    uint16_t forward_fraction{};
    int16_t height_limit{};
    int16_t origin_height{};
    uint8_t arc_span{};
    uint8_t arc_frame{};
    uint8_t hidden_ticks{};
    uint8_t visible_ticks{};
    int16_t half_height{};
    int16_t target_lateral{};
    int target_car{-1};
    int32_t gap{};
    int16_t base_height{};
    uint16_t wave_phase{};
    uint8_t effect_slot{};
    uint8_t frames_left{};
    uint8_t anim_half{};
    uint8_t frame_ticks{};
    int16_t effect_origin_lat{};
    int16_t effect_origin_h{};
    bool alive{true};
};
struct Object {
    unsigned id;
    int x, y, z;
};
struct Obstacle {
    unsigned id;
    int left, top, right, bottom, near, far;
    uint8_t kind;  // 0=solid, 1=wall, 2=bump, 9=low_launch
};
enum class TyreSpray { none = -1, dust, water };
struct Surface {
    double speed_factor{1.0};
    TyreSpray spray{TyreSpray::dust};
    unsigned water_depth{0};
    uint16_t id{1};
    uint16_t type{0};        // 0=normal, 1=animated water, 2=void/cliff drop-off
    uint16_t edge_timer{0};  // +0x1c shoulder rumble timer
    uint16_t anim_next{0};   // +0x18 animated tile pair index
    int32_t turn_delay_factor{0xc000};
    int32_t turn_drag_divisor{0x3000};
};
struct Segment {
    unsigned group;
    int elevation;
    std::array<unsigned, 3> surface;
    int heading;
    int recovery_lateral{};
    bool ai_jump{false};
};
struct DeckPoint {
    int lateral{}, height{}, z{}, left{}, right{};
};
struct Position {
    double lateral{}, progress{};
};
struct CollisionState {
    bool blocked_ahead{}, on_bump{};
    std::optional<unsigned> last_contact;
};
struct WeaponState {
    int32_t bonus_index{-1};
    uint16_t burst_uses{};
    int quake_owner{-1};
    int16_t quake_ticks{};
    int hud_icon{8};
    int32_t ai_event_delay{};
    int32_t ai_event_timer{-1};
    int32_t ai_event_index{-1};
    int ai_event_target{-1};
    int32_t ai_event_command{-1};
    bool ai_event_pending{};
    int last_player_row{-1};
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
    rocket_start,
    weapon_pickup,
    weapon_use,
    ai_weapon_warn,
    jump_takeoff,
    jump_land,
    recovery_start,
    moving_contact
};
struct RaceEvent {
    RaceEventKind kind{};
    int tick{};
    unsigned id{};
    int32_t value{};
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
    uint32_t course_id{WRF_COURSE_SCOTLAND};
    std::vector<Segment> rows;
    std::vector<std::vector<Object>> groups;
    std::vector<std::vector<Obstacle>> obstacles;
    std::vector<std::vector<DeckPoint>> decks;
    std::vector<ObjectDescriptor> object_descriptors;
    std::vector<MovingObject> initial_moving;
    std::vector<Wall> walls;
    std::array<Surface, 8> surfaces{};
    int obstacle_reach{};
    uint8_t steering_view{3};
    bool dust_enabled{true};
    unsigned sky_width{width};
    unsigned skyline_width{width};

    void load(const wrf_host_v2& host, const CourseConfig& config);
    int length() const { return int(rows.size()) * section; }
    unsigned effect_base() const {
        return object_descriptors.size() >= 10 ? unsigned(object_descriptors.size() - 10) : 0u;
    }
    const Segment& segment_at(int index) const;
    Surface surface_by_code(unsigned code) const;
    Surface surface_at(const Segment& segment, double lateral) const;
    static constexpr Surface airborne_surface() {
        return {1.0, TyreSpray::dust, 0, 1, 0, 0, 0, 0x10000, 0x3000};
    }
    static constexpr Surface void_surface() {
        return {1.0, TyreSpray::dust, 0, 2, 2, 0, 0, 0xc000, 0x3000};
    }
    double elevation_at(double position) const;
    double heading_at(double position) const;
};

struct Car {
    int id{}, lap{};
    int32_t finish_rank{-1};
    uint32_t race_ticks{0}, lap_ticks{0};
    bool alternate_color{};
    double steering_limit{1};
    double progress{}, lateral{}, steer{};
    uint32_t speed{}, lap_start{}, best_lap{};
    uint32_t water_depth{}; // 16.16, in world units.
    int spray_timer{};
    TyreSpray spray{TyreSpray::none};

    int32_t height{};               // 16.16 fixed-point (+0x60)
    int32_t ground_height{};        // 16.16 MAP ground height (+0x70)
    int32_t ground_slope{};         // 16.16 MAP slope (+0x6c)
    int32_t height_offset{};        // 16.16 jump lift (+0x78)
    int32_t height_correction{};    // 16.16 fall drop (+0x7c)
    int32_t object_height{0x7fffffff}; // 16.16 bridge deck height (+0xec)
    int32_t object_slope{};         // 16.16 bridge deck slope (+0x68)
    int32_t arc_initial{};          // 16.16 jump parabola peak (+0x88)
    int32_t arc_remaining{};        // 16.16 jump/fall progress (+0x80)
    int32_t vertical_effect{};      // 16.16 void abyss threshold (+0xc4)
    uint16_t bounces{};             // remaining landing bounces (+0x9c)
    uint32_t height_flags{};        // vertical state bits (+0xcc)
    uint32_t prev_height_flags{};
    bool grounded{true};
    int16_t recovery_delay{};       // +0xae
    int32_t recovery_distance{};    // 16.16 +0xfc
    uint16_t recovery_cycle{};
    bool recovery_blink{};
    int32_t edge_timer{};
    int32_t edge_phase{};
    bool edge_pulse{};
    double lateral_fraction{};
    double progress_fraction{};
    int16_t contact_ticks{};
    uint32_t pending_launch{};
    int32_t item_selector{-1};
    int32_t item_cooldown{};
    uint32_t last_bonus{UINT32_MAX};
    int16_t boost_ticks{};
    int16_t reverse_ticks{};
    int16_t protection_ticks{};
    uint32_t ai_base_pace{};
    uint32_t ai_live_pace{};
    int16_t ai_weave{};
    int16_t ai_weave_dir{1};
    int32_t steering_fp{};
    int32_t turn_increment{};
    int32_t turn_limit{};
    uint32_t turn_drag{};
    int32_t turn_force{};
    int32_t lateral_adjustment{};
    int32_t lateral_target{};
    int32_t lateral_timer{};
    uint16_t turn_ticks{};
    uint32_t prev_input_flags{};
    int prev_surface_key{-1};

    int32_t effective_height() const { return height + height_offset - height_correction; }
    bool airborne() const { return (height_flags & 0x06000000u) != 0; } // ascending | descending
    bool recovering() const { return (height_flags & 0x00800000u) != 0; }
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
    static constexpr uint32_t kTimeoutTicks = 42000u;
    TrackData track;
    Camera camera;
    std::array<Car, cars> field{};
    int player{}, ticks{}, countdown{210}, limit{4}, rank{8}, credits{1}, finished_count{0};
    uint32_t race_clock{0};
    uint8_t finish_status{0};
    bool finished{};
    bool demo_mode{false};
    uint32_t input{};
    std::optional<CarImpact> car_impact;
    CollisionState collision;
    WeaponState weapons;
    std::vector<MovingObject> moving_objects;
    std::vector<RaceEvent> events;
    uint32_t ai_pace_factor{};
    uint8_t ai_tactics{};
    uint32_t start_preview{};
    int32_t start_boost_ticks{};
    int32_t start_slow_ticks{};

    void init_car_heights();
    void init_moving_objects();
    void init_weapons();
    void init_opponents();
    void step();
    void evaluate_finish_gate();
    void forfeit_race();
};
}  // namespace road
