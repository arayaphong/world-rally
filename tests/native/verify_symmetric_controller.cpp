#include "module_abi.h"
#include "road.h"
#include "road_ai.h"
#include "road_controller.h"
#include "road_input.h"
#include "road_course_config.h"
#include "road_render.h"
#include "road_sim_physics.h"
#include "road_weapons.h"
#include <png.h>
#include <algorithm>
#include <array>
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

void require(bool cond, const std::string& msg)
{
    if (!cond) {
        std::fprintf(stderr, "ASSERT FAILED: %s\n", msg.c_str());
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

struct Env {
    road::RaceSimulation sim;
    road::CourseAssets assets;
    road::RoadRenderer renderer;
    road::RoadOverlay overlay;

    void setup(const wrf_host_v2& host, uint32_t course_id = WRF_COURSE_SCOTLAND)
    {
        const auto* cfg = road::find_course_config(course_id);
        require(cfg != nullptr, "course config missing");
        sim = road::RaceSimulation{};
        sim.track.load(host, *cfg);
        assets.load(host, *cfg, sim.track);
        sim.player = 0;
        sim.player_controls().assign(road::ControllerKind::human);
        sim.race.countdown = 0;
        sim.race.lap_limit = 4;
        for (int i = 0; i < road::cars; ++i) {
            auto& c = sim.field[i];
            c.id = i;
            c.steering_limit = road::car_tuning(i).turn / 65536.;
            c.alternate_color = (i == 0);
            c.progress = 1000.0 + (road::cars - 1 - i) * 120.0;
            c.lateral = 0.0;
            c.speed = 0x30000u;
        }
        sim.init_car_heights();
        sim.init_moving_objects();
        sim.init_weapons();
        sim.init_opponents();
        sim.weapons.ai_event_delay = 100000;
        sim.camera.fly_in = 0;
        sim.camera.advance(sim.track, sim.field[0]);
    }
};
}  // namespace

int main(int argc, char** argv)
{
    HostCtx hctx{argc >= 2 ? fs::path(argv[1]) : fs::path("build/native-game")};
    wrf_host_v2 host{};
    host.abi_version = WRF_SCENE_ABI_V3;
    host.struct_size = sizeof(wrf_host_v2);
    host.context = &hctx;
    host.read_resource = read_res;
    const fs::path out_dir = argc >= 3
                                 ? fs::path(argv[2])
                                 : fs::path("build/native-tests/combat-symmetric-controller");
    fs::create_directories(out_dir);

    // Only continuous controls cross scene boundaries. A host without the
    // extension starts empty and continues to deliver ordinary key events.
    {
        wrf_host_with_keys extended{};
        extended.base.struct_size = sizeof(extended);
        const road::RoadKeyboard::Bindings bindings{
            WRF_KEY_C, WRF_KEY_DOWN, WRF_KEY_LEFT, WRF_KEY_RIGHT, WRF_KEY_ENTER, WRF_KEY_RSHIFT
        };
        for (auto key : bindings) extended.held[key] = 1;
        road::RoadKeyboard keyboard;
        keyboard.restore(extended.base, bindings);
        require(keyboard.buttons(bindings) ==
                    (3u | road::kAccelerate | road::kBrake | road::kLeft | road::kRight),
                "restore remapped driving keys without inheriting jump or fire");
        require(!keyboard.apply({WRF_KEY_C, 1}), "repeated press is not an edge");
        require(!keyboard.apply({WRF_KEY_C, 0}) && keyboard.apply({WRF_KEY_C, 1}),
                "press after release must be a new edge");
        keyboard.restore(host, bindings);
        require(keyboard.buttons(bindings) == 3u && keyboard.apply({WRF_KEY_ENTER, 1}) &&
                (keyboard.buttons(bindings) & road::kJump), "event-only host fallback");
    }

    // AI weapon warnings must never take over a human driver's item slot.
    {
        Env env;
        env.setup(host);
        auto& sim = env.sim;
        auto& ahead = sim.field[1];
        ahead.progress = sim.field[0].progress + 200;
        sim.race.player_rank = 2;
        sim.weapons.ai_event_delay = 0;
        road::step_weapons_after_move(sim);
        require(sim.weapons.ai_event_target == 1, "AI was selected before controller switch");
        ahead.controls.assign(road::ControllerKind::human);
        ahead.controls.set_buttons(road::kLeft);
        ahead.items.selector = road::WeaponSelector::shield;
        sim.init_opponents();
        for (int tick = 0; tick < 36; ++tick)
            road::step_weapons_before_move(sim, road::sample_fire_requests(sim));
        require(sim.weapons.ai_event_target == -1 && ahead.items.selector == road::WeaponSelector::shield,
                "switching to human cancels a queued AI weapon");
        sim.weapons.ai_event_delay = 0;
        road::step_weapons_after_move(sim);
        require(sim.weapons.ai_event_target == -1, "human ahead must not receive an AI weapon warning");
        ahead.controls.assign(road::ControllerKind::ai);
        ahead.controls.set_buttons(road::kBrake);
        sim.init_opponents();
        require(!ahead.controls.buttons() && (road::sample_driver_command(sim, 1).buttons & road::kAccelerate),
                "AI takeover clears held buttons and ignores human input");
    }

    // Case 1: Multi-human ControllerKind::human separation (2 independent human drivers + 6 AI drivers)
    {
        Env env;
        env.setup(host);
        env.sim.field[0].progress = 1000.0;
        env.sim.field[1].progress = 1300.0;
        for (int i = 2; i < road::cars; ++i)
            env.sim.field[i].progress = 3000.0 + i * 200.0;
        env.sim.player_controls().set_buttons(road::kAccelerate | road::kLeft);
        env.sim.field[1].controls.assign(road::ControllerKind::human);
        env.sim.field[1].controls.set_buttons(road::kAccelerate | road::kRight | road::kFire);
        env.sim.init_opponents();
        require(env.sim.field[0].ai_base_pace == 0 && env.sim.field[1].ai_base_pace == 0,
                "both human cars must have zero AI pace");
        require(env.sim.field[2].ai_base_pace > 0, "remaining cars stay AI-paced");

        env.sim.field[1].items.selector = road::WeaponSelector::rear_mine;
        for (int t = 0; t < 15; ++t) {
            env.sim.player_controls().set_buttons(road::kAccelerate | road::kLeft);
            env.sim.field[1].controls.set_buttons(road::kAccelerate | road::kRight | (t == 0 ? road::kFire : 0u));
            env.sim.step();
        }
        require(env.sim.field[0].lateral < -5.0 && env.sim.field[1].lateral > 5.0,
                "human car 0 and human car 1 must steer in opposite directions independently");
        bool saw_p2_mine = false;
        for (const auto& m : env.sim.moving_objects) {
            if (m.owner_car == 1 && m.type() == road::MovingObjectType::sliding_hazard)
                saw_p2_mine = true;
        }
        require(saw_p2_mine && env.sim.field[1].items.selector == road::WeaponSelector::none,
                "human car 1 must dispatch its own weapon via its controller");
        std::printf("PASS Case 1 (Multi-human ControllerKind separation & independent weapon fire): passed.\n");
    }

    // Case 2: Symmetric AI bonus box pickup & autonomous AI-vs-AI combat (homing strike, rear trap, mine jump)
    {
        Env env;
        env.setup(host);
        // Put AI 1 approaching Scotland's first bonus box at row 10 (d=640, lateral ~ -150)
        for (int i = 0; i < road::cars; ++i) {
            env.sim.field[i].progress = 4000.0 + i * 250.0;
            env.sim.field[i].lateral = 0.0;
        }
        env.sim.field[0].progress = 510.0; // Player observing behind AI 1 & AI 2
        env.sim.field[0].lateral = -60.0;
        env.sim.field[0].speed = 0x38000u;
        env.sim.field[1].progress = 595.0; // AI 1 approaching row 10 bonus box (-150)
        env.sim.field[1].lateral = -110.0;
        env.sim.field[1].speed = 0x38000u;
        env.sim.field[2].progress = 740.0; // AI 2 leading ahead of AI 1
        env.sim.field[2].lateral = -80.0;
        env.sim.field[2].speed = 0x30000u;
        env.sim.init_car_heights();

        bool ai_picked_box = false;
        bool false_player_pickup_ev = false;
        for (int t = 0; t < 25; ++t) {
            env.sim.player_controls().set_buttons(0); // keep player behind box
            env.sim.events.clear();
            env.sim.step();
            for (const auto& ev : env.sim.events) {
                if (ev.kind == road::RaceEventKind::weapon_pickup)
                    false_player_pickup_ev = true;
            }
            if (env.sim.field[1].items.selector != road::WeaponSelector::none) {
                ai_picked_box = true;
                break;
            }
        }
        require(ai_picked_box && !false_player_pickup_ev,
                "AI 1 must seek & pick up Scotland row 10 bonus box without firing player HUD pickup event");

        // Now give AI 1 a homing missile ready to fire at AI 2 ahead, while Player 0 watches from behind!
        env.sim.field[0].progress = 1710.0;
        env.sim.field[0].lateral = 0.0;
        env.sim.field[0].speed = 0x34000u;
        env.sim.field[1].progress = 1800.0;
        env.sim.field[1].lateral = 0.0;
        env.sim.field[1].speed = 0x34000u;
        env.sim.field[1].items.selector = road::WeaponSelector::homing_missile;
        env.sim.field[1].items.cooldown = 0;
        env.sim.field[2].progress = 1940.0;
        env.sim.field[2].lateral = 0.0;
        env.sim.field[2].speed = 0x2e000u;
        env.sim.init_car_heights();

        bool ai_fired_homing = false, ai2_hit_by_ai1 = false, shot_saved = false;
        for (int t = 1; t <= 65; ++t) {
            env.sim.player_controls().set_buttons(road::kAccelerate);
            env.sim.step();
            for (const auto& m : env.sim.moving_objects) {
                if (const auto* hom = std::get_if<road::HomingProjectile>(&m.state)) {
                    if (m.owner_car == 1 && hom->target_car == 2)
                        ai_fired_homing = true;
                }
            }
            if (ai_fired_homing && !shot_saved && t >= 7) {
                env.renderer.draw(env.sim, env.assets, env.overlay);
                save_rgb_png(out_dir / "scotland_ai_vs_ai_homing.png",
                             env.renderer.frame.data(), env.assets.palette.data());
                shot_saved = true;
            }
            if (env.sim.field[2].recovering() && env.sim.field[2].items.last_attacker == 1) {
                ai2_hit_by_ai1 = true;
            }
        }
        require(ai_fired_homing && ai2_hit_by_ai1 && shot_saved &&
                env.sim.field[1].items.hits_dealt >= 1,
                "AI 1 must autonomously fire homing missile at AI 2 and score AI-vs-AI hit credit");

        // Also verify AI ahead autonomously drops rear_mine against trailing AI, and trailing AI jumps hazard
        Env trap;
        trap.setup(host);
        trap.sim.field[3].progress = 2400.0;
        trap.sim.field[3].lateral = 40.0;
        trap.sim.field[3].items.selector = road::WeaponSelector::rear_mine;
        trap.sim.field[3].items.cooldown = 0;
        trap.sim.field[4].progress = 2300.0; // AI 4 trailing 100 behind AI 3 (no player nearby!)
        trap.sim.field[4].lateral = 40.0;
        trap.sim.step();
        bool ai3_dropped_mine = false;
        for (const auto& m : trap.sim.moving_objects) {
            if (m.owner_car == 3 && m.type() == road::MovingObjectType::sliding_hazard)
                ai3_dropped_mine = true;
        }
        require(ai3_dropped_mine, "AI 3 must autonomously drop rear_mine when trailed by AI 4");
        require(trap.sim.field[4].airborne(),
                "trailing AI 4 must jump in the same tick that AI 3 drops a mine");
        std::printf("PASS Case 2 (AI bonus pickup, AI-vs-AI homing strike, AI rear trap & hazard jump): passed.\n");
    }

    // Case 3: Symmetric track bump launch, AI obstacle avoidance, and 16-tick stuck wall recovery
    {
        // 3A: AI car hitting Scotland row 12 bump (d=768, lat=475) launches into air
        Env bump_env;
        bump_env.setup(host);
        bump_env.sim.field[1].progress = 768.0;
        bump_env.sim.field[1].lateral = 475.0;
        bump_env.sim.field[1].speed = 0x30000u;
        bump_env.sim.init_car_heights();
        bump_env.sim.step();
        require(road::has_any_flag(bump_env.sim.field[1].pending_launch, road::HeightFlag::launch),
                "AI car hitting track bump at >=0x28000 must queue HeightFlag::launch");
        bump_env.sim.step();
        require(bump_env.sim.field[1].airborne(), "AI car must become airborne on next tick after bump");

        // Capture player watching AI 1 airborne from bump + AI pack racing
        bump_env.sim.field[0].progress = 690.0;
        bump_env.sim.field[0].lateral = 360.0;
        bump_env.sim.camera.advance(bump_env.sim.track, bump_env.sim.field[0]);
        for (int t = 0; t < 10; ++t) bump_env.sim.step();
        bump_env.renderer.draw(bump_env.sim, bump_env.assets, bump_env.overlay);
        save_rgb_png(out_dir / "scotland_ai_bump_launch.png",
                     bump_env.renderer.frame.data(), bump_env.assets.palette.data());

        // 3B: AI lookahead obstacle avoidance vs wide wall 16-tick stuck recovery
        Env avoid_env;
        avoid_env.setup(host);
        const unsigned grp_narrow = unsigned(avoid_env.sim.track.obstacles.size());
        avoid_env.sim.track.groups.emplace_back();
        avoid_env.sim.track.decks.emplace_back();
        avoid_env.sim.track.obstacles.push_back({
            {501u, -30, -120, 30, 120, 20, 36, road::ObjectKind::solid},
        });
        avoid_env.sim.track.rows[32].group = grp_narrow;
        avoid_env.sim.field[1].progress = 30.0 * 64.0 + 32.0; // ~116 units before obstacle
        avoid_env.sim.field[1].lateral = 10.0;
        avoid_env.sim.field[1].speed = 0x40000u;
        avoid_env.sim.init_car_heights();
        const double dodge_step = road::sample_lateral_step(avoid_env.sim, 1, 0x50000u);
        require(dodge_step > 1.0,
                "AI controller must steer right around centered solid obstacle ahead");

        // Wide unavoidable wall -> AI stops against wall (no ghosting) and recovers after 16 ticks
        Env wall_env;
        wall_env.setup(host);
        const unsigned grp_wall = unsigned(wall_env.sim.track.obstacles.size());
        wall_env.sim.track.groups.emplace_back();
        wall_env.sim.track.decks.emplace_back();
        wall_env.sim.track.obstacles.push_back({
            {502u, -700, -120, 700, 120, 24, 40, road::ObjectKind::wall},
        });
        wall_env.sim.track.rows[40].group = grp_wall;
        const double wall_front = 40.0 * 64.0 + 24.0;
        wall_env.sim.field[1].progress = wall_front - 21.0;
        wall_env.sim.field[1].lateral = 0.0;
        wall_env.sim.field[1].speed = 0x40000u;
        wall_env.sim.init_car_heights();
        bool ai_recovered = false;
        for (int t = 1; t <= 22; ++t) {
            wall_env.sim.step();
            if (!wall_env.sim.field[1].recovering()) {
                require(wall_env.sim.field[1].progress <= wall_front - 19.0,
                        "AI car must not ghost through solid wall");
            } else {
                ai_recovered = true;
                break;
            }
        }
        require(ai_recovered, "AI car blocked against wall for 16 ticks must enter HeightFlag::recover");
        std::printf("PASS Case 3 (AI bump launch, AI obstacle avoidance & 16-tick wall recovery): passed.\n");
    }

    // Case 4: Symmetric reverse_ticks debuff inverts AI steering
    {
        Env normal_ai, cursed_ai;
        normal_ai.setup(host);
        cursed_ai.setup(host);
        for (Env* e : {&normal_ai, &cursed_ai}) {
            e->sim.track.obstacles.assign(e->sim.track.groups.size(), {});
            e->sim.track.rows[20].recovery_lateral = 180;
            e->sim.track.rows[21].recovery_lateral = 180;
            e->sim.field[1].progress = 20.0 * 64.0 + 8.0;
            e->sim.field[1].lateral = 0.0;
            e->sim.field[1].speed = 0x48000u;
            e->sim.init_car_heights();
        }
        cursed_ai.sim.field[1].items.reverse_ticks = 60;
        for (int t = 0; t < 8; ++t) {
            normal_ai.sim.step();
            cursed_ai.sim.step();
        }
        require(normal_ai.sim.field[1].lateral > 20.0 && cursed_ai.sim.field[1].lateral < -20.0,
                "reverse_ticks > 0 must invert AI lateral steering opposite to target racing line");
        std::printf("PASS Case 4 (Symmetric reverse_ticks debuff inverts AI lateral steering): passed.\n");
    }

    std::printf("ALL 4 SYMMETRIC RULES & CONTROLLER PATTERN SUITES PASSED!\n");
    return 0;
}
