#pragma once
#include "module_abi.h"
#include "setup_config.h"
#include "road_walls.h"
#include "road_progress.h"
#include <array>
#include <cstdint>
#include <optional>
#include <string>
#include <variant>
#include <vector>

namespace road {
constexpr int width = 320, height = 200, section = 64;
using RoadFrame = std::array<uint8_t, width * height>;

struct DriverCommand {
    uint32_t buttons{};
    double lateral_step{};
    bool button_steering{true};
};

enum class ObjectKind : uint8_t {
    solid = 0,
    wall = 1,
    bump = 2,
    deck = 3,
    drifting_prop = 4,
    breakable_prop = 5,
    decorative = 6,
    weapon_hazard = 7,
    bonus_box = 8,
    low_launch = 9,
    none = 0xff,
};

enum class WeaponHazardParam : uint8_t {
    sliding_mine = 0,
    homing_projectile = 1,
    reverse_mine = 3,
};

enum class MovingObjectType : uint8_t {
    drifting_prop = 0,
    shatter_pending = 1,
    fragment = 2,
    sliding_hazard = 3,
    homing_projectile = 4,
    wave_mine = 5,
    explosion_fx = 6,
    idle_prop = 0xff,
};

struct ObjectBox {
    int left{}, top{}, right{}, bottom{};
};
struct ObjectDescriptor {
    ObjectKind kind{ObjectKind::solid};
    uint8_t param{};
    uint8_t sound{};
    int depth{};
    int sprite_height{};
    std::vector<ObjectBox> boxes;
};

struct IdleProp {};

struct DriftingProp {
    int32_t lateral_motion{};
    int32_t forward_motion{};
    uint16_t lateral_fraction{};
    uint16_t forward_fraction{};
};

struct ShatterPending {
    uint8_t pattern{};
    int32_t impact_speed{};
};

struct Fragment {
    int32_t lateral_motion{};
    int32_t forward_motion{};
    uint16_t lateral_fraction{};
    uint16_t forward_fraction{};
    int16_t height_limit{};
    int16_t origin_height{};
    uint8_t bounces_left{};
    uint8_t arc_span{};
    uint8_t arc_frame{};
    uint8_t hidden_ticks{};
    uint8_t visible_ticks{};
};

struct SlidingHazard {
    int32_t vertical_speed{};
    int16_t half_height{};
    int16_t target_lateral{};
};

struct HomingProjectile {
    int32_t initial_gap{};
    int32_t gap{};
    int16_t origin_height{};
    int target_car{-1};
};

struct WaveMine {
    int16_t base_height{};
    uint16_t wave_phase{};
    bool triggered{};
};

struct ExplosionFx {
    int16_t origin_lateral{};
    int16_t origin_height{};
    uint8_t slot{};
    uint8_t frames_left{};
    uint8_t anim_half{};
    uint8_t frame_ticks{};
};

using MovingObjectState = std::variant<
    IdleProp,
    DriftingProp,
    ShatterPending,
    Fragment,
    SlidingHazard,
    HomingProjectile,
    WaveMine,
    ExplosionFx>;

struct MovingObject {
    unsigned id{};
    int lateral{};
    int height{};
    int distance{};
    int8_t owner_car{-1};
    uint8_t spawn_grace_ticks{0};
    MovingObjectState state{IdleProp{}};
    bool alive{true};

    MovingObjectType type() const noexcept {
        if (std::holds_alternative<DriftingProp>(state)) return MovingObjectType::drifting_prop;
        if (std::holds_alternative<ShatterPending>(state)) return MovingObjectType::shatter_pending;
        if (std::holds_alternative<Fragment>(state)) return MovingObjectType::fragment;
        if (std::holds_alternative<SlidingHazard>(state)) return MovingObjectType::sliding_hazard;
        if (std::holds_alternative<HomingProjectile>(state)) return MovingObjectType::homing_projectile;
        if (std::holds_alternative<WaveMine>(state)) return MovingObjectType::wave_mine;
        if (std::holds_alternative<ExplosionFx>(state)) return MovingObjectType::explosion_fx;
        return MovingObjectType::idle_prop;
    }
};
struct Object {
    unsigned id;
    int x, y, z;
};
struct Obstacle {
    unsigned id;
    int left, top, right, bottom, near, far;
    ObjectKind kind{ObjectKind::solid};
};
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
    WeaponSelector ai_event_command{WeaponSelector::none};
    bool ai_event_pending{};
    int last_player_row{-1};
};
struct CarImpact {
    static constexpr int size = 24, frames = 4, ticks_per_frame = 4;
    int start_tick{};
    int car_a{-1}, car_b{-1};
    double progress{};
    double lateral{};
    int32_t height_fp{};
    int x{}, y{};
    bool active{};
    bool visible{};
};
enum class RaceEventKind : uint8_t {
    countdown_light,
    car_impact,
    track_contact,
    rival_track_contact,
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
    moving_contact,
    bomb_explode
};
struct RaceEvent {
    RaceEventKind kind{};
    int tick{};
    unsigned id{};
    int32_t value{};
    int x{}, y{};
    double distance{}, lateral{};
    uint32_t speed_before{}, speed_after{};
    int8_t attacker{-1};
    int8_t victim{-1};
    TyreSpray spray{TyreSpray::none};
    bool flag{};
};

struct CourseConfig;
std::vector<uint8_t> read_course_asset(const wrf_host_v2& host, const std::string& path);

struct CourseAi {
    int full_pace_laps{};
    uint32_t lead_pace{};
    uint32_t pace_factor{};
    uint8_t tactics{};
    int32_t weapon_delay{};
};

struct TrackData {
    CourseAi ai;
    std::array<uint8_t, SETUP_SIZE> setup{};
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
    static constexpr size_t kMaxCarImpacts = 8;
    static constexpr double kCameraAudioBehind = -192.0;
    static constexpr double kCameraAudioAhead = 1024.0;
    TrackData track;
    Camera camera;
    CarField field{};
    RaceProgress race;
    int player{}, credits{1};
    bool demo_mode{false};
    bool controllers_configured{false};
    uint32_t input{};
    std::array<CarImpact, kMaxCarImpacts> car_impacts{};
    WeaponState weapons;
    std::vector<MovingObject> moving_objects;
    std::vector<RaceEvent> events;
    uint32_t ai_pace_factor{};
    uint8_t ai_tactics{};

    void init_car_heights();
    void init_moving_objects();
    void init_weapons();
    void init_opponents();
    void step();
    bool is_within_camera_hearing(double world_distance) const noexcept;

    bool is_human_car(int index) const noexcept {
        if (demo_mode || index < 0 || index >= cars) return false;
        return controllers_configured ? (field[index].controller == ControllerKind::human)
                                      : (index == player);
    }
    uint32_t human_buttons(int index) const noexcept {
        if (index < 0 || index >= cars) return 0u;
        return controllers_configured ? field[index].controller_input : input;
    }
    void set_human_input(int index, uint32_t buttons) noexcept {
        if (index < 0 || index >= cars) return;
        if (!controllers_configured) {
            for (int i = 0; i < cars; ++i)
                field[i].controller = (!demo_mode && i == player) ? ControllerKind::human : ControllerKind::ai;
            controllers_configured = true;
        }
        field[index].controller = ControllerKind::human;
        field[index].controller_input = buttons;
        if (index == player)
            input = buttons;
    }
};
}  // namespace road
