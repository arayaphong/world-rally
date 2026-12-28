#pragma once
#include "module_abi.h"
#include "setup.h"
#include "road_math.h"
#include "road_units.h"
#include "road_walls.h"
#include "road_progress.h"
#include <array>
#include <cstdint>
#include <optional>
#include <span>
#include <string>
#include <variant>
#include <vector>

namespace road {
// The row of the course at a distance from its start.
inline int row_of(double distance) { return floor_to_int(distance / section); }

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

// What a moving object is doing. Heights go down. A motion is 16.16, and each tick takes 1/32 of it.
struct IdleProp {};

struct DriftingProp {
    std::int32_t lateral_motion{}, forward_motion{};
    std::uint16_t lateral_fraction{}, forward_fraction{};
};

struct ShatterPending {
    std::uint8_t pattern{};
    std::int32_t impact_speed{};
};

struct Fragment {
    std::int32_t lateral_motion{}, forward_motion{};
    std::uint16_t lateral_fraction{}, forward_fraction{};
    int height_limit{}, origin_height{};
    int bounces_left{};
    int arc_span{}, arc_frame{};
    int hidden_ticks{}, visible_ticks{};
};

struct SlidingHazard {
    std::int32_t vertical_speed{}; // 16.16
    int half_height{};
    int target_lateral{};
};

struct HomingProjectile {
    int initial_gap{}, gap{};
    int origin_height{};
    int target_car{-1};
};

struct WaveMine {
    int base_height{};
    int wave_phase{};
    bool triggered{};
};

struct ExplosionFx {
    int origin_lateral{}, origin_height{};
    int slot{};
    int frames_left{};
    int anim_half{};
    int frame_ticks{};
};

using MovingObjectState = std::variant<IdleProp, DriftingProp, ShatterPending, Fragment, SlidingHazard,
                                       HomingProjectile, WaveMine, ExplosionFx>;

struct MovingObject {
    unsigned id{};
    int lateral{}, height{}, distance{};
    int owner_car{-1};
    int spawn_grace_ticks{}; // in which it can't hit its owner
    MovingObjectState state{};
    bool alive{true};

    template <typename State> bool is() const { return std::holds_alternative<State>(state); }
};
constexpr std::size_t max_moving_objects = 256;

// The objects of a course have the numbers of their pictures, and its walls the numbers from here on.
constexpr unsigned first_wall_id = 0x1000;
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
    std::array<int, 2> minimap{}; // where the small map shows a car on this row
};
struct DeckPoint {
    int lateral{}, height{}, z{}, left{}, right{};
};
struct Position {
    double lateral{}, progress{};
};
// The rival ahead of the player gets a weapon from time to time, a moment after a warning.
struct RivalWeapon {
    int delay{};     // in rows that the player passes
    int timer{-1};   // ticks from the warning to the shot
    int index{-1};   // the last place in the tables of commands
    int target{-1};  // the car that fires
    WeaponSelector command{WeaponSelector::none};
    bool pending{};
    int last_player_row{-1};
};
struct WeaponState {
    int bonus_index{-1}; // the last place on the wheel of the bonus boxes
    int burst_uses{};
    int quake_owner{-1};
    int quake_ticks{};
    int hud_icon{8};
    RivalWeapon ai;
};
struct CarImpact {
    static constexpr int lifetime = 16; // in ticks
    int start_tick{};
    int car_a{-1}, car_b{-1};
    double progress{};
    double lateral{};
    int32_t height_fp{};
    int x{}, y{}; // from the camera when the cars last touched, see ViewImpact
    bool active{};
    bool visible{};
};
enum class RaceEventKind : uint8_t {
    countdown_light,
    car_impact,
    track_contact,
    collision_stop,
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
    int attacker{-1}, victim{-1};
    TyreSpray spray{TyreSpray::none};
    bool flag{};
    bool penalized{};  // Moving contact changed the victim's driving state.
};

