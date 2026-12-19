#pragma once

#include "module_abi.h"

#include <chrono>
#include <cstdint>
#include <stdexcept>
#include <string>

inline constexpr auto scene_tick_period = std::chrono::nanoseconds(1000000000 / 70);

template<class Services>
void check_scene_status(std::int32_t status, const char* callback, const Services& services)
{
    if (status) {
        auto message = std::string(callback) + " returned " + std::to_string(status);
        const auto detail = services.error();
        if (!detail.empty()) {
            message += ": " + detail;
        }
        throw std::runtime_error(message);
    }
}

// Use one clock sample for the batch. Time spent rendering belongs to the next batch.
template<class Services>
wrf_result_v2 run_scene_ticks(const wrf_scene_v3& scene, void* instance, Services& services,
                              wrf_state_v2& state, std::chrono::steady_clock::time_point& next_tick,
                              std::chrono::steady_clock::time_point now)
{
    auto advance = scene.update;
    decltype(wrf_scene_with_render::render) render = nullptr;
    if (scene.struct_size >= sizeof(wrf_scene_with_render)) {
        const auto* ext = reinterpret_cast<const wrf_scene_with_render*>(&scene);
        if (ext->advance && ext->render) {
            advance = ext->advance;
            render = ext->render;
        }
    }

    constexpr int max_catchup_ticks = 5;
    const auto* host = &services.host();
    wrf_result_v2 result{WRF_CONTINUE, 0};
    int stepped = 0;
    while (next_tick <= now && stepped < max_catchup_ticks) {
        if (services.closed()) return {WRF_FINISH, 0};
        result = {UINT32_MAX, 0};
        const auto status = advance(instance, host, &state, &result);
        if (services.closed()) return {WRF_FINISH, 0};
        check_scene_status(status, render ? "advance" : "update", services);
        if (result.action != WRF_CONTINUE && result.action != WRF_RELOAD && result.action != WRF_FINISH)
            throw std::runtime_error("invalid scene action " + std::to_string(result.action));
        next_tick += scene_tick_period;
        ++stepped;
        if (result.action != WRF_CONTINUE) break;
    }
    if (render && stepped) {
        const auto status = render(instance, host);
        if (services.closed()) return {WRF_FINISH, 0};
        check_scene_status(status, "render", services);
    }
    return result;
}
