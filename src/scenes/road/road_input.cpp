#include "road_input.h"
#include "road_controller.h"
#include "setup_keys.h"
#include <algorithm>
#include <cstddef>

namespace road {
namespace {
// Both in the order of the settings.
constexpr std::array key_actions{kAccelerate, kBrake, kLeft, kRight, kJump, kFire};
constexpr std::array pad_actions{kAccelerate, kBrake, kJump, kFire};
static_assert(pad_actions.size() == SETUP_PAD_COUNT);

struct Direction {
    wrf_key key;
    std::uint32_t action;
};
constexpr std::array directions{Direction{WRF_PAD_UP, kAccelerate}, Direction{WRF_PAD_DOWN, kBrake},
                                Direction{WRF_PAD_LEFT, kLeft}, Direction{WRF_PAD_RIGHT, kRight}};

// ROAD has these two bits on at all times.
constexpr std::uint32_t always_set = 3;

bool is_key(wrf_key key) { return key != WRF_KEY_NONE && key < WRF_KEY_COUNT; }
// Whether an action goes on for as long as its button is down.
bool is_held(std::uint32_t action) { return action != kJump && action != kFire; }
}  // namespace

RoadKeyboard::RoadKeyboard(const wrf::Setup& setup, std::span<const std::uint8_t> held) : pad_(setup.pad_buttons())
{
    std::ranges::transform(setup.bindings, bindings_.begin(), setup_key);
    // Keep the throttle that is down since the page before the race. The Enter that left that page
    // must not count as a new jump, shot, pause or end of the demonstration.
    for (std::size_t i = 0; i < bindings_.size(); ++i) {
        const wrf_key key = bindings_[i];
        if (is_key(key) && key < held.size() && is_held(key_actions[i])) down_[key] = held[key];
    }
}

bool RoadKeyboard::apply(wrf_key_event event)
{
    const wrf_key key = event.key;
    if (wrf_is_pad_key(key) && event.pressed == WRF_PAD_HELD) {
        down_[key] = key == pad_[SETUP_PAD_ACCELERATE] || key == pad_[SETUP_PAD_BRAKE];
        return false;
    }
    if (!is_key(key) && !wrf_is_pad_key(key)) return false;
    const bool pressed = event.pressed && !down_[key];
    down_[key] = event.pressed;
    return pressed;
}

std::uint32_t RoadKeyboard::buttons() const
{
    std::uint32_t flags = always_set;
    for (std::size_t i = 0; i < bindings_.size(); ++i)
        if (is_key(bindings_[i]) && down_[bindings_[i]]) flags |= key_actions[i];
    for (std::size_t i = 0; i < pad_.size(); ++i)
        if (wrf_is_pad_key(pad_[i]) && down_[pad_[i]]) flags |= pad_actions[i];
    for (const auto& [key, action] : directions)
        if (down_[key]) flags |= action;
    return flags;
}

}  // namespace road
