#include "module_abi.h"
#include "road.h"
#include "road_collision.h"
#include "road_course_config.h"
#include "road_input.h"
#include "road_render.h"
#include "road_sim_physics.h"
#include "track_files.h"
#include "road_weapons.h"
#include "scene_ids.h"
#include <png.h>
#include <algorithm>
#include <array>
#include <cmath>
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
    std::vector<uint32_t> effects;
    std::vector<wrf_key_event> keys;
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

int32_t present_nop(void*, const uint8_t*, const uint8_t*) { return 0; }
int32_t poll_nop(void* ctx, wrf_key_event* ev)
{
    auto& q = static_cast<HostCtx*>(ctx)->keys;
    if (!q.empty()) {
        *ev = q.front();
        q.erase(q.begin());
        return 0;
    }
    *ev = {WRF_KEY_NONE, 0};
    return 0;
}
int32_t pcm_nop(void*, uint32_t, const uint8_t*, uint32_t) { return 0; }
int32_t write_nop(void*, const char*, const uint8_t*, uint32_t) { return 0; }
int32_t track_nop(void*, uint32_t, uint32_t) { return 0; }
int32_t engine_nop(void*, uint32_t, uint32_t) { return 0; }
int32_t record_effect(void* ctx, uint32_t mod_instrument)
{
    static_cast<HostCtx*>(ctx)->effects.push_back(mod_instrument);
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

    void setup(const wrf_host_v2& host)
    {
        const auto* cfg = road::find_course_config(WRF_COURSE_SCOTLAND);
        require(cfg != nullptr, "Scotland config missing");
        sim = road::RaceSimulation{};
        sim.track = road::load_track(wrf::Host(host), *cfg);
        assets = road::load_assets(wrf::Host(host), *cfg, sim.track);
        sim.player = 0;
        sim.player_controls().assign(road::ControllerKind::human);
        sim.race.countdown = 0;
        sim.race.lap_limit = 4;
        for (int i = 0; i < road::cars; ++i) {
            auto& c = sim.field[i];
            c.id = i;
            c.steering_limit = road::car_tuning(i).turn / 65536.;
            c.alternate_color = (i == 0);
            c.progress = 5000.0 + i * 300.0;
            c.lateral = 0.0;
            c.speed = 0x30000u;
        }
        sim.init_car_heights();
        sim.init_moving_objects();
        sim.init_weapons();
        sim.init_opponents();
        sim.weapons.ai_event_delay = 100000;
        sim.camera.fly_in = 0;
    }
};
}  // namespace