// How the rivals drive on a course.
struct CourseAi {
    int full_pace_laps{};      // A race with fewer laps is slower.
    std::uint32_t lead_pace{}; // of the first rival
    std::uint32_t pace_factor{};
    std::uint8_t tactics{};    // Not 0: they also make way for the player, or keep the player behind.
    std::int32_t weapon_delay{};
};

// A course in memory. load_track in track_files.h reads it.
struct TrackData {
    CourseAi ai;
    wrf::Setup setup; // of the player
    std::string name;
    uint32_t course_id{WRF_COURSE_SCOTLAND};
    std::vector<Segment> rows;
    std::vector<std::vector<Object>> groups;
    std::vector<std::vector<Obstacle>> obstacles;
    std::vector<std::vector<DeckPoint>> decks;
    std::vector<ObjectDescriptor> object_descriptors;
    std::vector<MovingObject> initial_moving;
    std::span<const Wall> walls;
    std::array<Surface, 8> surfaces{};
    int obstacle_reach{};

    int length() const { return int(rows.size()) * section; }
    int wrap_row(int row) const { return wrap(row, static_cast<int>(rows.size())); }
    int wrap_distance(int distance) const { return wrap(distance, length()); }
    // The way from one distance to another around the course: always forward, or the shorter one, which is
    // negative when it goes back.
    double way_ahead(double from, double to) const
    {
        const double way = std::fmod(to - from, double(length()));
        return way < 0 ? way + length() : way;
    }
    double shortest_way(double from, double to) const { return std::remainder(to - from, double(length())); }
    unsigned effect_base() const {
        return object_descriptors.size() >= 10 ? unsigned(object_descriptors.size() - 10) : 0u;
    }
    // Half of the height of an object's picture.
    int half_height(unsigned id) const
    {
        return id < object_descriptors.size() ? object_descriptors[id].sprite_height >> 1 : 8;
    }
    const Segment& segment_at(int index) const;
    Surface surface_by_code(unsigned code) const;
    Surface surface_at(const Segment& segment, double lateral) const;
    static constexpr Surface airborne_surface() {
        return {.turn_delay_factor = 0x10000};
    }
    static constexpr Surface void_surface() {
        return {.id = 2, .type = 2};
    }
    double elevation_at(double position) const;
    double heading_at(double position) const;
};

struct Camera {
    int x{}, y{};         // from the middle of the road to the left, and up
    int slope{}, yaw{};   // with 16 bits after the point
    int target_yaw{};     // the direction of the road at the last picture
    int ticks{};
    int fly_in{200 * fixed_one}; // how high it still is above its place, at the start of a race
    // The columns of the two pictures behind the road, with 17 bits after the point.
    std::int64_t front_scroll{}, back_scroll{};
    std::array<int, 12> steering_history{};     // of the last ticks
    bool at_grid() const { return fly_in <= 2 * fixed_one; }
    void advance(const TrackData& track, const Car& car);

private:
    void turn_to(int target, bool at_once);
};

struct RaceSimulation {
    static constexpr size_t kMaxCarImpacts = 8;
    static constexpr double kCameraAudioBehind = -192.0;
    static constexpr double kCameraAudioAhead = 1024.0;
    TrackData track;
    Camera camera;
    CarField field{};
    RaceProgress race;
    int player{};
    bool demo_mode{false};
    std::array<CarImpact, kMaxCarImpacts> car_impacts{};
    WeaponState weapons;
    std::vector<MovingObject> moving_objects;
    std::vector<RaceEvent> events;

    void init_car_heights();
    void init_moving_objects();
    void init_weapons();
    void init_opponents();
    void step();
    // Tell the scene what happened in this tick.
    void report(RaceEvent event)
    {
        event.tick = race.ticks;
        events.push_back(event);
    }
    bool is_within_camera_hearing(double world_distance) const noexcept;

    DriverController& player_controls() noexcept { return field[player].controls; }
    const DriverController& player_controls() const noexcept { return field[player].controls; }
};
}  // namespace road
