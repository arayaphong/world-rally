#include "module_abi.h"
#include "scene_ids.h"
#include "road.h"
#include "road_course_config.h"
#include "road_render.h"
#include "road_sim_physics.h"
#include <dlfcn.h>
#include <png.h>
#include <algorithm>
#include <array>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <deque>
#include <filesystem>
#include <fstream>
#include <stdexcept>
#include <string>
#include <vector>

namespace fs = std::filesystem;

namespace {
struct HostCtx {
    fs::path root;
    std::deque<wrf_key_event> keys;
    std::array<uint8_t, WRF_FRAME_WIDTH * WRF_FRAME_HEIGHT> last_frame{};
    std::array<uint8_t, WRF_PALETTE_BYTES> last_palette{};
    bool has_frame{false};
};

int32_t read_res(void* ctx, const char* path, uint64_t offset, uint8_t* out, uint32_t cap, uint32_t* got)
{
    *got = 0;
    const auto full = static_cast<HostCtx*>(ctx)->root / path;
    std::ifstream in(full, std::ios::binary);
    if (!in) return -2;
    in.seekg(0, std::ios::end);
    const auto sz = uint64_t(in.tellg());
    if (offset >= sz) return 0;
    const uint32_t n = uint32_t(std::min<uint64_t>(cap, sz - offset));
    in.seekg(offset);
    in.read(reinterpret_cast<char*>(out), n);
    *got = n;
    return 0;
}

int32_t present_res(void* ctx, const uint8_t* idx, const uint8_t* pal)
{
    auto* h = static_cast<HostCtx*>(ctx);
    std::copy_n(idx, h->last_frame.size(), h->last_frame.begin());
    std::copy_n(pal, h->last_palette.size(), h->last_palette.begin());
    h->has_frame = true;
    return 0;
}

int32_t poll_res(void* ctx, wrf_key_event* ev)
{
    auto* h = static_cast<HostCtx*>(ctx);
    if (h->keys.empty()) {
        *ev = {WRF_KEY_NONE, 0};
        return 0;
    }
    *ev = h->keys.front();
    h->keys.pop_front();
    return 0;
}

int32_t submit_res(void*, uint32_t, const uint8_t*, uint32_t) { return 0; }
int32_t write_res(void*, const char*, const uint8_t*, uint32_t) { return 0; }
int32_t track_res(void*, uint32_t, uint32_t) { return 0; }
int32_t engine_res(void*, uint32_t, uint32_t) { return 0; }
int32_t effect_res(void*, uint32_t) { return 0; }

void save_rgb_png(const fs::path& path, const uint8_t* idx, const uint8_t* pal)
{
    FILE* fp = std::fopen(path.c_str(), "wb");
    if (!fp) throw std::runtime_error("cannot open png " + path.string());
    png_structp png = png_create_write_struct(PNG_LIBPNG_VER_STRING, nullptr, nullptr, nullptr);
    png_infop info = png_create_info_struct(png);
    png_init_io(png, fp);
    png_set_IHDR(png, info, 320, 200, 8, PNG_COLOR_TYPE_RGB, PNG_INTERLACE_NONE,
                 PNG_COMPRESSION_TYPE_DEFAULT, PNG_FILTER_TYPE_DEFAULT);
    png_write_info(png, info);
    std::array<uint8_t, 320 * 3> row{};
    for (int y = 0; y < 200; ++y) {
        for (int x = 0; x < 320; ++x) {
            const uint8_t c = idx[y * 320 + x];
            row[x * 3 + 0] = pal[c * 3 + 0];
            row[x * 3 + 1] = pal[c * 3 + 1];
            row[x * 3 + 2] = pal[c * 3 + 2];
        }
        png_write_row(png, row.data());
    }
    png_write_end(png, nullptr);
    png_destroy_write_struct(&png, &info);
    std::fclose(fp);
}

void require(bool cond, const std::string& msg)
{
    if (!cond) throw std::runtime_error("ASSERT FAILED: " + msg);
}

void setup_sim(const wrf_host_v2& host, road::RaceSimulation& sim, road::CourseAssets& assets)
{
    const auto* cfg = road::find_course_config(WRF_COURSE_SCOTLAND);
    require(cfg != nullptr, "Scotland config missing");
    sim = road::RaceSimulation{};
    sim.track.load(host, *cfg);
    assets.load(host, *cfg, sim.track);
    for (auto& seg : sim.track.rows) {
        seg.elevation = 0;
        seg.heading = 0;
        seg.surface = {2, 2, 2};
        seg.recovery_lateral = 0;
        seg.ai_jump = false;
    }
    sim.track.obstacles.assign(sim.track.groups.size(), {});
    sim.moving_objects.clear();
    sim.player = 0;
    sim.limit = 4;
    sim.countdown = 0;
    const double len = sim.track.length();
    for (int i = 0; i < road::cars; ++i) {
        road::Car& c = sim.field[i];
        c.id = i;
        c.steering_limit = road::car_tuning(c.id).turn / 65536.;
        c.progress = len - 1000.0 + (7 - i) * 64.0;
        c.lateral = (i % 2) ? -128.0 : 128.0;
    }
    sim.init_car_heights();
    sim.init_weapons();
    sim.init_opponents();
}

void test_lap_and_best_lap(const wrf_host_v2& host)
{
    road::RaceSimulation sim;
    road::CourseAssets assets;
    setup_sim(host, sim, assets);
    const double len = sim.track.length();

    // Advance across start line (lap 0 -> 1): race_ticks starts at 0, best_lap stays 0.
    sim.field[0].progress = len + 10.0;
    road::step_surfaces_and_laps(sim);
    require(sim.field[0].lap == 1, "expected lap 1 after crossing start");
    require(sim.field[0].race_ticks == 0 && sim.field[0].lap_ticks == 0,
            "race_ticks/lap_ticks start at 0 on crossing 0->1");
    require(sim.field[0].best_lap == 0, "best_lap must stay 0 after lap 0->1");

    // Simulate 100 ticks in lap 1, then cross to lap 2.
    for (int t = 0; t < 100; ++t) road::step_surfaces_and_laps(sim);
    require(sim.field[0].race_ticks == 100 && sim.field[0].lap_ticks == 100, "lap 1 ticks == 100");
    sim.field[0].progress = len * 2.0 + 10.0;
    road::step_surfaces_and_laps(sim);
    require(sim.field[0].lap == 2, "expected lap 2");
    require(sim.field[0].best_lap == 101 && sim.field[0].lap_ticks == 0 && sim.field[0].race_ticks == 101,
            "best_lap recorded on 1->2");

    // Simulate slower lap (150 ticks), best_lap must remain 101.
    for (int t = 0; t < 150; ++t) road::step_surfaces_and_laps(sim);
    sim.field[0].progress = len * 3.0 + 10.0;
    road::step_surfaces_and_laps(sim);
    require(sim.field[0].lap == 3 && sim.field[0].best_lap == 101, "slower lap must not overwrite best_lap");

    // Simulate faster lap (80 ticks), best_lap must update to 81.
    for (int t = 0; t < 80; ++t) road::step_surfaces_and_laps(sim);
    sim.field[0].progress = len * 4.0 + 10.0;
    road::step_surfaces_and_laps(sim);
    require(sim.field[0].lap == 4 && sim.field[0].best_lap == 81, "faster lap must update best_lap");

    // Finish line (4 -> 5) and extra crossing (5 -> 6): finish_rank assigned once, race_ticks frozen.
    for (int t = 0; t < 90; ++t) road::step_surfaces_and_laps(sim);
    sim.field[0].progress = len * 5.0 + 10.0;
    road::step_surfaces_and_laps(sim);
    const uint32_t frozen_total = sim.field[0].race_ticks;
    require(sim.field[0].finish_rank == 0 && sim.field[0].best_lap == 81, "finish rank 0 and best lap preserved");
    for (int t = 0; t < 20; ++t) road::step_surfaces_and_laps(sim);
    sim.field[0].progress = len * 6.0 + 10.0;
    road::step_surfaces_and_laps(sim);
    require(sim.field[0].finish_rank == 0 && sim.field[0].race_ticks == frozen_total && sim.field[0].best_lap == 81,
            "extra lap crossing after finish must not overwrite finish_rank, race_ticks, or best_lap");
    std::printf("Case 1 (per-car race_ticks, best_lap, single finish_rank): PASS\n");
}

void test_three_car_gate_and_banners(const wrf_host_v2& host, const fs::path& out_dir)
{
    road::RaceSimulation sim;
    road::CourseAssets assets;
    setup_sim(host, sim, assets);
    const double len = sim.track.length();

    // Player finishes 1st alone: gate waits until 3 cars finish (test2/00).
    sim.field[0].lap = 4;
    sim.field[0].race_ticks = 1200;
    sim.field[0].progress = len * 5.0 + 5.0;
    road::step_surfaces_and_laps(sim);
    sim.evaluate_finish_gate();
    require(sim.field[0].finish_rank == 0 && !sim.finished && sim.finish_status == 0,
            "1 finished car must not end the race yet");

    // 2nd car finishes: still waiting for 3rd.
    sim.field[1].lap = 4;
    sim.field[1].progress = len * 5.0 + 5.0;
    road::step_surfaces_and_laps(sim);
    sim.evaluate_finish_gate();
    require(sim.field[1].finish_rank == 1 && !sim.finished, "2 finished cars must not end the race yet");

    // 3rd car finishes: now gate closes with status 1 ("you win!").
    sim.field[2].lap = 4;
    sim.field[2].progress = len * 5.0 + 5.0;
    road::step_surfaces_and_laps(sim);
    sim.evaluate_finish_gate();
    require(sim.field[2].finish_rank == 2 && sim.finished && sim.finish_status == 1,
            "3rd finished car closes race with status 1");

    road::RoadRenderer renderer;
    road::RoadOverlay overlay{};
    renderer.draw(sim, assets, overlay);
    save_rgb_png(out_dir / "finish-win.png", renderer.frame.data(), assets.palette.data());

    // Check 2nd place banner ("well done!") and 4th place banner ("you lose!") render cleanly.
    road::RaceSimulation sim2;
    setup_sim(host, sim2, assets);
    for (int i = 0; i < 3; ++i) {
        sim2.field[i].finish_rank = i;
        sim2.field[i].lap = 5;
    }
    sim2.finished_count = 3;
    std::swap(sim2.field[0], sim2.field[1]);  // player index 0 now has finish_rank=1
    sim2.evaluate_finish_gate();
    require(sim2.finished && sim2.finish_status == 1, "2nd place finished");
    renderer.draw(sim2, assets, overlay);
    const auto frame_well_done = renderer.frame;
    sim2.field[0].finish_rank = 3;  // 4th place -> "you lose!"
    renderer.draw(sim2, assets, overlay);
    require(renderer.frame != frame_well_done, "2nd place and 4th place finish banners must differ");

    std::printf("Case 2 (3-car finish gate + YOU WIN / WELL DONE / YOU LOSE banners): PASS\n");
}

void test_timeout_42000_cases(const wrf_host_v2& host, const fs::path& out_dir)
{
    road::RaceSimulation sim;
    road::CourseAssets assets;
    const double len = [&] {
        setup_sim(host, sim, assets);
        return double(sim.track.length());
    }();

    // test6: clock >= 42000 with only 2 finished cars stays running until 3rd finishes.
    setup_sim(host, sim, assets);
    sim.race_clock = 42020;
    sim.field[1].finish_rank = 0;
    sim.field[2].finish_rank = 1;
    sim.finished_count = 2;
    sim.evaluate_finish_gate();
    require(!sim.finished && sim.finish_status == 0, "test6: <3 finished cars must not trigger timeout");
    sim.field[3].lap = 4;
    sim.field[3].progress = len * 5.0 + 5.0;
    road::step_surfaces_and_laps(sim);
    sim.evaluate_finish_gate();
    require(sim.finished && sim.finish_status == 2 && sim.field[0].finish_rank == -1,
            "test6: 3rd car at >=42000 closes with status 2 and player unranked");

    // test4: 3 AI finished, clock 41999 -> still running; clock 42000 -> timeout status 2.
    setup_sim(host, sim, assets);
    sim.field[1].finish_rank = 0;
    sim.field[2].finish_rank = 1;
    sim.field[3].finish_rank = 2;
    sim.finished_count = 3;
    sim.race_clock = 41999;
    sim.evaluate_finish_gate();
    require(!sim.finished && sim.finish_status == 0, "test4: 41999 must not timeout");
    sim.race_clock = 42000;
    sim.evaluate_finish_gate();
    require(sim.finished && sim.finish_status == 2 && sim.field[0].finish_rank == -1,
            "test4: 42000 must trigger timeout status 2");

    // c2: player completed lap 1 (best_lap=3312) and timed out in lap 2 -> total=0, best_lap preserved.
    sim.field[0].lap = 2;
    sim.field[0].race_ticks = 41352;
    sim.field[0].best_lap = 3312;
    road::RoadRenderer renderer;
    road::RoadOverlay overlay{};
    renderer.draw(sim, assets, overlay);
    save_rgb_png(out_dir / "finish-timeout-lose.png", renderer.frame.data(), assets.palette.data());
    const uint32_t out_total = sim.field[0].finish_rank >= 0 ? sim.field[0].race_ticks : 0u;
    require(out_total == 0 && sim.field[0].best_lap == 3312,
            "c2: unranked timeout sets total_ticks=0 while preserving best_lap");

    // test5: player crosses finish line at exact tick 42000 -> status 1 (ranked).
    setup_sim(host, sim, assets);
    sim.field[1].finish_rank = 0;
    sim.field[2].finish_rank = 1;
    sim.finished_count = 2;
    sim.race_clock = 42000;
    sim.field[0].lap = 4;
    sim.field[0].race_ticks = 41600;
    sim.field[0].progress = len * 5.0 + 5.0;
    road::step_surfaces_and_laps(sim);
    sim.evaluate_finish_gate();
    require(sim.finished && sim.finish_status == 1 && sim.field[0].finish_rank == 2,
            "test5: player finishing at 42000 gets status 1 and rank 2");

    std::printf("Case 3 (timeout 42000: test4, test5, test6, c2 unranked+best_lap): PASS\n");
}

void test_road_so_pause_and_lose(const fs::path& install_dir, const fs::path& out_dir)
{
    void* lib = dlopen((install_dir / "modules/road.so").c_str(), RTLD_NOW | RTLD_LOCAL);
    require(lib != nullptr, "failed to load road.so");
    auto get_scene = reinterpret_cast<const wrf_scene_v3* (*)()>(dlsym(lib, "wrf_get_scene"));
    require(get_scene != nullptr, "missing wrf_get_scene");
    const wrf_scene_v3* scene = get_scene();
    require(scene && scene->abi_version == WRF_SCENE_ABI_V3, "unexpected scene ABI");

    HostCtx hctx{};
    hctx.root = install_dir;
    wrf_host_v2 host{WRF_SCENE_ABI_V3, sizeof(wrf_host_v2), &hctx,
                     read_res, present_res, poll_res, submit_res, write_res, track_res, engine_res, effect_res};
    wrf_state_v2 state{};
    state.course = WRF_COURSE_SCOTLAND;
    state.credits = 1;
    state.lap_limit = 4;
    std::memcpy(state.driver_name, "aaa", 3);
    state.grid_ready = 1;
    for (uint32_t i = 0; i < WRF_RACER_COUNT; ++i) {
        state.grid[i] = {i, uint8_t(i == 0), uint8_t(i == 0)};
    }

    void* instance = nullptr;
    require(scene->enter(&host, &state, WRF_SCENE_ROAD, &instance) == 0, "road enter failed");
    wrf_result_v2 res{};

    auto push_tap = [&](wrf_key key) {
        hctx.keys.push_back({key, 1});
        hctx.keys.push_back({key, 0});
    };

    // Run through fly-in (~146) + countdown (210) + ~30 green ticks (ticks < 70): Escape must NOT pause.
    for (int i = 0; i < 386; ++i) {
        require(scene->update(instance, &host, &state, &res) == 0, "update failed during countdown");
    }
    push_tap(WRF_KEY_ESCAPE);
    require(scene->update(instance, &host, &state, &res) == 0, "update failed at early Escape");
    const auto frame_before_pause = hctx.last_frame;
    // Run 80 more ticks while accelerating -> still running (takes ticks past 70), Escape did not freeze race.
    hctx.keys.push_back({WRF_KEY_UP, 1});
    for (int i = 0; i < 80; ++i) {
        require(scene->update(instance, &host, &state, &res) == 0, "update failed after early Escape");
    }
    require(hctx.last_frame != frame_before_pause, "early Escape before tick 70 must not pause");
    hctx.keys.push_back({WRF_KEY_UP, 0});
    require(scene->update(instance, &host, &state, &res) == 0, "key release update failed");

    // Now ticks >= 70: Escape opens 3-option pause menu; repeated Escape must keep it paused.
    push_tap(WRF_KEY_ESCAPE);
    require(scene->update(instance, &host, &state, &res) == 0, "pause open failed");
    require(hctx.has_frame, "missing pause frame");
    save_rgb_png(out_dir / "pause-3options.png", hctx.last_frame.data(), hctx.last_palette.data());
    const auto paused_frame = hctx.last_frame;

    push_tap(WRF_KEY_ESCAPE);
    for (int i = 0; i < 30; ++i) {
        require(scene->update(instance, &host, &state, &res) == 0, "update during pause failed");
    }
    require(hctx.last_frame == paused_frame, "repeated Escape must stay paused with frozen simulation");

    // Down -> LOSE, Enter -> sets finish_status=2 and writes race_result.
    push_tap(WRF_KEY_DOWN);
    require(scene->update(instance, &host, &state, &res) == 0, "pause Down failed");
    require(hctx.last_frame != paused_frame, "pause cursor did not move to LOSE");
    push_tap(WRF_KEY_ENTER);
    require(scene->update(instance, &host, &state, &res) == 0, "pause LOSE confirm failed");
    require(res.action == WRF_CONTINUE, "LOSE must show banner before Enter returns");
    require(state.race_result.result_ready == 1 && state.race_result.finish_status == 2,
            "LOSE must populate race_result with finish_status=2");
    require(state.race_result.entries[0].finish_rank == -1 && state.race_result.entries[0].total_ticks == 0,
            "LOSE must leave player unranked with total_ticks=0");

    // Enter again exits finished screen to HISORT while keeping race_result.
    push_tap(WRF_KEY_ENTER);
    require(scene->update(instance, &host, &state, &res) == 0, "exit after LOSE failed");
    require(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_HISORT, "Enter after LOSE must reload HISORT");
    require(state.race_result.result_ready == 1 && state.race_result.finish_status == 2,
            "race_result must persist across road leave for next scene");

    scene->leave(instance, &host, &state);
    dlclose(lib);
    std::printf("Case 4 (road.so ABI pause 3-options, Esc guard <70, freeze, LOSE->race_result): PASS\n");
}
}  // namespace

int main(int argc, char** argv)
{
    if (argc != 3) {
        std::fprintf(stderr, "Usage: %s INSTALL_DIR OUT_DIR\n", argv[0]);
        return 2;
    }
    const fs::path install_dir = fs::absolute(argv[1]);
    const fs::path out_dir = fs::absolute(argv[2]);
    fs::create_directories(out_dir);

    HostCtx ctx{};
    ctx.root = install_dir;
    wrf_host_v2 host{WRF_SCENE_ABI_V3, sizeof(wrf_host_v2), &ctx,
                     read_res, present_res, poll_res, submit_res, write_res, track_res, engine_res, effect_res};
    test_lap_and_best_lap(host);
    test_three_car_gate_and_banners(host, out_dir);
    test_timeout_42000_cases(host, out_dir);
    test_road_so_pause_and_lose(install_dir, out_dir);
    std::printf("ALL HEADLESS ROAD LIFECYCLE TESTS PASSED\n");
    return 0;
}
