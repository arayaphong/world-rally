#include "module_loader.h"
#include "module_abi.h"
#include "module_services.h"

#include <dlfcn.h>

#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <memory>
#include <stdexcept>
#include <string>

namespace {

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

wrf_result_v1 run_scene(const std::filesystem::path& path, std::string_view name,
                        NativeServices& services, wrf_state_v1& state, std::uint32_t scene_id)
{
    const auto close_library = [](void* handle) { dlclose(handle); };
    std::unique_ptr<void, decltype(close_library)> library(dlopen(path.c_str(), RTLD_NOW | RTLD_LOCAL), close_library);
    if (!library) {
        throw std::runtime_error(dlerror());
    }
    if (std::getenv("WRF_TRACE")) {
        std::cout << "native_library=" << path.string() << std::endl;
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
    if (scene->abi_version != WRF_SCENE_ABI_V1) {
        throw std::runtime_error("scene ABI version " + std::to_string(scene->abi_version) +
                                 ", expected " + std::to_string(WRF_SCENE_ABI_V1));
    }
    if (scene->struct_size < sizeof(wrf_scene_v1)) {
        throw std::runtime_error("scene descriptor size " + std::to_string(scene->struct_size) +
                                 ", expected at least " + std::to_string(sizeof(wrf_scene_v1)));
    }
    if (!scene->enter || !scene->update || !scene->leave) {
        throw std::runtime_error("scene descriptor requires enter, update and leave callbacks");
    }

    std::cout << "module_load=" << name << " scene=" << scene_id << std::endl;
    const auto* host = &services.host();
    check_status(scene->enter(host, &state, scene_id), "enter", services);
    const auto leave = [&] {
        scene->leave(host, &state);
        std::cout << "module_leave=" << name << " scene=" << scene_id << std::endl;
    };
    wrf_result_v1 result{};
    try {
        do {
            if (services.closed()) {
                result.action = WRF_FINISH;
                break;
            }
            result = {UINT32_MAX, 0};
            const auto status = scene->update(host, &state, &result);
            if (services.closed()) {
                result.action = WRF_FINISH;
                break;
            }
            check_status(status, "update", services);
            if (result.action != WRF_CONTINUE && result.action != WRF_RELOAD && result.action != WRF_FINISH) {
                throw std::runtime_error("invalid scene action " + std::to_string(result.action));
            }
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
    const auto path = root / "modules" / (std::string(module_name) + ".so");
    try {
        NativeServices services(root);
        wrf_state_v1 state{};
        std::uint32_t scene_id = 0;
        for (;;) {
            const auto result = run_scene(path, module_name, services, state, scene_id);
            if (result.action == WRF_FINISH) {
                services.finish();
                std::cout << "module_finish=" << module_name << " scene=" << scene_id << std::endl;
                return;
            }
            scene_id = result.next_scene;
            std::cout << "module_reload=" << module_name << " scene=" << scene_id << std::endl;
        }
    } catch (const std::exception& error) {
        const auto prefix = path.string() + ": ";
        if (std::string_view(error.what()).compare(0, prefix.size(), prefix) == 0) {
            throw;
        }
        throw std::runtime_error(prefix + error.what());
    }
}
