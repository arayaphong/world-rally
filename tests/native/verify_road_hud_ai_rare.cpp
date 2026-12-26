#include "module_abi.h"
#include "road.h"
#include "road_course_config.h"
#include "road_render.h"
#include "road_sim_physics.h"
#include "track_files.h"
#include "road_weapons.h"
#include <png.h>
#include <algorithm>
#include <array>
#include <cstdio>
#include <filesystem>
#include <fstream>
#include <stdexcept>
#include <string>
#include <vector>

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

int32_t present_res(void*, const uint8_t*, const uint8_t*) { return 0; }
int32_t poll_res(void*, wrf_key_event* ev) { *ev = {WRF_KEY_NONE, 0}; return 0; }
int32_t submit_res(void*, uint32_t, const uint8_t*, uint32_t) { return 0; }
int32_t write_res(void*, const char*, const uint8_t*, uint32_t) { return 0; }
int32_t track_res(void*, uint32_t, uint32_t) { return 0; }
int32_t engine_res(void*, uint32_t, uint32_t) { return 0; }
int32_t effect_res(void*, uint32_t) { return 0; }

void require(bool cond, const char* msg)
{
    if (!cond) {
        std::fprintf(stderr, "ASSERT FAILED: %s\n", msg);
        throw std::runtime_error(msg);
    }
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

void setup_sim(const wrf_host_v2& host, road::RaceSimulation& sim, road::CourseAssets& assets)
{
    const auto* config = road::find_course_config(WRF_COURSE_SCOTLAND);
    require(config != nullptr, "Scotland config missing");
    sim = road::RaceSimulation{};
    sim.track = road::load_track(wrf::Host(host), *config);
    assets = road::load_assets(wrf::Host(host), *config, sim.track);
    for (int i = 0; i < road::cars; ++i) {
        sim.field[i].id = i;
        sim.field[i].steering_limit = road::car_tuning(i).turn / 65536.;
        sim.field[i].progress = sim.track.length() - 1000 + (7 - i) * 64;
        sim.field[i].lateral = (i % 2) ? -128 : 128;
    }
    sim.player = 0;
    sim.player_controls().assign(road::ControllerKind::human);
    sim.race.player_rank = 1;
    sim.race.countdown = 0;
    sim.race.lap_limit = 4;
    sim.init_car_heights();
    sim.init_moving_objects();
    sim.init_weapons();
    sim.init_opponents();
    sim.camera.fly_in = 0;
    sim.camera.advance(sim.track, sim.field[sim.player]);
}

void fill_pool(road::RaceSimulation& sim, size_t count)
{
    sim.moving_objects.clear();
    for (size_t i = 0; i < count; ++i) {
        road::MovingObject o{};
        o.id = 0x100u + unsigned(i);
        o.distance = int(i);
        o.state = road::ShatterPending{};
        o.alive = true;
        sim.moving_objects.push_back(o);
    }
}

void test_t23_rare_items_and_pool(const wrf_host_v2& host)
{
    road::RaceSimulation sim;
    road::CourseAssets assets;
    setup_sim(host, sim, assets);

    /* single4, busy4, retry4, owner4 */
    sim.field[1].items.selector = road::WeaponSelector::quake;
    sim.field[1].items.cooldown = 0;
    require(road::dispatch_weapon(sim, 1), "single4 dispatch");
    require(sim.weapons.quake_owner == 1 && sim.weapons.quake_ticks == 120 &&
            sim.field[1].items.selector == road::WeaponSelector::none,
            "single4 quake active");

    sim.field[2].items.selector = road::WeaponSelector::quake;
    sim.field[2].items.cooldown = 0;
    require(!road::dispatch_weapon(sim, 2), "busy4 rejected while quake active");
    require(sim.field[2].items.selector == road::WeaponSelector::quake, "busy4 preserves held item 4");

    sim.field[1].items.selector = road::WeaponSelector::quake;
    require(!road::dispatch_weapon(sim, 1), "owner4 rejected while quake active");
    require(sim.field[1].items.selector == road::WeaponSelector::quake, "owner4 preserves held item 4");

    /* busy7 clears selector without affecting active quake */
    sim.field[2].items.selector = road::WeaponSelector::clear_slot;
    require(road::dispatch_weapon(sim, 2), "busy7 clears selector");
    require(sim.field[2].items.selector == road::WeaponSelector::none && sim.weapons.quake_owner == 1 &&
            sim.weapons.quake_ticks == 120 && sim.field[2].items.boost_ticks == 0 &&
            sim.field[2].items.protection_ticks == 0,
            "busy7 leaves quake and other buffs untouched");

    /* Expire quake, test retry4 airborne retention then grounded re-dispatch */
    for (int t = 0; t < 120; ++t) {
        road::step_weapons_after_move(sim);
    }
    require(sim.weapons.quake_owner == -1 && sim.weapons.quake_ticks == 0, "quake expired");
    sim.field[2].items.selector = road::WeaponSelector::quake;
    sim.field[2].height_flags = road::HeightFlag::descending; /* airborne */
    require(!road::dispatch_weapon(sim, 2) && sim.field[2].items.selector == road::WeaponSelector::quake,
            "retry4 retained while airborne");
    sim.field[2].height_flags = road::HeightFlag::none;
    require(road::dispatch_weapon(sim, 2) && sim.weapons.quake_owner == 2 &&
            sim.weapons.quake_ticks == 120 && sim.field[2].items.selector == road::WeaponSelector::none,
            "retry4 succeeds once grounded");

    /* owner4 succeeds on second dispatch after expiry */
    for (int t = 0; t < 120; ++t) {
        road::step_weapons_after_move(sim);
    }
    require(road::dispatch_weapon(sim, 1) && sim.weapons.quake_owner == 1 && sim.weapons.quake_ticks == 120,
            "owner4 second round starts after expiry");
    for (int t = 0; t < 120; ++t) {
        road::step_weapons_after_move(sim);
    }

    /* cd1, cd48, cd0 */
    sim.field[1].items.selector = road::WeaponSelector::reverse_mine;
    sim.field[1].items.cooldown = 1;
    require(!road::dispatch_weapon(sim, 1) && sim.field[1].items.selector == road::WeaponSelector::reverse_mine,
            "cd1 blocks & preserves");
    sim.field[1].items.cooldown = 48;
    require(!road::dispatch_weapon(sim, 1) && sim.field[1].items.selector == road::WeaponSelector::reverse_mine,
            "cd48 blocks & preserves");
    sim.field[1].items.cooldown = 0;
    const size_t before_objs = sim.moving_objects.size();
    require(road::dispatch_weapon(sim, 1) && sim.moving_objects.size() == before_objs + 1, "cd0 dispatches item 3");
    sim.field[1].items.selector = road::WeaponSelector::shield;
    require(road::dispatch_weapon(sim, 1) && sim.field[1].items.protection_ticks == 700, "cd0 item 5 shield 700");
    sim.field[1].items.selector = road::WeaponSelector::shield;
    require(road::dispatch_weapon(sim, 1) && sim.field[1].items.protection_ticks == 1400, "cd0 item 5 stacks");

    /* Natural AI queue: after_move sets 35-tick timer, before_move decrements and dispatches */
    setup_sim(host, sim, assets);
    sim.race.player_rank = 2;
    sim.field[1].progress = sim.field[0].progress + 200.0;
    sim.weapons.ai_event_delay = 0;
    road::step_weapons_after_move(sim);
    require(sim.weapons.ai_event_target == 1 && sim.weapons.ai_event_timer == 35,
            "natural AI queue scheduled 35-tick timer");
    for (int t = 0; t < 36; ++t) {
        road::step_weapons_before_move(sim, {});
    }
    require(sim.weapons.ai_event_target == -1 && sim.field[1].items.selector == road::WeaponSelector::none,
            "natural AI queue dispatched and cleared");

    /* 26 capacity cases on 256-entry moving_objects pool */
    /* 1) n in {252, 253, 254} x sel in {0, 1, 3} -> +1 item (9 cases) */
    const road::WeaponSelector spawn_sels[3] = {
        road::WeaponSelector::rear_mine,
        road::WeaponSelector::homing_missile,
        road::WeaponSelector::reverse_mine,
    };
    const road::MovingObjectType expected_types[3] = {
        road::MovingObjectType::sliding_hazard,
        road::MovingObjectType::homing_projectile,
        road::MovingObjectType::wave_mine,
    };
    for (size_t n : {size_t(252), size_t(253), size_t(254)}) {
        for (int s_idx = 0; s_idx < 3; ++s_idx) {
            setup_sim(host, sim, assets);
            fill_pool(sim, n);
            sim.field[1].items.selector = spawn_sels[s_idx];
            require(road::dispatch_weapon(sim, 1), "pool spawn dispatch");
            require(sim.moving_objects.size() == n + 1, "pool spawn +1 size");
            require(sim.moving_objects.back().type() == expected_types[s_idx], "pool spawn object type");
        }
    }

    /* 2) n = 254 x sel in {2, 4, 5, 7} with cooldown = 0 -> 254 unchanged, buffs applied (4 cases) */
    for (road::WeaponSelector sel : {road::WeaponSelector::turbo_boost, road::WeaponSelector::quake,
                                     road::WeaponSelector::shield, road::WeaponSelector::clear_slot}) {
        setup_sim(host, sim, assets);
        fill_pool(sim, 254);
        sim.field[1].items.selector = sel;
        require(road::dispatch_weapon(sim, 1), "254 cd=0 buff/clear dispatch");
        require(sim.moving_objects.size() == 254, "254 pool size unchanged");
        if (sel == road::WeaponSelector::turbo_boost) require(sim.field[1].items.boost_ticks == 450, "254 boost 450");
        if (sel == road::WeaponSelector::quake) require(sim.weapons.quake_owner == 1 && sim.weapons.quake_ticks == 120, "254 quake 120");
        if (sel == road::WeaponSelector::shield) require(sim.field[1].items.protection_ticks == 700, "254 shield 700");
        if (sel == road::WeaponSelector::clear_slot) require(sim.field[1].items.selector == road::WeaponSelector::none, "254 clear 7");
    }

    /* 3) n = 254 x sel in {2, 4, 5, 6, 7} with cooldown = 1 -> blocked, preserved (5 cases) */
    for (road::WeaponSelector sel : {road::WeaponSelector::turbo_boost, road::WeaponSelector::quake,
                                     road::WeaponSelector::shield, road::WeaponSelector::mine_burst,
                                     road::WeaponSelector::clear_slot}) {
        setup_sim(host, sim, assets);
        fill_pool(sim, 254);
        sim.field[1].items.selector = sel;
        sim.field[1].items.cooldown = 1;
        require(!road::dispatch_weapon(sim, 1), "254 cd=1 blocked");
        require(sim.moving_objects.size() == 254 && sim.field[1].items.selector == sel &&
                sim.field[1].items.boost_ticks == 0 && sim.field[1].items.protection_ticks == 0 &&
                sim.weapons.quake_owner == -1,
                "254 cd=1 leaves state unchanged");
    }

    /* 4) n in {247..254} x sel = 6 (launch_burst) -> adds min(7, 256 - n) items of type 3 (8 cases) */
    for (size_t n = 247; n <= 254; ++n) {
        setup_sim(host, sim, assets);
        fill_pool(sim, n);
        sim.field[1].items.selector = road::WeaponSelector::mine_burst;
        require(road::dispatch_weapon(sim, 1), "burst dispatch");
        const size_t expected_added = std::min<size_t>(7, 256 - n);
        require(sim.moving_objects.size() == n + expected_added, "burst capped at 256");
        for (size_t k = 0; k < n; ++k)
            require(sim.moving_objects[k].id == 0x100u + unsigned(k), "burst preserved original entries");
        for (size_t k = n; k < sim.moving_objects.size(); ++k)
            require(sim.moving_objects[k].type() == road::MovingObjectType::sliding_hazard, "burst added type 3");
    }

    std::printf("Part A T23 (rare items + natural AI queue + 26 pool capacity cases): PASS\n");
}

std::vector<uint8_t> crop_region(const wrf::Frame& f, int x0, int y0, int x1, int y1)
{
    std::vector<uint8_t> out;
    out.reserve(size_t((x1 - x0) * (y1 - y0)));
    for (int y = y0; y < y1; ++y)
        for (int x = x0; x < x1; ++x)
            out.push_back(f[y, x]);
    return out;
}

void test_t20_scotland_hud_and_shield(const wrf_host_v2& host, const fs::path& out_dir)
{
    road::RaceSimulation sim;
    road::CourseAssets assets;
    road::RoadRenderer renderer;
    road::RoadOverlay overlay{};

    /* 1. Countdown lamps 210 -> 140 -> 70 -> 0 */
    setup_sim(host, sim, assets);
    std::vector<std::vector<uint8_t>> lamp_crops;
    for (int cd : {209, 139, 69, 0}) {
        sim.race.countdown = cd;
        renderer.draw(sim, assets, overlay);
        lamp_crops.push_back(crop_region(renderer.frame, 96, 84, 224, 116));
    }
    for (size_t i = 0; i + 1 < lamp_crops.size(); ++i) {
        require(lamp_crops[i] != lamp_crops[i + 1], "countdown lamp phase visuals must change");
    }

    /* 2. Pickup & use HUD icon + boost speedometer */
    setup_sim(host, sim, assets);
    require(sim.weapons.hud_icon == 8, "initial HUD icon is X (8)");
    sim.player_controls().set_buttons(road::kAccelerate);
    for (int t = 0; t < 260; ++t) sim.step();
    const uint32_t normal_speed = sim.field[0].speed;
    require(road::try_pickup_bonus(sim, 0, 1), "player pickup");
    const int picked = static_cast<int>(sim.field[0].items.selector);
    road::step_weapons_after_move(sim);
    require(sim.weapons.hud_icon == 9 + picked, "HUD icon reflects picked selector");

    sim.field[0].items.selector = road::WeaponSelector::turbo_boost; /* boost */
    sim.player_controls().set_buttons(road::kAccelerate | road::kFire);
    sim.step();
    require(sim.field[0].items.boost_ticks > 0 && sim.field[0].items.selector == road::WeaponSelector::none, "boost consumed");
    sim.player_controls().set_buttons(road::kAccelerate);
    for (int t = 0; t < 40; ++t) sim.step();
    require(sim.field[0].speed > normal_speed, "boost increases speed above normal top speed");
    renderer.draw(sim, assets, overlay);
    save_rgb_png(out_dir / "hud-boost.png", renderer.frame.pixels().data(), &assets.palette[0].r);

    /* 3. Shield white flash alternating ticks (index 127 in car box [95..225, 120..195]) */
    sim.field[0].items.selector = road::WeaponSelector::shield;
    sim.player_controls().set_buttons(road::kAccelerate | road::kFire);
    sim.step();
    require(sim.field[0].items.protection_ticks > 0, "shield activated");
    sim.player_controls().set_buttons(road::kAccelerate);

    sim.race.ticks = 10; /* even -> white flash (127) */
    renderer.draw(sim, assets, overlay);
    save_rgb_png(out_dir / "hud-shield-white.png", renderer.frame.pixels().data(), &assets.palette[0].r);
    auto even_car = crop_region(renderer.frame, 95, 120, 225, 195);
    const size_t white_even = size_t(std::count(even_car.begin(), even_car.end(), uint8_t(127)));

    sim.race.ticks = 11; /* odd -> normal colors */
    renderer.draw(sim, assets, overlay);
    save_rgb_png(out_dir / "hud-shield-normal.png", renderer.frame.pixels().data(), &assets.palette[0].r);
    auto odd_car = crop_region(renderer.frame, 95, 120, 225, 195);
    const size_t white_odd = size_t(std::count(odd_car.begin(), odd_car.end(), uint8_t(127)));
    require(white_even >= white_odd + 200, "even tick must flash car white with palette 127");

    /* 4. Lap HUD clamping (lap=5 on limit=4) + finish banners */
    sim.field[0].timing.lap = 5;
    sim.race.lap_limit = 4;
    renderer.draw(sim, assets, overlay);
    for (auto status : {road::RaceFinish::completed, road::RaceFinish::lost}) {
        sim.race.finish = status;
        sim.field[0].timing.finish_rank = status == road::RaceFinish::completed ? 0 : -1;
        renderer.draw(sim, assets, overlay);
    }

    std::printf("Part B T20 (countdown lamps, HUD icon, boost speed, shield white=%zu vs normal=%zu): PASS\n",
                white_even, white_odd);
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

    HostCtx ctx{install_dir};
    wrf_host_v2 host{WRF_SCENE_ABI_V3, sizeof(wrf_host_v2), &ctx,
                     read_res, present_res, poll_res, submit_res, write_res, track_res, engine_res, effect_res};
    test_t23_rare_items_and_pool(host);
    test_t20_scotland_hud_and_shield(host, out_dir);
    std::printf("ALL HEADLESS HUD & AI RARE TESTS PASSED\n");
    return 0;
}
