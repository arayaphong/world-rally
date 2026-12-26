// SceneModule turns a class into the C interface: life of the scene, errors, resources and separate drawing.
#include "scene_module.h"
#include "fake_host.h"
#include "pressed_keys.h"
#include "require.h"
#include "trace.h"
#include <cstdlib>
#include <memory>
#include <new>

namespace {
int alive = 0;

struct Simple {
    static constexpr const char* name = "simple";
    static constexpr std::int32_t failure = 2;
    static bool handles(std::uint32_t id) { return id == 3 || id == 4; }

    Simple(const wrf::Host& services, wrf_state_v2& state, std::uint32_t id) : host(services)
    {
        if (id == 4) throw std::runtime_error("no such page");
        host.play_track(1, 2);
        state.course = 5;
        ++alive;
    }
    ~Simple()
    {
        --alive;
        host.stop_track();
    }
    Simple(const Simple&) = delete;
    Simple& operator=(const Simple&) = delete;

    wrf_result_v2 update(wrf_state_v2& state)
    {
        switch (state.course++) {
        case 5: return wrf::stay();
        case 6: return wrf::go_to(9);
        case 7: return wrf::quit_game();
        case 8: throw std::bad_alloc();
        case 9: throw 1;
        default: host.play_effect(3); return wrf::stay();
        }
    }

    wrf::Host host;
};

struct Drawing {
    struct Resources { std::shared_ptr<const int> number; };
    static constexpr const char* name = "drawing";
    static constexpr std::int32_t failure = 1;
    static bool handles(std::uint32_t) { return true; }
    static inline int loads = 0;

    Drawing(const wrf::Host& services, wrf_state_v2&, std::uint32_t id, Resources& resources) : host(services)
    {
        if (!resources.number) resources.number = std::make_shared<const int>(++loads);
        if (id == 1) throw std::runtime_error("stopped after loading");
        number = resources.number;
    }
    wrf_result_v2 update(wrf_state_v2&) { return wrf::stay(); }
    void render() { host.present({}, {}); }

    wrf::Host host;
    std::shared_ptr<const int> number;
};

void check_simple()
{
    FakeHost fake;
    auto* host = &fake.base();
    wrf_state_v2 state{};
    wrf_result_v2 result{77, 77};
    void* instance = &fake;
    const auto* scene = wrf::SceneModule<Simple>::descriptor();
    require(scene->abi_version == WRF_SCENE_ABI_V3 && scene->struct_size == sizeof(wrf_scene_v3), "only the basic interface");

    require(printed([&] { require(scene->enter(host, &state, 4, &instance) == 2 && !instance, "a constructor that throws"); }) ==
                "simple: no such page\n", "its message");
    printed([&] {
        require(scene->enter(host, &state, 5, &instance) == 2, "a scene of another module");
        require(scene->enter(host, &state, 3, nullptr) == 2 && scene->enter(nullptr, &state, 3, &instance) == 2, "missing arguments");
        fake.failing = "track";
        require(scene->enter(host, &state, 3, &instance) == 14 && !instance, "the status of the host comes back");
        fake.base().struct_size = 8;
        require(scene->enter(host, &state, 3, &instance) == 2, "an old host");
        require(scene->update(nullptr, host, &state, &result) == 2, "no scene");
    });
    scene->leave(nullptr, host, &state);
    require(alive == 0, "nothing stays behind");
    fake.failing.clear();
    fake.base().struct_size = sizeof(fake.services);
    fake.take_calls();

    require(scene->enter(host, &state, 3, &instance) == 0 && instance && alive == 1, "enter");
    const auto update = [&] { return scene->update(instance, host, &state, &result); };
    require(update() == 0 && result.action == WRF_CONTINUE, "stay");
    require(update() == 0 && result.action == WRF_RELOAD && result.next_scene == 9, "go to another scene");
    require(update() == 0 && result.action == WRF_FINISH, "quit");
    require(printed([&] { require(update() == 2, "out of memory"); }).starts_with("simple: "), "its message");
    require(printed([&] { require(update() == 2, "any other exception"); }) == "simple: unknown error\n", "its message");
    fake.failing = "effect";
    require(printed([&] { require(update() == 14, "an error of the host"); }) == "simple: cannot play a sound\n", "its message");
    scene->leave(instance, host, &state);
    require(alive == 0 && fake.take_calls() == "track 1 2, effect 3, track 0 0", "leave stops the music");
}

void check_resources()
{
    FakeHost fake;
    auto* host = &fake.base();
    wrf_state_v2 state{};
    wrf_result_v2 result{};
    void *first = nullptr, *second = nullptr, *slot = nullptr;
    const auto* basic = wrf::SceneModule<Drawing>::descriptor();
    require(basic->struct_size == sizeof(wrf_scene_with_render), "the whole interface");
    const auto& scene = *reinterpret_cast<const wrf_scene_with_render*>(basic);
    printed([&] { require(scene.base.enter_cached(host, &state, 1, &first, &slot) == 1 && !slot, "a failure keeps nothing"); });
    require(scene.base.enter_cached(host, &state, 0, &first, &slot) == 0 && slot && Drawing::loads == 2, "the first scene loads");
    basic->leave(first, host, &state);
    require(scene.base.enter_cached(host, &state, 0, &second, &slot) == 0 && Drawing::loads == 2, "the second one does not");
    basic->leave(second, host, &state);
    require(basic->enter(host, &state, 0, &first) == 0 && Drawing::loads == 3, "without a slot it loads again");

    require(scene.advance(first, host, &state, &result) == 0 && fake.take_calls().empty(), "advance does not draw");
    require(scene.render(first, host) == 0 && fake.take_calls() == "present", "render does");
    require(basic->update(first, host, &state, &result) == 0 && fake.take_calls() == "present", "update does both");
    fake.failing = "present";
    printed([&] { require(basic->update(first, host, &state, &result) == 14, "an error while drawing"); });
    basic->leave(first, host, &state);
    scene.base.release_resources(slot);
    scene.base.release_resources(nullptr);
}

void check_small_parts()
{
    wrf::PressedKeys keys;
    require(keys.press({WRF_KEY_UP, 1}) && !keys.press({WRF_KEY_UP, 1}) && !keys.press({WRF_KEY_UP, 0}), "one press");
    require(keys.press({WRF_KEY_UP, 1}) && keys.press({WRF_PAD_A, 1}) && keys.press({255, 1}), "other keys");
    require(printed([] { wrf::trace("speed={} at={:.2f} {:#x}", 7u, 1.5, 255); }) == "speed=7 at=1.50 0xff\n", "a traced line");
}
}  // namespace

int main()
{
    setenv("WRF_TRACE", "1", 1);
    check_simple();
    check_resources();
    check_small_parts();
}
