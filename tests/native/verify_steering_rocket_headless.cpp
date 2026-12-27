#include "road.h"
#include "road_course_config.h"
#include "road_render.h"
#include "road_sim_physics.h"
#include "silent_host.h"
#include "track_files.h"
#include <png.h>
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <filesystem>
#include <fstream>
#include <stdexcept>
#include <string>

namespace fs = std::filesystem;

namespace {
struct HostCtx {
    fs::path root;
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

void setup_flat(const wrf_host_v2& host, road::RaceSimulation& sim, int driver_id, uint32_t surface_slot)
{
    const auto* cfg = road::find_course_config(WRF_COURSE_SCOTLAND);
    require(cfg != nullptr, "Scotland config missing");
    sim = road::RaceSimulation{};
    sim.track = road::load_track(wrf::Host(host), *cfg);
    for (auto& seg : sim.track.rows) {
        seg.elevation = 0;
        seg.heading = 0;
        seg.surface = {surface_slot * 2, surface_slot * 2, surface_slot * 2};
        seg.recovery_lateral = 0;
        seg.ai_jump = false;
    }
    sim.track.obstacles.assign(sim.track.groups.size(), {});
    sim.moving_objects.clear();
    sim.player = 7;
    sim.player_controls().assign(road::ControllerKind::human);
    sim.race.countdown = 0;
    for (int i = 0; i < road::cars; ++i) {
        road::Car& c = sim.field[i];
        c.id = (i == sim.player) ? driver_id : ((i == driver_id) ? 7 : i);
        c.steering_limit = road::car_tuning(c.id).turn / 65536.;
        c.progress = 1000.0 + i * 200.0;
        c.lateral = (i == sim.player) ? 0.0 : 500.0;
    }
    sim.init_car_heights();
    sim.init_weapons();
    sim.init_opponents();
}

void test_rocket_start_sweet_spot(const wrf_host_v2& host)
{
    road::RaceSimulation sim;
    setup_flat(host, sim, 0, 1);  // driver 0: rate=0x600 (1536)
    sim.race.countdown = 43;
    sim.camera.fly_in = 0;  // already at grid
    sim.player_controls().set_buttons(road::kAccelerate);
    // 43 ticks * 1536 = 0x10200 (inside [0xf000, 0x12000])
    for (int t = 0; t < 43; ++t) sim.step();
    require(sim.race.countdown == 0 && sim.field[sim.player].start.preview == 0x10200u, "countdown ended preserving preview 0x10200");

    sim.player_controls().set_buttons(road::kAccelerate);
    sim.step();  // tick 1 at green
    require(sim.field[sim.player].start.boost_ticks == 200 && sim.field[sim.player].start.slow_ticks == 0, "boost timer active");
    require(sim.field[sim.player].start.preview == 0, "preview cleared");
    require(sim.field[sim.player].speed == 1536u * 4u, "4x acceleration rate on green");
    bool saw_boost = false;
    for (const auto& ev : sim.events) {
        if (ev.kind == road::RaceEventKind::rocket_start) {
            require(ev.flag && ev.id == 0x10200u, "rocket_start event mismatch");
            saw_boost = true;
        }
    }
    require(saw_boost, "missing rocket_start boost event");
    std::printf("Case 1 (Rocket Start sweet spot [0xf000, 0x12000] + 4x rate): PASS\n");
}

void test_overrev_stall_and_underrev(const wrf_host_v2& host)
{
    road::RaceSimulation sim;
    setup_flat(host, sim, 0, 1);

    // Under-rev (< 0xf000): normal 1x rate
    sim.race.countdown = 20;
    sim.camera.fly_in = 0;
    sim.player_controls().set_buttons(road::kAccelerate);
    for (int t = 0; t < 20; ++t) sim.step();  // 20 * 1536 = 0x7800 < 0xf000
    require(sim.race.countdown == 0 && sim.field[sim.player].start.preview == 0x7800u, "under-rev preview");
    sim.step();
    require(sim.field[sim.player].start.boost_ticks == 0 && sim.field[sim.player].start.slow_ticks == 0, "under-rev no timers");
    require(sim.field[sim.player].speed == 1536u, "under-rev 1x rate");

    // Over-rev (> 0x12000): 200-tick stall, 1/4x accelerate rate (brake unaffected)
    setup_flat(host, sim, 0, 1);
    sim.race.countdown = 55;
    sim.camera.fly_in = 0;
    sim.player_controls().set_buttons(road::kAccelerate);
    for (int t = 0; t < 55; ++t) sim.step();  // 55 * 1536 = 0x14a00 > 0x12000
    require(sim.race.countdown == 0 && sim.field[sim.player].start.preview == 0x14a00u, "over-rev preview");
    sim.step();
    require(sim.field[sim.player].start.slow_ticks == 200 && sim.field[sim.player].start.boost_ticks == 0, "stall timer active");
    require(sim.field[sim.player].speed == (1536u >> 2), "stall 1/4x accelerate rate");
    bool saw_stall = false;
    for (const auto& ev : sim.events) {
        if (ev.kind == road::RaceEventKind::rocket_start) {
            require(!ev.flag && ev.id == 0x14a00u, "stall event mismatch");
            saw_stall = true;
        }
    }
    require(saw_stall, "missing rocket_start stall event");
    std::printf("Case 2 (Over-rev stall 1/4x rate & under-rev normal start): PASS\n");
}

void test_steering_drag_and_drift(const wrf_host_v2& host)
{
    // Driver 3 (base_turn_delay=1, delay on dry 0xc000 is 0): enters drift immediately upon hitting lock
    road::RaceSimulation sim;
    setup_flat(host, sim, 3, 1);  // surface 1 = dry road (0xc000, 0x3000)
    road::Car& car3 = sim.field[sim.player];
    car3.speed = road::car_tuning(3).top;  // 0x74000
    sim.player_controls().set_buttons(road::kAccelerate | road::kRight);
    int ticks_to_drift = 0;
    for (int t = 0; t < 150; ++t) {
        sim.step();
        if (car3.steering.force != 0) {
            ticks_to_drift = t + 1;
            break;
        }
    }
    require(ticks_to_drift > 0 && ticks_to_drift < 80, "driver 3 should enter drift promptly at lock");
    for (int t = 0; t < 20; ++t) sim.step();
    require(car3.steering.force == -car3.steering.wheel && car3.steering.drag > 0, "turn_force and turn_drag active");
    require(car3.steering.drag <= (car3.speed >> 2), "turn_drag bounded by speed >> 2");

    // Releasing steering deducts turn_drag from speed once and clears drift fields
    const uint32_t expected_speed_after = car3.speed - car3.steering.drag;
    sim.player_controls().set_buttons(road::kAccelerate);
    sim.step();
    require(car3.steering.force == 0 && car3.steering.drag == 0 && car3.steering.lock_ticks == 0, "drift cleared on release");
    require(car3.speed <= expected_speed_after + road::car_tuning(3).rate &&
            car3.speed >= expected_speed_after - road::car_tuning(3).rate,
            "turn_drag deducted from car.speed on release");

    // Driver 0 (base_turn_delay=70, delay on dry 0xc000 = (70*0xc000)>>16 = 52 full-lock ticks)
    setup_flat(host, sim, 0, 1);
    road::Car& car0 = sim.field[sim.player];
    car0.speed = road::car_tuning(0).top;
    sim.player_controls().set_buttons(road::kAccelerate | road::kRight);
    for (int t = 0; t < 180; ++t) {
        sim.step();
        if (car0.steering.force != 0) break;
    }
    require(car0.steering.lock_ticks == 52 && car0.steering.force != 0,
            "driver 0 dry delay should be 52 ticks, got " + std::to_string(car0.steering.lock_ticks));
    std::printf("Case 3 (Steering drag buildup, release deduction & base_turn_delay): PASS\n");
}

void test_surface_slide_and_drift_penalty(const wrf_host_v2& host, const fs::path& shot_path)
{
    // Dry (divisor 0x3000 -> timer = 0x5a000 = 5.625) vs Wet (surfaces[7] divisor 0x10000 -> 0x1e0000 = 30)
    road::RaceSimulation dry_sim, wet_sim;
    setup_flat(host, dry_sim, 3, 1);
    setup_flat(host, wet_sim, 3, 7);
    dry_sim.field[dry_sim.player].speed = 0x50000u;
    wet_sim.field[wet_sim.player].speed = 0x50000u;
    dry_sim.player_controls().set_buttons(road::kAccelerate | road::kRight);
    wet_sim.player_controls().set_buttons(road::kAccelerate | road::kRight);
    dry_sim.step();
    wet_sim.step();
    // On first direction tick, lateral_timer was set then checked next tick; both started with 0x5a000 vs 0x1e0000
    require(dry_sim.field[dry_sim.player].steering.slide_time == 0x5a000, "dry lateral_timer mismatch");
    require(wet_sim.field[wet_sim.player].steering.slide_time == 0x1e0000, "wet lateral_timer mismatch");

    // Drift penalty: straight driving beats hard swerving from equal speed
    road::RaceSimulation s_straight, s_drift;
    setup_flat(host, s_straight, 3, 1);
    setup_flat(host, s_drift, 3, 1);
    const uint32_t top = road::car_tuning(3).top;
    s_straight.field[s_straight.player].speed = top;
    s_drift.field[s_drift.player].speed = top;
    s_straight.player_controls().set_buttons(road::kAccelerate);
    s_drift.player_controls().set_buttons(road::kAccelerate | road::kRight);
    const double p0_s = s_straight.field[s_straight.player].progress;
    const double p0_d = s_drift.field[s_drift.player].progress;
    for (int t = 0; t < 80; ++t) {
        s_straight.step();
        s_drift.step();
    }
    const double adv_straight = s_straight.field[s_straight.player].progress - p0_s;
    const double adv_drift = s_drift.field[s_drift.player].progress - p0_d;
    require(adv_straight > adv_drift + 15.0,
            "straight progress should clearly exceed drifting progress");

    // Render 320x200 Scotland frame of driver 3 in hard turn drift
    road::RaceSimulation vis;
    road::CourseAssets assets;
    road::RoadRenderer renderer;
    const auto* cfg = road::find_course_config(WRF_COURSE_SCOTLAND);
    vis.track = road::load_track(wrf::Host(host), *cfg);
    assets = road::load_assets(wrf::Host(host), *cfg, vis.track);
    vis.player = 7;
    vis.player_controls().assign(road::ControllerKind::human);
    vis.race.lap_limit = 4;
    vis.race.countdown = 0;
    for (int i = 0; i < road::cars; ++i) {
        road::Car& c = vis.field[i];
        c.id = (i == 7) ? 3 : ((i == 3) ? 7 : i);
        c.steering_limit = road::car_tuning(c.id).turn / 65536.;
        c.alternate_color = (i == 7);
        c.progress = vis.track.length() - 1000 + (7 - i) * 64;
        c.lateral = (i % 2) ? -128 : 128;
    }
    vis.init_car_heights();
    vis.init_moving_objects();
    vis.init_weapons();
    vis.init_opponents();
    vis.field[vis.player].speed = road::car_tuning(3).top;
    vis.player_controls().set_buttons(road::kAccelerate | road::kRight);
    for (int t = 0; t < 75; ++t) vis.step();
    vis.camera.advance(vis.track, vis.field[vis.player]);
    renderer.draw_if_changed(vis, assets);
    save_rgb_png(shot_path, renderer.frame.pixels().data(), &assets.palette[0].r);
    std::printf("Case 4 (Surface lateral slide, drift penalty & skid render): PASS\n");
}
}  // namespace

void test_analog_steering(const wrf_host_v2& host)
{
    const auto drive = [&](road::RaceSimulation& sim, uint32_t buttons, int32_t wheel, int ticks) -> const road::Car& {
        road::Car& car = sim.field[sim.player];
        sim.player_controls().set_buttons(road::kAccelerate | buttons);
        sim.player_controls().set_steering(wheel);
        for (int t = 0; t < ticks; ++t) {
            car.speed = road::car_tuning(car.id).top;
            car.lateral = 0;
            sim.step();
        }
        return car;
    };
    const int32_t lock = int32_t(road::car_tuning(0).turn);
    road::RaceSimulation keys, stick;
    setup_flat(host, keys, 0, 1);
    setup_flat(host, stick, 0, 1);
    for (int t = 0; t < 150; ++t) {
        const auto& a = drive(keys, road::kRight, 0, 1);
        const auto& b = drive(stick, 0, WRF_STEERING_FULL, 1);
        require(a.steering.wheel == b.steering.wheel && a.steering.force == b.steering.force && a.steering.drag == b.steering.drag,
                "a full stick equals a held key");
    }
    setup_flat(host, keys, 0, 1);
    setup_flat(host, stick, 0, 1);
    require(drive(stick, 0, WRF_STEERING_FULL / 2, 10).steering.wheel == drive(keys, road::kRight, 0, 10).steering.wheel,
            "a half stick turns the wheel no faster than a key");
    require(drive(stick, 0, WRF_STEERING_FULL / 2, 150).steering.wheel == lock / 2, "a half stick holds half lock");
    require(stick.field[stick.player].steering.force == 0 && stick.field[stick.player].steering.drag == 0,
            "half lock does not build up drift");
    const auto& eased = drive(stick, 0, WRF_STEERING_FULL / 4, 1);
    require(eased.steering.wheel < lock / 2 && eased.steering.wheel > lock / 4, "easing the stick unwinds gradually");
    require(drive(stick, 0, WRF_STEERING_FULL / 4, 100).steering.wheel == lock / 4, "a quarter stick holds quarter lock");
    require(drive(stick, 0, -WRF_STEERING_FULL / 4, 100).steering.wheel == -(lock / 4), "the stick steers left");
    require(drive(stick, road::kRight, -WRF_STEERING_FULL, 1).steering.wheel > 0, "a held key overrides the stick");
    require(drive(stick, 0, 0, 100).steering.wheel == 0, "a centred stick straightens the wheel");
    stick.field[stick.player].items.reverse_ticks = 50;
    require(drive(stick, 0, WRF_STEERING_FULL / 2, 5).steering.wheel < 0, "the reverse mine swaps the stick");
    std::printf("Case 5 (Analog steering): PASS\n");
}

int main(int argc, char** argv)
{
    if (argc != 3) {
        std::fprintf(stderr, "Usage: %s GAME_ROOT OUT_SHOT_PNG\n", argv[0]);
        return 2;
    }
    HostCtx ctx{fs::path(argv[1])};
    const wrf_host_v2 host = silent_host(&ctx, read_res);

    test_rocket_start_sweet_spot(host);
    test_overrev_stall_and_underrev(host);
    test_steering_drag_and_drift(host);
    test_surface_slide_and_drift_penalty(host, fs::path(argv[2]));
    test_analog_steering(host);
    std::printf("ALL 5 HEADLESS STEERING/ROCKET-START TESTS PASSED\n");
    return 0;
}
