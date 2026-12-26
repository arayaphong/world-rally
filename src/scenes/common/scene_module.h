#pragma once
#include "host.h"
#include "module_abi.h"
#include <concepts>
#include <cstdint>
#include <cstdio>
#include <exception>
#include <memory>
#include <stdexcept>
#include <utility>

namespace wrf {

// What happens after a tick.
constexpr wrf_result_v2 stay() { return {WRF_CONTINUE, 0}; }
constexpr wrf_result_v2 go_to(std::uint32_t scene) { return {WRF_RELOAD, scene}; }
constexpr wrf_result_v2 quit_game() { return {WRF_FINISH, 0}; }

// A scene is a class. Its constructor enters the scene and its destructor leaves it:
//     static constexpr const char* name;       // starts its error messages
//     static constexpr std::int32_t failure;   // status when the reason has none of its own
//     static bool handles(std::uint32_t scene_id);
//     Scene(const Host&, wrf_state_v2&, std::uint32_t scene_id);
//     wrf_result_v2 update(wrf_state_v2&);     // one tick
// It may keep the Host. It reports errors by exceptions, which end here.
template <class Scene>
concept AnyScene = requires(Scene scene, wrf_state_v2& state, std::uint32_t id) {
    { Scene::name } -> std::convertible_to<const char*>;
    { Scene::failure } -> std::convertible_to<std::int32_t>;
    { Scene::handles(id) } -> std::same_as<bool>;
    { scene.update(state) } -> std::same_as<wrf_result_v2>;
};

// A scene with render() draws there instead of in update(), so that late ticks can share one picture.
template <class Scene>
concept DrawsSeparately = requires(Scene scene) { scene.render(); };

// A scene with a Resources type takes one as its last constructor argument. It fills in what it has to load,
// and finds that there again the next time. Copies must be cheap and share the data.
template <class Scene>
concept KeepsResources = std::copyable<typename Scene::Resources>;

template <class Scene>
struct SceneResources { struct type {}; };
template <KeepsResources Scene>
struct SceneResources<Scene> { using type = typename Scene::Resources; };

// The C interface of a scene. The module returns SceneModule<Scene>::descriptor() from wrf_get_scene.
template <AnyScene Scene>
class SceneModule {
    using Resources = typename SceneResources<Scene>::type;

public:
    static const wrf_scene_v3* descriptor()
    {
        static constexpr wrf_scene_with_render scene = [] {
            wrf_scene_with_render all{{{WRF_SCENE_ABI_V3, sizeof(wrf_scene_v3), enter, update, leave}, nullptr, nullptr},
                                      nullptr, nullptr};
            if constexpr (KeepsResources<Scene>) {
                all.base.base.struct_size = sizeof(wrf_scene_with_resources);
                all.base.enter_cached = enter_cached;
                all.base.release_resources = release_resources;
            }
            if constexpr (DrawsSeparately<Scene>) {
                all.base.base.struct_size = sizeof(wrf_scene_with_render);
                all.advance = advance;
                all.render = render;
            }
            return all;
        }();
        return &scene.base.base;
    }

private:
    // No exception may reach the host. Printing must not need memory, which may be what ran out.
    template <class Action>
    static std::int32_t guard(Action action) noexcept
    {
        try {
            action();
            return 0;
        } catch (const HostError& error) {
            return error.status(); // the host reports its own error, and a closed window is none
        } catch (const std::exception& error) {
            report(error.what());
        } catch (...) {
            report("unknown error");
        }
        return Scene::failure;
    }

    static void report(const char* reason) noexcept
    {
        for (const char* part : {static_cast<const char*>(Scene::name), ": ", reason, "\n"}) std::fputs(part, stderr);
    }

    static Scene& scene_of(void* instance)
    {
        if (!instance) throw std::invalid_argument("the scene has not started");
        return *static_cast<Scene*>(instance);
    }

    static std::int32_t enter(const wrf_host_v2* host, wrf_state_v2* state, std::uint32_t id, void** instance)
    {
        return enter_cached(host, state, id, instance, nullptr);
    }

    static std::int32_t enter_cached(const wrf_host_v2* host, wrf_state_v2* state, std::uint32_t id, void** instance,
                                     void** slot)
    {
        return guard([&] {
            if (!host || !state || !instance) throw std::invalid_argument("the host left out an argument");
            *instance = nullptr;
            if (!Scene::handles(id)) throw std::invalid_argument("this module does not have the scene");
            const Host services(*host);
            if constexpr (KeepsResources<Scene>) {
                auto* kept = slot ? static_cast<Resources*>(*slot) : nullptr;
                Resources resources = kept ? *kept : Resources{};
                auto scene = std::make_unique<Scene>(services, *state, id, resources);
                if (kept) *kept = std::move(resources);
                else if (slot) *slot = std::make_unique<Resources>(std::move(resources)).release();
                *instance = scene.release();
            } else {
                *instance = std::make_unique<Scene>(services, *state, id).release();
            }
        });
    }

    static std::int32_t advance(void* instance, const wrf_host_v2*, wrf_state_v2* state, wrf_result_v2* result)
    {
        return guard([&] { *result = scene_of(instance).update(*state); });
    }

    static std::int32_t render(void* instance, const wrf_host_v2*)
    {
        return guard([&] {
            if constexpr (DrawsSeparately<Scene>) scene_of(instance).render();
        });
    }

    static std::int32_t update(void* instance, const wrf_host_v2* host, wrf_state_v2* state, wrf_result_v2* result)
    {
        if (const auto status = advance(instance, host, state, result)) return status;
        return render(instance, host);
    }

    static void leave(void* instance, const wrf_host_v2*, wrf_state_v2*) { delete static_cast<Scene*>(instance); }

    static void release_resources(void* resources) { delete static_cast<Resources*>(resources); }
};

}  // namespace wrf
