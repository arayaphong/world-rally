#pragma once
#include "module_abi.h"
#include "setup.h"
#include <array>

namespace road {

struct RaceSimulation;

class RoadRumble {
public:
    unsigned strength(const RaceSimulation& sim);

private:
    bool jumping{}; // from the takeoff until the last bounce
};

class RoadKeyboard {
public:
    using Bindings = std::array<wrf_key, 6>;
    void restore(const wrf_host_v2& host, const Bindings& bindings, const wrf::Setup& setup);
    bool apply(wrf_key_event event);
    uint32_t buttons(const Bindings& bindings) const;

private:
    std::array<uint8_t, WRF_PAD_END> down{};
    wrf::Setup::PadButtons pad{};
};

// The keys that the player chose, in the order of the settings.
RoadKeyboard::Bindings key_bindings(const wrf::Setup& setup);

}  // namespace road
