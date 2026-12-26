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
    jump = 1u << 27,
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
    int16_t boost_ticks{};
    int16_t reverse_ticks{};
    int16_t protection_ticks{};
    WeaponSelector selector{WeaponSelector::none};
    int8_t last_attacker{-1};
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

struct StartState {
    uint32_t preview{};
    int16_t boost_ticks{}, slow_ticks{};

    void rev(int driver_id, uint32_t input);
    uint32_t launch();
    uint32_t acceleration(uint32_t rate) const;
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
    uint32_t speed{};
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
    HeightFlag height_flags{HeightFlag::none};      // vertical state bits (+0xcc)
    HeightFlag prev_height_flags{HeightFlag::none};
    bool grounded{true};
    int16_t recovery_delay{};       // +0xae
    int32_t recovery_distance{};    // 16.16 +0xfc
    uint16_t recovery_cycle{};
    bool recovery_blink{};
    int32_t edge_timer{};
    int32_t edge_phase{};
    bool edge_pulse{};
    DriverController controls;
    HeightFlag pending_launch{HeightFlag::none};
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
    bool airborne() const { return has_any_flag(height_flags, HeightFlag::airborne_mask); }
    bool recovering() const { return has_any_flag(height_flags, HeightFlag::recover); }
};

using CarField = std::array<Car, cars>;
}  // namespace road
