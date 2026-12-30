#pragma once

#include "module_abi.h"
#include "module_resources.h"
#include "module_services.h"

#include <chrono>
#include <cstdint>
#include <functional>
#include <string>
#include <string_view>

// Runs the scene sequence one batch of ticks at a time. The caller waits until
// next_tick() on native, or returns to the browser between animation frames.
class SceneRunner {
public:
    using Clock = std::chrono::steady_clock;
    // Returns the module by name: front, selection or road.
    using Resolver = std::function<ModuleResources&(std::string_view name)>;

    // Starting at "front" plays the whole game. Any other name repeats that module.
    SceneRunner(NativeServices& services, Resolver resolver, std::string_view module_name);

    // Returns false once the game has finished. A failed scene is left before the error is thrown.
    bool step();
    // Leave the running scene, for hosts that end without the game finishing.
    void stop() { if (module) leave(); }
    Clock::time_point next_tick() const { return deadline; }
    std::uint32_t scene_id() const { return scene; }
    const wrf_state_v2& state() const { return handoff; }
    // Replace the initial handoff for hosts that offer direct course selection. The game still follows later scenes.
    void start_at(std::uint32_t first_scene, const wrf_state_v2& state);

private:
    NativeServices& services;
    Resolver resolver;
    std::string name;
    bool game;
    wrf_state_v2 handoff{};
    std::uint32_t scene;
    ModuleResources* module = nullptr;
    void* instance = nullptr;
    Clock::time_point deadline{};

    void enter();
    void leave();
};
