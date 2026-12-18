#pragma once
#include "module_abi.h"
#include <array>

namespace road {

class RoadKeyboard {
public:
    using Bindings = std::array<wrf_key, 6>;
    void restore(const wrf_host_v2& host, const Bindings& bindings);
    bool apply(wrf_key_event event);
    uint32_t buttons(const Bindings& bindings) const;

private:
    std::array<uint8_t, WRF_KEY_COUNT> down{};
};

}  // namespace road
