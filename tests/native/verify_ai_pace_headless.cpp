#include "road.h"
#include "road_ai.h"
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
#include <limits>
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

void setup_course(const wrf_host_v2& host, road::RaceSimulation& sim, uint32_t course_id, int player_slot,
                  int lap_limit)
{
    const auto* cfg = road::find_course_config(course_id);
    require(cfg != nullptr, "course config not found");
    sim = road::RaceSimulation{};
    sim.track = road::load_track(wrf::Host(host), *cfg);
    sim.player = player_slot;
    sim.player_controls().assign(road::ControllerKind::human);
    sim.race.lap_limit = lap_limit;
    sim.race.countdown = 0;
    for (int i = 0; i < road::cars; ++i) {
        road::Car& c = sim.field[i];
        c.id = i;
        c.steering_limit = road::car_tuning(i).turn / 65536.;
        c.alternate_color = (i == player_slot);
        c.progress = sim.track.length() - 1000 + (7 - i) * 64;
        c.lateral = (i % 2) ? -128 : 128;
    }
    sim.init_car_heights();
    sim.init_moving_objects();
    sim.init_weapons();
    sim.init_opponents();
}

void test_init_opponents(const wrf_host_v2& host)
{
    road::RaceSimulation sim;

    // Scotland normal (4 laps), player at rear (slot 7)
    setup_course(host, sim, WRF_COURSE_SCOTLAND, 7, 4);
    require(sim.ai_pace_factor == 0x1ea, "Scotland factor");
    require(sim.ai_tactics == 0, "Scotland tactics");
    const uint32_t expected_scot[7] = {
        0x57000, 0x54300, 0x51f00, 0x50000, 0x4d000, 0x4aa00, 0x47900
    };
    for (int i = 0; i < 7; ++i) {
        require(sim.field[i].ai_base_pace == expected_scot[i], "Scotland opponent pace " + std::to_string(i));
        require(sim.field[i].ai_live_pace == expected_scot[i], "Scotland live pace " + std::to_string(i));
    }
    require(sim.field[7].ai_base_pace == 0 && sim.field[7].ai_live_pace == 0, "player pace zero");

    // Scotland normal, player in middle slot 3 must not consume a kPaceDrops entry
    setup_course(host, sim, WRF_COURSE_SCOTLAND, 3, 4);
    for (int i = 0, ai = 0; i < road::cars; ++i) {
        if (i == 3) {
            require(sim.field[i].ai_base_pace == 0, "mid player pace zero");
        } else {
            require(sim.field[i].ai_base_pace == expected_scot[ai++], "mid-slot opponent drop mismatch");
        }
    }

    // Scotland short mode (3 < 4 laps) subtracts 0x8000
    setup_course(host, sim, WRF_COURSE_SCOTLAND, 7, 3);
    require(sim.field[0].ai_base_pace == 0x57000u - 0x8000u, "Scotland short pace");

    // Selection sends four laps for both courses, below the full-pace threshold.
    setup_course(host, sim, WRF_COURSE_RIO, 7, 4);
    require(sim.field[0].ai_base_pace == 0x5e000u, "Rio four-lap pace");
    setup_course(host, sim, WRF_COURSE_TOKYO, 7, 4);
    require(sim.field[0].ai_base_pace == 0x56000u, "Tokyo four-lap pace");

    // Rio (course 2, 5 laps)
    setup_course(host, sim, WRF_COURSE_RIO, 7, 5);
    require(sim.field[0].ai_base_pace == 0x66000u && sim.ai_pace_factor == 0x15eu && sim.ai_tactics == 0,
            "Rio init");

    // Tokyo (course 5, 5 laps)
    setup_course(host, sim, WRF_COURSE_TOKYO, 7, 5);
    require(sim.field[0].ai_base_pace == 0x5e000u && sim.ai_pace_factor == 0xd2u && sim.ai_tactics == 1,
            "Tokyo init");

    // Himalayas (course 16, 5 laps normal & 4 laps short)
    setup_course(host, sim, WRF_COURSE_HIMALAYAS, 7, 5);
    require(sim.field[0].ai_base_pace == 0x60000u && sim.ai_pace_factor == 0x8cu && sim.ai_tactics == 1,
            "Himalayas normal init");
    setup_course(host, sim, WRF_COURSE_HIMALAYAS, 7, 4);
    require(sim.field[0].ai_base_pace == 0x58000u, "Himalayas short init");
    std::printf("Case 1 (init_opponents across courses & short mode): PASS\n");
}

