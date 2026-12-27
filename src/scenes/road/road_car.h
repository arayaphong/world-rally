#pragma once
#include <array>
#include <cstdint>
#include <optional>

namespace road {

// The simulation counts speed in units of 1/0xdbd km/h.
constexpr unsigned kmh(uint32_t speed) { return speed / 0xdbd; }
constexpr int cars = 8;

enum class ControllerKind : uint8_t {
    ai = 0,
    human = 1,
};

class DriverController {
public:
    void assign(ControllerKind kind) noexcept {
        kind_ = kind;
        buttons_ = 0;
        steering_ = 0;
    }
    bool is_human() const noexcept { return kind_ == ControllerKind::human; }
    void set_buttons(uint32_t buttons) noexcept {
        if (is_human()) buttons_ = buttons;
    }
    uint32_t buttons() const noexcept { return buttons_; }
    // Wheel position from -WRF_STEERING_FULL to WRF_STEERING_FULL. Used when no steering key is held.
    void set_steering(int32_t position) noexcept {
        if (is_human()) steering_ = position;
    }
    int32_t steering() const noexcept { return steering_; }

private:
    ControllerKind kind_{ControllerKind::ai};
    uint32_t buttons_{};
    int32_t steering_{};
};

enum class WeaponSelector : int8_t {
    none = -1,
    rear_mine = 0,
    homing_missile = 1,
    turbo_boost = 2,
    reverse_mine = 3,
    quake = 4,
    shield = 5,
    mine_burst = 6,
    clear_slot = 7,
};

enum class HeightFlag : uint32_t {
    none = 0u,
    low_launch = 1u << 15,
    launch = 1u << 19,
    return_offset = 1u << 20,
    recover = 1u << 23,
    contact = 1u << 24,
    descending = 1u << 25,
    ascending = 1u << 26,
    airborne_mask = (1u << 25) | (1u << 26),
    launch_mask = (1u << 15) | (1u << 19),
};

constexpr HeightFlag operator|(HeightFlag a, HeightFlag b) noexcept {
    return static_cast<HeightFlag>(static_cast<uint32_t>(a) | static_cast<uint32_t>(b));
}
constexpr HeightFlag operator&(HeightFlag a, HeightFlag b) noexcept {
    return static_cast<HeightFlag>(static_cast<uint32_t>(a) & static_cast<uint32_t>(b));
}
constexpr HeightFlag operator~(HeightFlag a) noexcept {
    return static_cast<HeightFlag>(~static_cast<uint32_t>(a));
}
constexpr HeightFlag& operator|=(HeightFlag& a, HeightFlag b) noexcept {
    return a = a | b;
}
constexpr HeightFlag& operator&=(HeightFlag& a, HeightFlag b) noexcept {
    return a = a & b;
}
constexpr bool has_any_flag(HeightFlag flags, HeightFlag mask) noexcept {
    return (static_cast<uint32_t>(flags) & static_cast<uint32_t>(mask)) != 0u;
}

enum class TyreSpray { none = -1, dust, water };

struct CarTiming {
    int lap{};
    int32_t finish_rank{-1};
    uint32_t race_ticks{}, lap_ticks{}, best_lap{};

    bool advance(int new_lap);
    bool ranked() const { return finish_rank >= 0; }
    uint32_t total_ticks() const { return ranked() ? race_ticks : 0u; }
};

struct CarItems {
    int32_t cooldown{};
    uint32_t last_bonus{UINT32_MAX};
    int boost_ticks{}, reverse_ticks{}, protection_ticks{};
    WeaponSelector selector{WeaponSelector::none};
    int last_attacker{-1};
    uint16_t hits_dealt{};
    uint16_t hits_taken{};

    void clear_effects() { boost_ticks = reverse_ticks = protection_ticks = 0; }
    void tick_effects() {
        if (boost_ticks > 0) --boost_ticks;
        if (reverse_ticks > 0) --reverse_ticks;
        if (protection_ticks > 0) --protection_ticks;
    }
};

struct CarContact {
    int16_t ticks{};
    bool blocked_ahead{}, on_bump{};
    std::optional<unsigned> last;
};

// How high the car is, in world units with 16 bits after the point, and how it moves up and down.
// The offsets are those of the car in the DOS game.
struct CarHeight {
    std::int32_t base{};              // +0x60, without the jump
    std::int32_t lift{};              // +0x78, up from there in a jump
    std::int32_t drop{};              // +0x7c, and down again
    std::int32_t ground{};            // +0x70
    std::int32_t slope{};             // +0x6c, of the ground
    std::optional<std::int32_t> deck; // +0xec, a bridge above or below the car
    std::int32_t arc_start{};         // +0x88, the way up is an arc that starts with this value
    std::int32_t arc{};               // +0x80, and goes down to 0 at the top, and up again in the fall
    int bounces{};                    // +0x9c, that are left
    HeightFlag flags{HeightFlag::none}, last_flags{HeightFlag::none}; // +0xcc, now and in the last tick
    HeightFlag pending_launch{HeightFlag::none};                      // from what the car ran over
    bool grounded{true};              // so close to the ground that the wheels touch it
    bool over_void{};                 // +0xc4, no ground to land on

    std::int32_t now() const { return base + lift - drop; }
};

// The way back to the road.
struct CarRecovery {
    int delay{};             // +0xae
    std::int32_t distance{}; // +0xfc, with 16 bits after the point
    int cycle{};
    bool blink{};
};

// The start of a race: the right revs give a boost, and too many of them slow the car down.
struct StartState {
    std::uint32_t preview{}; // the revs, counted like the speed
    int boost_ticks{}, slow_ticks{};

    void rev(int driver_id, std::uint32_t buttons);
    std::uint32_t launch(); // returns the revs if they change the start
    std::uint32_t acceleration(std::uint32_t rate) const;
};

// The way of a player's car to the side in each tick, with 16 bits after the point.
struct CarSteering {
    std::int32_t wheel{};
    std::int32_t force{};       // against the wheel, while the car slides
    std::uint32_t drag{};       // the speed that this slide takes
    int lock_ticks{};           // since the wheel reached its lock
    std::int32_t slide{};       // the old way of the car, after the wheel turned to another side
    std::int32_t slide_goal{};  // the way it keeps to
    std::int32_t slide_time{};  // for these ticks, also with 16 bits after the point
    std::uint32_t last_buttons{};
    int surface_key{-1};

    std::int32_t way() const { return force + slide + wheel; }
    void straighten() { wheel = force = slide = slide_goal = slide_time = lock_ticks = 0, drag = 0; }
};

struct Car {
    int id{};
    CarTiming timing;
    CarItems items;
    CarContact contact;
    StartState start;
    bool alternate_color{};
    double steering_limit{1};
    double progress{}, lateral{}, steer{};
    std::uint32_t speed{};
    std::uint32_t water_depth{}; // in world units, with 16 bits after the point
    int spray_timer{};
    TyreSpray spray{TyreSpray::none};

    CarHeight height;
    CarRecovery recovery;
    int edge_timer{}; // more than 0 beside the road, where bumps do not launch the car
    DriverController controls;
    uint32_t ai_base_pace{};
    uint32_t ai_live_pace{};
    int ai_weave{}, ai_weave_dir{1};
    CarSteering steering; // of a player

    std::int32_t effective_height() const { return height.now(); }
    bool airborne() const { return has_any_flag(height.flags, HeightFlag::airborne_mask); }
    bool recovering() const { return has_any_flag(height.flags, HeightFlag::recover); }
};

using CarField = std::array<Car, cars>;
}  // namespace road
