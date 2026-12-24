#include "road_input.h"
#include "road_controller.h"
#include <algorithm>
#include <cstddef>

namespace road {
namespace {
constexpr std::array<uint32_t, 6> actions{kAccelerate, kBrake, kLeft, kRight, kJump, kFire};
}

// Keep the binding conversion available to C callers and the native keybind test.
extern "C" uint32_t road_input(const wrf_key bindings[6], const uint8_t key_down[WRF_KEY_COUNT])
{
    uint32_t flags = 3;
    for (std::size_t i = 0; i < actions.size(); ++i) {
        const wrf_key key = bindings[i];
        if (key != WRF_KEY_NONE && key < WRF_KEY_COUNT && key_down[key])
            flags |= actions[i];
    }
    return flags;
}

void RoadKeyboard::restore(const wrf_host_v2& host, const Bindings& bindings, const uint8_t cfg[SETUP_SIZE])
{
    down.fill(0);
    std::copy_n(setup_pad_bindings(cfg), pad.size(), pad.begin());
    if (host.struct_size < sizeof(wrf_host_with_keys))
        return;
    const auto& keys = reinterpret_cast<const wrf_host_with_keys&>(host);
    // Carry continuous driving controls across PRERACE. Enter used to confirm a
    // menu must not double as a new jump, fire, pause or demo-exit press.
    for (std::size_t i = 0; i < bindings.size(); ++i) {
        if (actions[i] == kJump || actions[i] == kFire)
            continue;
        const wrf_key key = bindings[i];
        if (key != WRF_KEY_NONE && key < WRF_KEY_COUNT)
            down[key] = keys.held[key];
    }
}

bool RoadKeyboard::apply(wrf_key_event event)
{
    if (event.key == WRF_KEY_NONE || (event.key >= WRF_KEY_COUNT && !wrf_is_pad_key(event.key)))
        return false;
    if (wrf_is_pad_key(event.key) && event.pressed == WRF_PAD_HELD) {
        down[event.key] = event.key == pad[SETUP_PAD_ACCELERATE] || event.key == pad[SETUP_PAD_BRAKE];
        return false;
    }
    const bool pressed = event.pressed && !down[event.key];
    down[event.key] = event.pressed;
    return pressed;
}

uint32_t RoadKeyboard::buttons(const Bindings& bindings) const
{
    const auto pad_down = [this](std::size_t action) {
        const wrf_key key = pad[action];
        return wrf_is_pad_key(key) && down[key];
    };
    uint32_t flags = road_input(bindings.data(), down.data());
    if (down[WRF_PAD_UP] || pad_down(SETUP_PAD_ACCELERATE)) flags |= kAccelerate;
    if (down[WRF_PAD_DOWN] || pad_down(SETUP_PAD_BRAKE)) flags |= kBrake;
    if (down[WRF_PAD_LEFT]) flags |= kLeft;
    if (down[WRF_PAD_RIGHT]) flags |= kRight;
    if (pad_down(SETUP_PAD_JUMP)) flags |= kJump;
    if (pad_down(SETUP_PAD_WEAPON)) flags |= kFire;
    return flags;
}

}  // namespace road