void test_rubber_banding(const wrf_host_v2& host)
{
    road::RaceSimulation sim;
    setup_course(host, sim, WRF_COURSE_SCOTLAND, 7, 4);
    const uint32_t origin = uint32_t(sim.track.length() - 1000);
    sim.race.ticks = 100;

    const uint64_t prod0 = uint64_t(sim.field[0].ai_base_pace) * uint64_t(sim.race.ticks);
    const uint32_t pred0 = origin + 7 * 64 + uint32_t(prod0 >> 16) +
                           uint32_t((uint64_t(sim.ai_pace_factor) * sim.field[0].ai_base_pace) >> 16);

    // Behind predicted -> +0x20000 catch-up clamp
    sim.field[0].progress = double(pred0) - 300.0;
    road::update_opponents_pace(sim);
    require(sim.field[0].ai_live_pace == 0x57000u + 0x20000u, "rubber-band +0x20000 catch-up clamp");

    // Ahead of predicted -> -0x20000 slowdown clamp
    sim.field[0].progress = double(pred0) + 300.0;
    road::update_opponents_pace(sim);
    require(sim.field[0].ai_live_pace == 0x57000u - 0x20000u, "rubber-band -0x20000 slowdown clamp");

    // Floor at 0x30000 for tail car (base=0x47900, 0x47900 - 0x20000 = 0x27900 < 0x30000)
    const uint64_t prod6 = uint64_t(sim.field[6].ai_base_pace) * uint64_t(sim.race.ticks);
    const uint32_t pred6 = origin + 64 + uint32_t(prod6 >> 16) +
                           uint32_t((uint64_t(sim.ai_pace_factor) * sim.field[6].ai_base_pace) >> 16);
    sim.field[6].progress = double(pred6) + 300.0;
    road::update_opponents_pace(sim);
    require(sim.field[6].ai_live_pace == 0x30000u, "rubber-band 0x30000 floor");

    // Post-finish +0x50000 boost
    sim.field[0].progress = double(pred0);
    sim.race.forfeit();
    road::update_opponents_pace(sim);
    require(sim.field[0].ai_live_pace == 0x57000u + 0x50000u, "post-finish +0x50000 boost");
    std::printf("Case 2 (rubber-banding clamps, floor & post-finish): PASS\n");
}

void test_smooth_speed_tracking(const wrf_host_v2& host)
{
    road::RaceSimulation sim;
    setup_course(host, sim, WRF_COURSE_SCOTLAND, 7, 4);
    for (auto& seg : sim.track.rows) {
        seg.elevation = 0;
        seg.heading = 0;
        seg.surface = {2, 2, 2};
        seg.recovery_lateral = 0;
        seg.ai_jump = false;
    }
    sim.track.surfaces.fill(road::Surface{1.0, road::TyreSpray::none, 0, 1, 0, 0, 0});
    sim.track.obstacles.assign(sim.track.groups.size(), {});
    sim.moving_objects.clear();
    sim.init_car_heights();
    sim.field[0].ai_live_pace = 0x50000u;

    // Accelerate with kAiBaseRate = 0xa00
    sim.field[0].speed = 0;
    const auto prev = road::step_vehicles(sim);
    (void)prev;
    require(sim.field[0].speed == road::kAiBaseRate,
            "AI first tick speed mismatch: " + std::to_string(sim.field[0].speed));

    // When speed exceeds limit_speed, AI must decelerate smoothly by ~rate, not snap instantly
    sim.field[0].speed = 0x70000u;
    sim.field[0].ai_live_pace = 0x40000u;
    road::step_vehicles(sim);
    require(sim.field[0].speed == 0x70000u - road::kAiBaseRate,
            "AI smooth decel mismatch: " + std::to_string(sim.field[0].speed));
    std::printf("Case 3 (smooth AI accel/decel at kAiBaseRate=0xa00): PASS\n");
}

