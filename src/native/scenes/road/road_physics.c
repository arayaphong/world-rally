#include "module_abi.h"

uint32_t road_input(const wrf_key bindings[6], const uint8_t key_down[WRF_KEY_COUNT])
{
    static const uint32_t actions[] = {
        UINT32_C(0x20000000), UINT32_C(0x10000000), // Accelerate, brake
        UINT32_C(0x80000000), UINT32_C(0x40000000), // Left, right
        UINT32_C(0x08000000), UINT32_C(0x00010000)
    };
    uint32_t flags = 3;
    for (unsigned i = 0; i < sizeof(actions) / sizeof(actions[0]); ++i)
        if (bindings[i] != WRF_KEY_NONE && key_down[bindings[i]]) flags |= actions[i];
    return flags;
}

uint32_t road_next_speed(uint32_t speed, uint32_t rate, uint32_t limit, uint32_t flags)
{
    if (speed > limit)
        return speed - (rate < speed - limit ? rate : speed - limit);

    // Speed is 16.16. The race advances one step at a time and handles the
    // starting countdown before invoking this calculation.
    if (flags & UINT32_C(0x20000000)) {
        speed += rate;
        return (int32_t)speed > (int32_t)limit ? limit : speed;
    }
    speed -= rate;
    if (flags & UINT32_C(0x10000000)) speed -= rate * 3u;
    return (int32_t)speed < 0 ? 0 : speed;
}
