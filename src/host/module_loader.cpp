#include "module_loader.h"
#include "module_abi.h"
#include "module_services.h"
#include "module_resources.h"
#include "scene_ids.h"

#include <dlfcn.h>

#include <chrono>
#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <memory>
#include <sstream>
#include <stdexcept>
#include <string>
#include <thread>
#include <unordered_map>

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
         << " credits=" << state.credits << " lap_limit=" << state.lap_limit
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

bool valid_name(std::string_view name)
{
    return !name.empty() && name.find_first_not_of(
        "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_-") == std::string_view::npos;
}

void check_status(std::int32_t status, const char* callback, const NativeServices& services)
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

struct LibraryCloser {
    void operator()(void* handle) const noexcept
    {
        if (handle) dlclose(handle);
    }
};

struct LoadedModule {
    // Destruction order matters: the release callback lives in the library.
    std::unique_ptr<void, LibraryCloser> handle;
    ModuleResources resources;

    LoadedModule(std::unique_ptr<void, LibraryCloser> library, const wrf_scene_v3* scene)
        : handle(std::move(library)), resources(scene) {}
};

class ModuleCache {
public:
    ModuleResources& load(const std::filesystem::path& path)
    {
        const std::string key = path.string();
        if (const auto it = cache.find(key); it != cache.end()) {
            return it->second.resources;
        }
        std::unique_ptr<void, LibraryCloser> library(dlopen(path.c_str(), RTLD_NOW | RTLD_LOCAL));
        if (!library) {
            throw std::runtime_error(dlerror());
        }
        if (std::getenv("WRF_TRACE")) {
            std::cout << std::dec << "native_library=" << key << std::endl;
        }
        dlerror();
        const auto get_scene = reinterpret_cast<decltype(&wrf_get_scene)>(dlsym(library.get(), "wrf_get_scene"));
        if (const char* error = dlerror()) {
            throw std::runtime_error(error);
        }
        const auto* scene = get_scene ? get_scene() : nullptr;
        if (!scene) {
            throw std::runtime_error("wrf_get_scene did not return a scene descriptor");
        }
        if (scene->abi_version != WRF_SCENE_ABI_V3) {
            throw std::runtime_error("scene ABI version " + std::to_string(scene->abi_version) +
                                     ", expected " + std::to_string(WRF_SCENE_ABI_V3));
        }
        if (scene->struct_size < sizeof(wrf_scene_v3)) {
            throw std::runtime_error("scene descriptor size " + std::to_string(scene->struct_size) +
                                     ", expected at least " + std::to_string(sizeof(wrf_scene_v3)));
        }
        if (!scene->enter || !scene->update || !scene->leave) {
            throw std::runtime_error("scene descriptor requires enter, update and leave callbacks");
        }
        return cache.try_emplace(key, std::move(library), scene).first->second.resources;
    }

private:
    std::unordered_map<std::string, LoadedModule> cache;
};

wrf_result_v2 run_scene(ModuleResources& module, std::string_view name,
                        NativeServices& services, wrf_state_v2& state, std::uint32_t scene_id)
{
    std::cout << std::dec << "module_load=" << name << " scene=" << scene_id << std::endl;
    const auto* host = &services.host();
    const auto* scene = module.scene();
    void* instance = nullptr;
    trace_state("enter", scene_id, state);
    check_status(module.enter(host, &state, scene_id, &instance), "enter", services);
    const auto leave = [&] {
        scene->leave(instance, host, &state);
        trace_state("leave", scene_id, state);
        std::cout << std::dec << "module_leave=" << name << " scene=" << scene_id << std::endl;
    };
    wrf_result_v2 result{WRF_CONTINUE, 0};
    using Clock = std::chrono::steady_clock;
    constexpr auto tick_period = std::chrono::nanoseconds(1000000000 / 70);
    constexpr int max_catchup_ticks = 5;
    auto next_tick = Clock::now();
    try {
        do {
            if (services.closed()) {
                result.action = WRF_FINISH;
                break;
            }
            const auto now = Clock::now();
            int stepped = 0;
            while (result.action == WRF_CONTINUE && next_tick <= now && stepped < max_catchup_ticks) {
                if (services.closed()) {
                    result.action = WRF_FINISH;
                    break;
                }
                result = {UINT32_MAX, 0};
                const auto status = scene->update(instance, host, &state, &result);
                if (services.closed()) {
                    result.action = WRF_FINISH;
                    break;
                }
                check_status(status, "update", services);
                if (result.action != WRF_CONTINUE && result.action != WRF_RELOAD && result.action != WRF_FINISH) {
                    throw std::runtime_error("invalid scene action " + std::to_string(result.action));
                }
                next_tick += tick_period;
                ++stepped;
            }
            services.pump_audio();
            if (result.action != WRF_CONTINUE) {
                break;
            }
            if (next_tick <= now) {
                next_tick = Clock::now() + tick_period;
            }
            std::this_thread::sleep_until(next_tick);
        } while (result.action == WRF_CONTINUE);
    } catch (...) {
        leave();
        throw;
    }
    leave();
    return result;
}

} // namespace

void run_native_module(const std::filesystem::path& install_root, std::string_view module_name)
{
    if (!valid_name(module_name)) {
        throw std::runtime_error("invalid module name '" + std::string(module_name) +
                                 "' (use ASCII letters, digits, '_' or '-')");
    }
    const auto root = std::filesystem::absolute(install_root).lexically_normal();
    std::filesystem::path path;
    const bool game = module_name == "front";
    try {
        NativeServices services(root);
        ModuleCache modules;
        wrf_state_v2 state{};
        std::uint32_t scene_id = WRF_SCENE_SETUP;
        if (game) {
            state.skip_setup = 1;
        }
        for (;;) {
            path = root / "modules" / (std::string(module_name) + ".so");
            const auto result = run_scene(modules.load(path), module_name, services, state, scene_id);
            if (result.action == WRF_FINISH) {
                services.finish();
                std::cout << std::dec << "module_finish=" << module_name << " scene=" << scene_id << std::endl;
                return;
            }
            if (game) {
                module_name = game_module(result.next_scene);
            }
            scene_id = result.next_scene;
            std::cout << std::dec << "module_reload=" << module_name << " scene=" << scene_id << std::endl;
        }
    } catch (const std::exception& error) {
        const auto prefix = path.string() + ": ";
        if (std::string_view(error.what()).compare(0, prefix.size(), prefix) == 0) {
            throw;
        }
        throw std::runtime_error(prefix + error.what());
    }
}