void test_line_overtaking_weaving_and_jump(const wrf_host_v2& host, const fs::path& shot_path)
{
    road::RaceSimulation sim;
    setup_course(host, sim, WRF_COURSE_TOKYO, 7, 5);
    for (auto& seg : sim.track.rows) {
        seg.elevation = 0;
        seg.heading = 0;
        seg.surface = {2, 2, 2};
        seg.recovery_lateral = 0;
        seg.ai_jump = false;
    }
    sim.track.surfaces.fill(road::Surface{1.0, road::TyreSpray::none, 0, 1, 0, 0, 0});

    // 4a. Racing line interpolation
    sim.track.rows[5].recovery_lateral = 120;
    sim.track.rows[6].recovery_lateral = 184;
    sim.field[0].progress = 5.0 * 64.0 + 32.0;  // target should interpolate to 152
    sim.field[0].lateral = 100.0;
    sim.field[0].speed = 0x50000u;
    const double step = road::ai_lateral_step(sim, 0, 0x50000u);
    require(std::abs(step - 8.0) < 1e-6, "racing line interpolated lateral step should clamp at +8.0");
    sim.field[0].lateral = 150.0;
    const double small_step = road::ai_lateral_step(sim, 0, 0x50000u);
    require(std::abs(small_step - 2.0) < 1e-6, "racing line step should reach interpolated 152");
    sim.track.rows[5].recovery_lateral = 0;
    sim.track.rows[6].recovery_lateral = 0;

    // 4b. Defensive weaving on Tokyo (tactics == 1) when player is directly behind within 200
    for (int i = 0; i < road::cars; ++i) {
        sim.field[i].progress = 100.0 * (road::cars - i);
        sim.field[i].lateral = 0.0;
        sim.field[i].speed = 0x50000u;
        sim.field[i].ai_weave = 0;
        sim.field[i].ai_weave_dir = 1;
    }
    // Put slot 6 (AI) 100 units ahead of slot 7 (player), both behind everyone else
    sim.field[7].progress = 200.0;
    sim.field[6].progress = 300.0;
    for (int i = 0; i < 6; ++i) sim.field[i].progress = 1000.0 + i * 200.0;
    sim.field[6].ai_weave = 248;
    sim.field[6].ai_weave_dir = 1;
    (void)road::ai_lateral_step(sim, 6, 0x50000u);
    require(sim.field[6].ai_weave == 250 && sim.field[6].ai_weave_dir == 1, "weave approaches 250");
    (void)road::ai_lateral_step(sim, 6, 0x50000u);
    require(sim.field[6].ai_weave == 250 && sim.field[6].ai_weave_dir == -1, "weave reverses dir at +250");

    // 4c. On Scotland (tactics == 0), weave remains 0 and AI ignores player for overtaking
    setup_course(host, sim, WRF_COURSE_SCOTLAND, 7, 4);
    for (auto& seg : sim.track.rows) seg.recovery_lateral = 0;
    for (int i = 0; i < 6; ++i) sim.field[i].progress = 1000.0 + i * 300.0;
    sim.field[7].progress = 350.0;  // ahead of car 6 by 100
    sim.field[6].progress = 250.0;
    sim.field[6].lateral = 0.0;
    sim.field[6].speed = 0x50000u;
    const double scot_no_dodge = road::ai_lateral_step(sim, 6, 0x50000u);
    require(std::abs(scot_no_dodge) < 1e-6 && sim.field[6].ai_weave == 0,
            "Scotland tactics=0 must not dodge player or weave");

    // 4d. Jump on MAP ai_jump and kind==4 moving obstacle
    sim.field[0].speed = 0x80000u;  // >= 0x78000 looks ahead 64
    sim.field[0].progress = 10.0 * 64.0;
    sim.field[0].lateral = 0.0;
    sim.moving_objects.clear();
    require((road::ai_input(sim, 0) & road::kJump) == 0, "no jump before flag");
    sim.track.rows[11].ai_jump = true;
    require((road::ai_input(sim, 0) & road::kJump) != 0, "MAP ai_jump triggers kJump");
    sim.track.rows[11].ai_jump = false;

    unsigned rock4_id = UINT32_MAX;
    for (unsigned id = 0; id < sim.track.object_descriptors.size(); ++id) {
        if (sim.track.object_descriptors[id].kind == road::ObjectKind::drifting_prop) { rock4_id = id; break; }
    }
    if (rock4_id != UINT32_MAX) {
        road::MovingObject mo{};
        mo.id = rock4_id;
        mo.alive = true;
        mo.distance = int(sim.field[0].progress) + 60;
        mo.lateral = 20;
        sim.moving_objects.push_back(mo);
        require((road::ai_input(sim, 0) & road::kJump) != 0, "moving kind=4 ahead triggers kJump");
    }

    // 4e. Render a multi-tick Tokyo checkpoint frame to verify live rendering with AI pack
    road::RaceSimulation vis;
    road::CourseAssets assets;
    road::RoadRenderer renderer;
    road::RoadOverlay overlay;
    const auto* cfg = road::find_course_config(WRF_COURSE_TOKYO);
    vis.track = road::load_track(wrf::Host(host), *cfg);
    assets = road::load_assets(wrf::Host(host), *cfg, vis.track);
    setup_course(host, vis, WRF_COURSE_TOKYO, 7, 5);
    vis.player_controls().set_buttons(road::kAccelerate);
    for (int t = 0; t < 180; ++t) vis.step();
    vis.camera.advance(vis.track, vis.field[vis.player]);
    renderer.draw_if_changed(vis, assets, overlay);
    save_rgb_png(shot_path, renderer.frame.pixels().data(), &assets.palette[0].r);
    std::printf("Case 4 (racing line, overtaking, weaving, jump & Tokyo pack render): PASS\n");
}
}  // namespace

int main(int argc, char** argv)
{
    if (argc != 3) {
        std::fprintf(stderr, "Usage: %s GAME_ROOT OUT_SHOT_PNG\n", argv[0]);
        return 2;
    }
    HostCtx ctx{fs::path(argv[1])};
    const wrf_host_v2 host = silent_host(&ctx, read_res);

    test_init_opponents(host);
    test_rubber_banding(host);
    test_smooth_speed_tracking(host);
    test_line_overtaking_weaving_and_jump(host, fs::path(argv[2]));
    std::printf("ALL 4 HEADLESS AI PACE TESTS PASSED\n");
    return 0;
}
