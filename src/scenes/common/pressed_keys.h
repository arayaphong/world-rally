#pragma once
#include "module_abi.h"
#include <bitset>

namespace wrf {

// Tells a fresh press from a release and from the repeats of a key that stays down.
class PressedKeys {
public:
    // Returns true if the event starts a press.
    bool press(wrf_key_event event)
    {
        const bool pressed = event.pressed && !down_[event.key];
        down_[event.key] = event.pressed != 0;
        return pressed;
    }

private:
    std::bitset<256> down_; // every value that wrf_key can hold
};

}  // namespace wrf
