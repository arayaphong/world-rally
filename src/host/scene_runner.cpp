#include "scene_runner.h"
#include "scene_ids.h"
#include "scene_ticks.h"

#include <cstdlib>
#include <iostream>
#include <sstream>
#include <stdexcept>

namespace {

std::string_view game_module(std::uint32_t scene)
{
    switch (scene) {
    case WRF_SCENE_SETUP: case WRF_SCENE_FADE: case WRF_SCENE_SPLIT:
    case WRF_SCENE_BIGI: case WRF_SCENE_START: case WRF_SCENE_HISCORE:
    case WRF_SCENE_CREDITS: return "front";
    case WRF_SCENE_CUP: case WRF_SCENE_DRIVER: case WRF_SCENE_NAME:
    case WRF_SCENE_PRERACE: case WRF_SCENE_HISORT: case WRF_SCENE_GOV: return "selection";
    case WRF_SCENE_ROAD: case WRF_SCENE_ROLLING: return "road";
    default: throw std::runtime_error("unknown game scene " + std::to_string(scene));
    }
}

void trace_state(const char* event, std::uint32_t scene, const wrf_state_v2& state)
{
    if (!std::getenv("WRF_TRACE")) return;
    static constexpr char hex[] = "0123456789abcdef";
    std::ostringstream line;
    line << "native_handoff=" << event << " scene=" << scene << " skip_setup=" << unsigned(state.skip_setup)
         << " fade_in_menu=" << unsigned(state.fade_in_menu) << " course=" << state.course
         << " lap_limit=" << state.lap_limit
         << " grid_ready=" << unsigned(state.grid_ready) << " name_hex=";
    for (unsigned char byte : state.driver_name) {
        line << hex[byte >> 4] << hex[byte & 15];
    }
    line << " grid=";
    const char* separator = "";
    for (const auto& entry : state.grid) {
        line << separator << entry.driver << ':' << unsigned(entry.is_player) << ':' << unsigned(entry.alternate_color);
        separator = ",";
    }
    std::cout << line.str() << std::endl;
}

} // namespace

SceneRunner::SceneRunner(NativeServices& services, Resolver resolver, std::string_view module_name)
    : services(services), resolver(std::move(resolver)), name(module_name), game(module_name == "front"),
      scene(WRF_SCENE_SETUP)
{
    handoff.skip_setup = game;
}

void SceneRunner::start_at(std::uint32_t first_scene, const wrf_state_v2& state)
{
    name = game_module(first_scene);
    scene = first_scene;
    handoff = state;
    handoff.skip_setup = 0;
}

void SceneRunner::enter()
{
    auto& next = resolver(name);
    std::cout << std::dec << "module_load=" << name << " scene=" << scene << std::endl;
    instance = nullptr;
    trace_state("enter", scene, handoff);
    check_scene_status(next.enter(&services.host(), &handoff, scene, &instance), "enter", services);
    module = &next;
    deadline = Clock::now();
}

void SceneRunner::leave()
{
    module->scene()->leave(instance, &services.host(), &handoff);
    module = nullptr;
    trace_state("leave", scene, handoff);
    std::cout << std::dec << "module_leave=" << name << " scene=" << scene << std::endl;
}

bool SceneRunner::step()
{
    if (!module) enter();
    wrf_result_v2 result{WRF_CONTINUE, 0};
    try {
        const auto now = Clock::now();
        result = run_scene_ticks(*module->scene(), instance, services, handoff, deadline, now);
        services.pump_audio();
        if (result.action == WRF_CONTINUE) {
            if (deadline <= now) deadline = Clock::now() + scene_tick_period;
            return true;
        }
    } catch (...) {
        leave();
        throw;
    }
    leave();
    if (result.action == WRF_FINISH) {
        services.finish();
        std::cout << std::dec << "module_finish=" << name << " scene=" << scene << std::endl;
        return false;
    }
    if (game) name = game_module(result.next_scene);
    scene = result.next_scene;
    std::cout << std::dec << "module_reload=" << name << " scene=" << scene << std::endl;
    deadline = Clock::now();
    return true;
}
