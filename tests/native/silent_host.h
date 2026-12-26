#pragma once
#include "module_abi.h"
#include <cstdint>

// A host that reads files and does nothing else, for tests that drive the race without its scene.
inline wrf_host_v2 silent_host(void* context, decltype(wrf_host_v2::read_resource) read)
{
    return {WRF_SCENE_ABI_V3, sizeof(wrf_host_v2), context, read,
            [](void*, const std::uint8_t*, const std::uint8_t*) { return 0; },
            [](void*, wrf_key_event* event) { *event = {}; return 0; },
            [](void*, std::uint32_t, const std::uint8_t*, std::uint32_t) { return 0; },
            [](void*, const char*, const std::uint8_t*, std::uint32_t) { return 0; },
            [](void*, std::uint32_t, std::uint32_t) { return 0; },
            [](void*, std::uint32_t, std::uint32_t) { return 0; },
            [](void*, std::uint32_t) { return 0; }};
}