int main(int argc, char** argv)
{
    HostCtx hctx{argc >= 2 ? fs::path(argv[1]) : fs::path("build/native-game"), {}, {}};
    wrf_host_v2 host{WRF_SCENE_ABI_V3, sizeof(wrf_host_v2), &hctx,
                     read_res, present_nop, poll_nop, pcm_nop, write_nop, track_nop, engine_nop, record_effect};
    const fs::path out_dir = argc >= 3
                                 ? fs::path(argv[2])
                                 : fs::path("build/native-tests/combat-camera-feedback");
    fs::create_directories(out_dir);

    // Case 1: Fixed-pool multi-pair CarImpact & 3D perspective-projected rival collision sparks
    {
        Env env;
        env.setup(host);
        env.sim.track.obstacles.assign(env.sim.track.groups.size(), {});
        // Player at 1800 watching two separate AI pairs collide ahead simultaneously!
        env.sim.field[0].progress = 1800.0;
        env.sim.field[0].lateral = 0.0;
        env.sim.field[0].speed = 0x30000u;

        // Rival Pair A: AI 1 rear-ends AI 2 on left lane (+100 ahead of player, gap crosses 21.5 -> 18.0 across kCarLength=20)
        env.sim.field[1].progress = 1878.5;
        env.sim.field[1].lateral = -110.0;
        env.sim.field[1].speed = 0x58000u;
        env.sim.field[2].progress = 1900.0;
        env.sim.field[2].lateral = -110.0;
        env.sim.field[2].speed = 0x20000u;

        // Rival Pair B: AI 3 rear-ends AI 4 on right lane (+140 ahead of player, gap crosses 21.5 -> 18.0 across kCarLength=20)
        env.sim.field[3].progress = 1918.5;
        env.sim.field[3].lateral = 110.0;
        env.sim.field[3].speed = 0x58000u;
        env.sim.field[4].progress = 1940.0;
        env.sim.field[4].lateral = 110.0;
        env.sim.field[4].speed = 0x20000u;

        env.sim.race.ticks = 120; // past starting lamps overlay so 3D combat feedback is unobstructed
        env.sim.init_car_heights();
        env.sim.camera.advance(env.sim.track, env.sim.field[0]);
        env.sim.events.clear();
        env.sim.player_controls().set_buttons(road::kAccelerate);
        env.sim.step();

        int active_impacts = 0;
        int impact_events = 0;
        for (const auto& imp : env.sim.car_impacts) {
            if (imp.active && imp.visible) ++active_impacts;
        }
        for (const auto& ev : env.sim.events) {
            if (ev.kind == road::RaceEventKind::car_impact) ++impact_events;
        }
        require(active_impacts == 2 && impact_events == 2,
                "two simultaneous AI-vs-AI collisions must activate 2 CarImpact slots and 2 car_impact events");
        require(!road::RoadRumble{}.strength(env.sim), "nearby AI collisions must not shake the player's pad");

        // Verify 3D projected rival sparks visibly alter rendered 320x200 pixels
        env.renderer.draw(env.sim, env.assets, env.overlay);
        const auto with_sparks = env.renderer.frame;
        save_rgb_png(out_dir / "scotland_multi_rival_impacts.png",
                     with_sparks.pixels().data(), &env.assets.palette[0].r);

        auto saved_pool = env.sim.car_impacts;
        for (auto& imp : env.sim.car_impacts) imp.visible = false;
        env.renderer.draw(env.sim, env.assets, env.overlay);
        const auto without_sparks = env.renderer.frame;
        env.sim.car_impacts = saved_pool;

        size_t spark_pixels = 0;
        for (size_t px = 0; px < with_sparks.pixels().size(); ++px) {
            if (with_sparks.pixels()[px] != without_sparks.pixels()[px]) ++spark_pixels;
        }
        require(spark_pixels >= 20,
                "3D projected AI-vs-AI CarImpact sparks must render visible pixels on 320x200 frame");

        // Verify impacts expire cleanly after 16 ticks (4 frames x 4 ticks)
        for (int i = 1; i <= 4; ++i) {
            env.sim.field[i].progress = 5000.0 + i * 400.0; // separate cars so no re-trigger
        }
        for (int t = 0; t < 16; ++t) env.sim.step();
        int still_active = 0;
        for (const auto& imp : env.sim.car_impacts) {
            if (imp.active) ++still_active;
        }
        require(still_active == 0, "CarImpact slots must expire after 16 ticks");
        std::printf("PASS Case 1 (Multi-pair CarImpact pool, 3D spark rendering [%zu px] & 16t expiry): passed.\n",
                    spark_pixels);
    }

    // The player has already braked from 0x60000 to 0x30000 before contact.
    {
        Env env;
        env.setup(host);
        auto& sim = env.sim;
        sim.track.obstacles.assign(sim.track.groups.size(), {});
        sim.moving_objects.clear();
        auto& player = sim.field[0];
        auto& ai = sim.field[1];
        enum class Hit { rear, side, front };
        const auto collide = [&](Hit hit, bool ai_shield, bool player_shield, unsigned expected_speed) {
            player.contact = {};
            player.progress = 1900;
            player.lateral = 0;
            player.speed = 0x30000;
            player.items.protection_ticks = player_shield ? 10 : 0;
            ai.progress = hit == Hit::side ? 1900 : hit == Hit::front ? 1921 : 1879;
            ai.lateral = hit == Hit::side ? 83 : 0;
            ai.speed = hit == Hit::front ? 0 : 0x50000;
            ai.items.protection_ticks = ai_shield ? 10 : 0;
            sim.init_car_heights();
            sim.events.clear();
            std::array<road::Position, road::cars> previous{};
            for (int i = 0; i < road::cars; ++i)
                previous[i] = {sim.field[i].lateral, sim.field[i].progress};
            player.progress += 3;
            ai.progress += ai.speed / 65536.;
            if (hit == Hit::side) ai.lateral -= 2;
            const auto pairs = road::resolve_collisions(sim, previous, {0x60000, ai.speed});
            require(pairs.count == 1 && player.speed == expected_speed, "unexpected AI collision outcome");
            const auto strength = road::RoadRumble{}.strength(sim);
            std::printf("Car collision: speed 196608 -> %u, rumble=%u\n", player.speed, strength);
            return strength;
        };
        require(!collide(Hit::rear, false, false, 0x38000), "helpful rear push must not rumble even while braking");
        require(!collide(Hit::rear, false, true, 0x30000), "protected player takes no penalty");
        const auto hard_hit = collide(Hit::rear, true, false, 0x18000);
        const auto side_hit = collide(Hit::side, false, false, 0x2a000);
        require(side_hit == 36 && hard_hit == 57, "partial collisions must rumble in proportion to speed lost");
        require(collide(Hit::front, false, false, 0) == 100, "hitting a stationary car must give full rumble");
        sim.track.setup.rumble_disabled = 1;
        require(!road::RoadRumble{}.strength(sim), "disabled rumble suppresses a damaging impact");
        sim.track.setup.rumble_disabled = 0;
        sim.demo_mode = true;
        require(!road::RoadRumble{}.strength(sim), "no rumble in attract mode");
    }

    // Case 2: Camera hearing window (including lap-seam wraparound) + bomb_explode & rival moving_contact events
    {
        Env env;
        env.setup(host);
        const double len = double(env.sim.track.length());
        env.sim.field[0].progress = len - 40.0;
        require(env.sim.is_within_camera_hearing(80.0),
                "seam wraparound (+120 ahead across finish line) must be within camera hearing");
        require(env.sim.is_within_camera_hearing(len - 200.0),
                "-160 behind camera must be within [-192, +1024] hearing range");
        require(!env.sim.is_within_camera_hearing(len - 350.0),
                "-310 behind camera must be outside hearing range");
        require(!env.sim.is_within_camera_hearing(2000.0),
                "+2040 ahead of camera must be outside hearing range");

        // AI 1 fires homing missile at AI 2 ahead of camera on Scotland's start straight -> emits weapon_use, moving_contact, and bomb_explode
        env.sim.track.obstacles.assign(env.sim.track.groups.size(), {});
        env.sim.field[0].progress = 300.0;
        env.sim.field[0].lateral = -35.0;
        env.sim.field[0].speed = 0x34000u;
        env.sim.field[1].progress = 380.0;
        env.sim.field[1].lateral = 0.0;
        env.sim.field[1].speed = 0x34000u;
        env.sim.field[1].items.selector = road::WeaponSelector::homing_missile;
        env.sim.field[1].items.cooldown = 0;
        env.sim.field[2].progress = 480.0;
        env.sim.field[2].lateral = 0.0;
        env.sim.field[2].speed = 0x2e000u;
        // Also AI 3 & AI 4 battling ahead (+420..+442, >150 ahead of AI 2 so AI 2 doesn't pull out to overtake)
        env.sim.field[3].progress = 720.0;
        env.sim.field[3].lateral = -110.0;
        env.sim.field[3].speed = 0x52000u;
        env.sim.field[4].progress = 741.5;
        env.sim.field[4].lateral = -110.0;
        env.sim.field[4].speed = 0x22000u;
        env.sim.race.ticks = 120; // past starting lamps overlay so 3D combat feedback is unobstructed
        env.sim.init_car_heights();
        env.sim.camera.advance(env.sim.track, env.sim.field[0]);

        bool saw_ai_weapon_use = false, saw_rival_moving_hit = false, saw_bomb_explode = false, saved_combo = false;
        for (int t = 1; t <= 70; ++t) {
            env.sim.events.clear();
            env.sim.player_controls().set_buttons(road::kAccelerate);
            env.sim.step();
            for (const auto& ev : env.sim.events) {
                if (ev.kind == road::RaceEventKind::weapon_use && ev.attacker == 1)
                    saw_ai_weapon_use = true;
                if (ev.kind == road::RaceEventKind::moving_contact && ev.victim == 2)
                    saw_rival_moving_hit = true;
                if (ev.kind == road::RaceEventKind::bomb_explode && ev.attacker == 1)
                    saw_bomb_explode = true;
            }
            if (saw_bomb_explode && !saved_combo) {
                env.renderer.draw(env.sim, env.assets, env.overlay);
                save_rgb_png(out_dir / "scotland_camera_combat_explosion.png",
                             env.renderer.frame.pixels().data(), &env.assets.palette[0].r);
                saved_combo = true;
            }
        }
        require(saw_ai_weapon_use && saw_rival_moving_hit && saw_bomb_explode && saved_combo,
                "AI-vs-AI missile battle must emit weapon_use=" + std::to_string(saw_ai_weapon_use) +
                " moving_contact=" + std::to_string(saw_rival_moving_hit) +
                " bomb_explode=" + std::to_string(saw_bomb_explode));
        std::printf("PASS Case 2 (Seam-aware camera range + AI weapon_use/moving_contact/bomb_explode events): passed.\n");
    }

    // Case 3: End-to-end wrf_get_scene() audio filtering: audible near-camera AI pack vs silent far-away AI pack
    {
        const wrf_scene_v3* scene = wrf_get_scene();
        require(scene != nullptr, "wrf_get_scene");

        wrf_state_v2 st{};
        st.course = WRF_COURSE_SCOTLAND;
        st.lap_limit = 4;
        st.driver_name[0] = 'a'; st.driver_name[1] = 'r'; st.driver_name[2] = 'm';
        st.grid_ready = 1;
        for (uint32_t i = 0; i < 8; ++i) {
            st.grid[i] = {i, uint8_t(i == 7 ? 1 : 0), uint8_t(i == 7 ? 1 : 0)};
        }

        void* inst = nullptr;
        hctx.effects.clear();
        require(scene->enter(&host, &st, WRF_SCENE_ROAD, &inst) == 0, "enter Scotland");
        wrf_result_v2 res{};
        // Follow AI pack past row-10 bonus boxes (t=420..880, no player fire) so near-camera AI combat is audible,
        // then release throttle at t=880 so by t>1450 the AI pack is >1024 ahead and completely silent!
        int early_combat_sfx = 0;
        int far_away_sfx = 0;
        for (int t = 0; t < 1850; ++t) {
            if (t == 420) hctx.keys.push_back({WRF_KEY_UP, 1});
            if (t == 880) hctx.keys.push_back({WRF_KEY_UP, 0});
            hctx.effects.clear();
            require(scene->update(inst, &host, &st, &res) == 0, "scene update");
            for (uint32_t sfx : hctx.effects) {
                if (sfx == 1 || sfx == 30 || sfx == 31 || sfx == WRF_ROAD_AI_WEAPON)
                    continue; // ignore startup & countdown beeps & director warn chime
                if (t < 1050)
                    ++early_combat_sfx;
                else if (t > 1450)
                    ++far_away_sfx;
            }
        }
        scene->leave(inst, &host, &st);
        require(early_combat_sfx > 0,
                "near-camera AI pack combat/collisions must produce audible SFX while player follows pack");
        require(far_away_sfx == 0,
                "far-away AI pack (>1024 ahead of parked player) must produce 0 combat/crash SFX, got " +
                std::to_string(far_away_sfx));
        std::printf("PASS Case 3 (wrf_get_scene live audio gate: near_sfx=%d, far_offscreen_sfx=%d): passed.\n",
                    early_combat_sfx, far_away_sfx);
    }

    std::printf("ALL 3 CAMERA-AWARE COMBAT FEEDBACK SUITES PASSED!\n");
    return 0;
}
