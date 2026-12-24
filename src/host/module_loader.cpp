#include "module_loader.h"
#include "module_abi.h"
#include "module_services.h"
#include "module_resources.h"
#include "scene_runner.h"
#include "scene_ids.h"

#include <dlfcn.h>

#include <cstdlib>
#include <iostream>
#include <memory>
#include <stdexcept>
#include <string>
#include <thread>
#include <unordered_map>

namespace {

bool valid_name(std::string_view name)
{
    return !name.empty() && name.find_first_not_of(
        "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_-") == std::string_view::npos;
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

} // namespace

void run_native_module(const std::filesystem::path& install_root, std::string_view module_name)
{
    if (!valid_name(module_name)) {
        throw std::runtime_error("invalid module name '" + std::string(module_name) +
                                 "' (use ASCII letters, digits, '_' or '-')");
    }
    const auto root = std::filesystem::absolute(install_root).lexically_normal();
    std::filesystem::path path;
    try {
        NativeServices services(root);
        ModuleCache modules;
        SceneRunner runner(services, [&](std::string_view name) -> ModuleResources& {
            path = root / "modules" / (std::string(name) + ".so");
            return modules.load(path);
        }, module_name);
        while (runner.step()) {
            std::this_thread::sleep_until(runner.next_tick());
            const auto scene = runner.scene_id();
            services.update_gamepad(scene == WRF_SCENE_ROAD ? GamepadMode::Race :
                                    scene == WRF_SCENE_SETUP ? GamepadMode::Setup : GamepadMode::Menu);
        }
    } catch (const std::exception& error) {
        const auto prefix = path.string() + ": ";
        if (std::string_view(error.what()).compare(0, prefix.size(), prefix) == 0) {
            throw;
        }
        throw std::runtime_error(prefix + error.what());
    }
}
