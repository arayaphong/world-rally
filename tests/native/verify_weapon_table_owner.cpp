#include "module_abi.h"
#include "road.h"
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

    void setup(const wrf_host_v2& host, double progress = 1000.0, double lateral = 0.0, uint32_t speed = 0x30000u)
    {
        const auto* cfg = road::find_course_config(WRF_COURSE_SCOTLAND);
        require(cfg != nullptr, "Scotland config missing");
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
            if (i == 0) {
                c.progress = progress;
                c.lateral = lateral;
                c.speed = speed;
            } else {
                c.progress = std::fmod(progress + 5000.0 + i * 200.0, double(sim.track.length()));
                c.lateral = 0.0;
                c.speed = 0;
            }
        }
        sim.init_car_heights();
        sim.init_moving_objects();
        sim.init_weapons();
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
                                 : fs::path("build/native-tests/combat-weapon-table-owner");
    fs::create_directories(out_dir);

    // 1. Verify WeaponSpec and WeaponHazardSpec data tables
    {
        require(road::find_weapon_spec(road::WeaponSelector::none) == nullptr, "none has no WeaponSpec");
        for (int s = 0; s <= 7; ++s) {
            const auto sel = static_cast<road::WeaponSelector>(s);
            const road::WeaponSpec* spec = road::find_weapon_spec(sel);
            require(spec != nullptr, "missing WeaponSpec for selector " + std::to_string(s));
            require(spec->selector == sel, "WeaponSpec selector mismatch");
            require(spec->hud_icon == 9 + s, "WeaponSpec HUD icon mismatch");
        }
        require(road::find_weapon_spec(road::WeaponSelector::turbo_boost)->skip_at_rank_two,
                "turbo_boost must skip at rank 2");
        require(road::find_weapon_spec(road::WeaponSelector::quake)->require_grounded,
                "quake must require grounded car");
        require(road::find_weapon_spec(road::WeaponSelector::mine_burst)->max_race_uses == 4,
                "mine_burst must cap at 4 uses");
        require(road::find_weapon_hazard_spec(road::WeaponHazardParam::sliding_mine)->action ==
                    road::HazardContactAction::shatter_and_recover,
                "sliding_mine action mismatch");
        require(road::find_weapon_hazard_spec(road::WeaponHazardParam::homing_projectile)->action ==
                    road::HazardContactAction::homing_threshold_recover,
                "homing_projectile action mismatch");
        require(road::find_weapon_hazard_spec(road::WeaponHazardParam::reverse_mine)->action ==
                    road::HazardContactAction::trigger_reverse_steer,
                "reverse_mine action mismatch");
        std::printf("PASS Case 1 (WeaponSpec & WeaponHazardSpec table invariants): passed.\n");
    }

    // 2. Verify owner_car & spawn_grace_ticks self-hit immunity during launch, then post-grace self-hit
    {
        Env env;
        env.setup(host, 1200.0, 0.0, 0);
        env.sim.field[0].items.selector = road::WeaponSelector::rear_mine;
        require(road::dispatch_weapon(env.sim, 0), "dispatch rear_mine");
        const auto& spawned = env.sim.moving_objects.back();
        require(spawned.owner_car == 0 && spawned.spawn_grace_ticks == road::kDefaultSpawnGraceTicks,
                "spawned mine must record owner_car=0 and grace=12");
        const int mine_dist = spawned.distance;
        const int mine_lat = spawned.lateral;

        for (int t = 1; t <= int(road::kDefaultSpawnGraceTicks); ++t) {
            env.sim.field[0].progress = double(mine_dist) - 2.0;
            env.sim.field[0].lateral = double(mine_lat);
            env.sim.field[0].speed = 0;
            env.sim.player_controls().set_buttons(0);
            env.sim.step();
            require(!env.sim.field[0].recovering() && env.sim.field[0].items.hits_taken == 0,
                    "owner must be immune while spawn_grace_ticks > 0 on tick " + std::to_string(t));
        }
        require(env.sim.moving_objects.back().spawn_grace_ticks == 0, "grace ticks must reach 0 after 12 steps");

        // Next tick (post-grace, e.g. next lap): owner CAN hit their own hazard, without awarding hits_dealt
        env.sim.field[0].progress = double(mine_dist) - 2.0;
        env.sim.field[0].lateral = double(mine_lat);
        env.sim.field[0].speed = 0;
        env.sim.step();
        require(env.sim.field[0].recovering() &&
                env.sim.field[0].items.last_attacker == 0 &&
                env.sim.field[0].items.hits_taken == 1 &&
                env.sim.field[0].items.hits_dealt == 0,
                "expired grace must allow self-hit without awarding weapon_hits_dealt");
        env.sim.step(); // split_object spawns fragments
        int owned_frags = 0;
        for (const auto& m : env.sim.moving_objects) {
            if (m.type() == road::MovingObjectType::fragment && m.owner_car == 0) ++owned_frags;
        }
        require(owned_frags == 8, "shattered mine fragments must inherit owner_car=0");
        std::printf("PASS Case 2 (owner_car & 12-tick spawn_grace_ticks immunity + post-grace self-hit): passed.\n");
    }

    // 3. Verify AI -> Player reverse_mine attribution + RaceEvent attacker/victim + shielded block + screenshot
    {
        Env env;
        env.setup(host, 1400.0, -40.0, 0x30000u);
        env.sim.field[3].progress = 1440.0;
        env.sim.field[3].lateral = -40.0;
        env.sim.field[3].speed = 0x28000u;
        env.sim.field[3].items.selector = road::WeaponSelector::reverse_mine;
        require(road::dispatch_weapon(env.sim, 3), "AI 3 dispatches reverse_mine");
        require(env.sim.moving_objects.back().owner_car == 3, "reverse_mine owner must be AI 3");

        bool player_hit = false, shot_saved = false;
        for (int t = 1; t <= 30; ++t) {
            env.sim.events.clear();
            env.sim.player_controls().set_buttons(road::kAccelerate);
            env.sim.step();
            if (!shot_saved && t == 3) {
                env.renderer.draw(env.sim, env.assets, env.overlay);
                save_rgb_png(out_dir / "scotland_ai_reverse_mine.png",
                             env.renderer.frame.data(), env.assets.palette.data());
                shot_saved = true;
            }
            for (const auto& ev : env.sim.events) {
                if (ev.kind == road::RaceEventKind::moving_contact) {
                    require(ev.attacker == 3 && ev.victim == 0,
                            "RaceEvent moving_contact must report attacker=3, victim=0");
                    player_hit = true;
                }
            }
            if (player_hit) break;
        }
        require(player_hit && shot_saved &&
                env.sim.field[0].items.reverse_ticks > 0 &&
                env.sim.field[0].items.last_attacker == 3 &&
                env.sim.field[0].items.hits_taken == 1 &&
                env.sim.field[3].items.hits_dealt == 1,
                "AI 3 reverse_mine hit on Player 0 must credit AI 3 and mark last_attacker=3");

        // Shielded car blocks hit attribution
        Env sh;
        sh.setup(host, 1000.0, 0.0, 0x30000u);
        sh.sim.field[0].items.selector = road::WeaponSelector::rear_mine;
        road::dispatch_weapon(sh.sim, 0);
        const auto& mine = sh.sim.moving_objects.back();
        sh.sim.field[2].progress = double(mine.distance) - 4.0;
        sh.sim.field[2].lateral = double(mine.lateral);
        sh.sim.field[2].speed = 0x30000u;
        sh.sim.field[2].items.protection_ticks = 100;
        sh.sim.step();
        require(!sh.sim.field[2].recovering() &&
                sh.sim.field[2].items.hits_taken == 0 &&
                sh.sim.field[0].items.hits_dealt == 0,
                "shielded target must not increment weapon_hits_taken or weapon_hits_dealt");
        std::printf("PASS Case 3 (AI->Player reverse_mine attribution, RaceEvent attacker/victim, shield block): passed.\n");
    }

    // 4. Verify HomingProjectile owner credit, ExplosionFx owner propagation, and Quake global attribution
    {
        Env hom;
        hom.setup(host, 1800.0, 0.0, 0x30000u);
        hom.sim.field[1].progress = 1930.0;
        hom.sim.field[1].lateral = 0.0;
        hom.sim.field[1].speed = 0x2c000u;
        hom.sim.field[0].items.selector = road::WeaponSelector::homing_missile;
        hom.sim.player_controls().set_buttons(road::kAccelerate | road::kFire);
        hom.sim.step();
        require(hom.sim.moving_objects.back().owner_car == 0, "homing missile must record owner_car=0");

        bool saw_explosion = false;
        for (int t = 1; t <= 60; ++t) {
            hom.sim.player_controls().set_buttons(road::kAccelerate);
            hom.sim.step();
            int owned_fx = 0;
            for (const auto& m : hom.sim.moving_objects) {
                if (m.type() == road::MovingObjectType::explosion_fx && m.owner_car == 0)
                    ++owned_fx;
            }
            if (owned_fx == 6 && !saw_explosion) {
                saw_explosion = true;
                hom.renderer.draw(hom.sim, hom.assets, hom.overlay);
                save_rgb_png(out_dir / "scotland_owner_homing_strike.png",
                             hom.renderer.frame.data(), hom.assets.palette.data());
            }
        }
        require(saw_explosion &&
                hom.sim.field[1].items.last_attacker == 0 &&
                hom.sim.field[1].items.hits_taken >= 1 &&
                hom.sim.field[0].items.hits_dealt >= 1,
                "homing strike must credit owner_car=0 and propagate owner_car to 6 ExplosionFx sprites");

        // Quake global attribution: 6 grounded rivals credited, 1 airborne rival skipped
        Env qk;
        qk.setup(host, 2000.0, 0.0, 0x30000u);
        qk.sim.field[5].height_flags = road::HeightFlag::ascending; // airborne rival
        qk.sim.field[4].items.selector = road::WeaponSelector::quake;
        require(road::dispatch_weapon(qk.sim, 4), "AI 4 dispatches quake");
        require(qk.sim.field[4].items.hits_dealt == 6, "quake must credit 6 grounded rivals");
        require(qk.sim.field[5].items.hits_taken == 0 && qk.sim.field[5].items.last_attacker == -1,
                "already-airborne rival must not be credited as hit by quake");
        require(qk.sim.field[0].items.last_attacker == 4 && qk.sim.field[0].items.hits_taken == 1,
                "grounded player must record last_attacker=4 from quake");
        std::printf("PASS Case 4 (HomingProjectile & ExplosionFx ownership + Quake attribution): passed.\n");
    }

    std::printf("ALL 4 WEAPON TABLE & OWNERSHIP SUITES PASSED!\n");
    return 0;
}
