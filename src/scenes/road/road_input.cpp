#include "road_input.h"
#include "road_controller.h"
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

void RoadKeyboard::restore(const wrf_host_v2& host, const Bindings& bindings)
{
    down.fill(0);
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
    if (event.key == WRF_KEY_NONE || event.key >= WRF_KEY_COUNT)
        return false;
    const bool pressed = event.pressed && !down[event.key];
    down[event.key] = event.pressed;
    return pressed;
}

uint32_t RoadKeyboard::buttons(const Bindings& bindings) const
{
    return road_input(bindings.data(), down.data());
}

}  // namespace road
