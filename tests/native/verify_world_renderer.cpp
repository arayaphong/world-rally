// The race does not know which renderer draws it: verify_world_renderer GAME_ROOT OUTPUT_DIR
// Two races on the same course get the same buttons. The pictures of the DOS game show one of them, and a renderer
// without any pictures the other one. Every car, every moving thing and every view must stay the same.
#include "unit/require.h"
#include "road.h"
#include "road_controller.h"
#include "road_course_config.h"
#include "road_render.h"
#include "road_sim_physics.h"
#include "silent_host.h"
#include "track_files.h"
#include "unit/fake_host.h"
#include <algorithm>
#include <cstdio>
#include <fstream>
#include <memory>
#include <stdexcept>
#include <string>
#include <type_traits>
#include <utility>

namespace {
constexpr int race_ticks = 1400;

std::int32_t read_file(void* root, const char* path, std::uint64_t offset, std::uint8_t* out, std::uint32_t capacity,
                       std::uint32_t* got)
{
    *got = 0;
    std::ifstream input(*static_cast<std::string*>(root) + "/" + path, std::ios::binary);
    if (!input) return -2;
    input.seekg(static_cast<std::streamoff>(offset));
    input.read(reinterpret_cast<char*>(out), capacity);
    *got = static_cast<std::uint32_t>(input.gcount());
    return 0;
}

// Paints the screen in one color and remembers what it has seen.
struct PlainRenderer final : road::WorldRenderer {
    static constexpr std::uint8_t color = 77;
    int drawn{};
    road::WorldView last;

    void draw(wrf::Frame& target, const road::WorldView& view, float) override
    {
        target.clear(color);
        last = view;
        ++drawn;
    }
};

road::RaceSimulation race_on(const wrf::Host& host, const road::CourseConfig& course)
{
    road::RaceSimulation sim;
    sim.track = road::load_track(host, course);
    sim.player = road::cars - 1;
    sim.player_controls().assign(road::ControllerKind::human);
    for (int i = 0; i < road::cars; ++i) {
        auto& car = sim.field[i];
        car.id = i;
        car.steering_limit = road::car_tuning(car.id).turn / 65536.;
        car.progress = sim.track.length() - 1000 + (7 - i) * 64;
        car.lateral = i % 2 ? -128 : 128;
    }
    sim.race.player_rank = road::cars;
    sim.init_car_heights();
    sim.init_moving_objects();
    sim.init_weapons();
    sim.init_opponents();
    sim.camera.advance(sim.track, sim.field[sim.player]);
    return sim;
}

void drive(road::RaceSimulation& sim)
{
    const auto& car = sim.field[sim.player];
    const double off = sim.track.segment_at(road::row_of(car.progress) + 4).recovery_lateral - car.lateral;
    std::uint32_t buttons = road::kAccelerate;
    if (off > 12) buttons |= road::kRight;
    if (off < -12) buttons |= road::kLeft;
    if (sim.race.ticks % 350 > 344) buttons |= road::kJump;
    if (sim.race.ticks % 210 > 204) buttons |= road::kFire;
    sim.player_controls().set_buttons(buttons);
    sim.step();
    sim.events.clear();
}

void require_same(const road::RaceSimulation& a, const road::RaceSimulation& b)
{
    require(a.race.ticks == b.race.ticks && a.race.countdown == b.race.countdown && a.race.player_rank == b.race.player_rank, "the clock");
    for (int i = 0; i < road::cars; ++i) {
        const auto &one = a.field[i], &other = b.field[i];
        require(one.progress == other.progress && one.lateral == other.lateral && one.speed == other.speed && one.steer == other.steer &&
                one.height.now() == other.height.now() && one.timing.lap == other.timing.lap && one.items.selector == other.items.selector,
                "the cars");
    }
    require(std::ranges::equal(a.moving_objects, b.moving_objects, [](const auto& one, const auto& other) {
        return one.id == other.id && one.lateral == other.lateral && one.height == other.height && one.distance == other.distance &&
               one.alive == other.alive && one.state.index() == other.state.index();
    }), "the moving objects");
}

void check_course(const wrf::Host& host, std::uint32_t id)
{
    const auto& course = *road::find_course_config(id);
    auto shown = race_on(host, course), plain = race_on(host, course);
    auto sprites = road::load_renderer(host, course, shown.track);
    auto owned = std::make_unique<PlainRenderer>();
    const PlainRenderer& seen = *owned;
    road::RoadRenderer other(std::move(owned), road::load_hud(host, course.level, nullptr));
    require(!other.resources().world && other.resources().hud, "a renderer that keeps nothing");
    require(sprites.palette() == other.palette(), "the colors come from the course");

    while (shown.race.ticks < race_ticks) {
        drive(shown);
        drive(plain);
        sprites.draw_if_changed(shown);
        other.draw_if_changed(plain);
        require_same(shown, plain);
        require(road::view_of(shown) == road::view_of(plain), "the view");
    }
    require(seen.drawn > race_ticks && seen.last == road::view_of(plain), "it drew each moment");
    const auto untouched = std::ranges::count(std::as_const(other.frame).pixels(), PlainRenderer::color);
    require(untouched > 40000 && untouched < 64000, "the instruments lie over its picture");
    require(std::ranges::count(std::as_const(sprites.frame).pixels(), PlainRenderer::color) < 20000, "the other picture shows the world");
    std::printf("Course %u: %d pictures, lap %d, the same race\n", id, seen.drawn, plain.field[plain.player].timing.lap);
}

void check_choice(const wrf::Host& host)
{
    const auto& course = *road::find_course_config(WRF_COURSE_SCOTLAND);
    const auto track = road::load_track(host, course);
    const auto choose = [&](std::string_view name) {
        return error_of<std::runtime_error>([&] { road::load_renderer(host, course, track, {}, name); });
    };
    require(choose("sprite") == "no error" && choose(road::default_world_renderer) == "no error", "the renderer of the DOS pictures");
    require(choose("crayon") == "there is no renderer \"crayon\"" && choose("") != "no error" && choose("sprite2") != "no error", "unknown names");
    require(choose("sprite/neon") == "the sprite renderer has no styles", "a style goes on to the renderer");

    // A renderer finds only what one of its own kind has kept.
    struct OtherModels : road::KeptModels {};
    const auto first = road::load_renderer(host, course, track).resources();
    require(road::load_renderer(host, course, track, first).resources().world == first.world, "pictures stay for the next race");
    require(road::load_renderer(host, course, track, {first.hud, std::make_shared<OtherModels>()}).resources().world != nullptr, "models of another renderer");
}
}  // namespace

int main(int argc, char** argv)
{
    if (argc != 3) return 2;
    try {
        std::string root = argv[1];
        const wrf_host_v2 services = silent_host(&root, read_file);
        const wrf::Host host(services);
        check_choice(host);
        for (const std::uint32_t course : {1u, 6u, 11u, 16u}) check_course(host, course);
    } catch (const std::exception& error) {
        std::fprintf(stderr, "FAIL: %s\n", error.what());
        return 1;
    }
}
