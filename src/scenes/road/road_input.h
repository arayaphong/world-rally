#pragma once
#include "module_abi.h"
#include "setup.h"
#include <array>
#include <bitset>
#include <cstdint>
#include <span>

namespace road {

// The keys and gamepad buttons that are down, and what the player chose them to do.
class RoadKeyboard {
public:
    using Bindings = std::array<wrf_key, 6>;

    // held tells for each key whether it was down when the race started. It is empty if the host does not know.
    explicit RoadKeyboard(const wrf::Setup& setup, std::span<const std::uint8_t> held = {});

    // Returns true if the event starts a press.
    bool apply(wrf_key_event event);
    // The button flags of road_controller.h.
    std::uint32_t buttons() const;
    // In the order of the settings.
    const Bindings& bindings() const { return bindings_; }

private:
    Bindings bindings_;
    wrf::Setup::PadButtons pad_;
    std::bitset<WRF_PAD_END> down_;
};

}  // namespace road
