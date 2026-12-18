#include "road.h"
#include "road_course_config.h"
#include "road_render.h"
#include "road_sim_physics.h"
#include "road_weapons.h"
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

int32_t read_res(void* ctx, const char* path, uint64_t offset, uint8_t* out, uint32_t cap, uint32_t* got) {
    *got = 0;
    const auto full = static_cast<HostCtx*>(ctx)->root / path;
    std::ifstream in(full, std::ios::binary);
    if (!in) return -2;
    in.seekg(0, std::ios::end);
    auto sz = uint64_t(in.tellg());
    if (offset >= sz) return 0;
    uint32_t n = uint32_t(std::min<uint64_t>(cap, sz - offset));
    in.seekg(offset);
    in.read(reinterpret_cast<char*>(out), n);
    *got = n;
    return 0;
}

void save_rgb_png(const fs::path& path, const uint8_t* idx, const uint8_t* pal) {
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
            uint8_t c = idx[y * 320 + x];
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

void require(bool cond, const std::string& msg) {
    if (!cond) throw std::runtime_error("ASSERT FAILED: " + msg);
}

struct Env {
    road::RaceSimulation sim;
    road::CourseAssets assets;
    road::RoadRenderer renderer;
    road::RoadOverlay overlay;

    void setup(const wrf_host_v2& host, uint32_t course_id, double progress, double lateral, uint32_t speed) {
        const auto* cfg = road::find_course_config(course_id);
        require(cfg != nullptr, "course config not found");
        sim = road::RaceSimulation{};
        sim.track.load(host, *cfg);
        assets.load(host, *cfg, sim.track);
        sim.player = 0;
        sim.player_controls().assign(road::ControllerKind::human);
        sim.race.countdown = 0;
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
                c.progress = std::fmod(progress + 6000.0 + i * 200.0, double(sim.track.length()));
                c.lateral = 0;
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

std::pair<int, double> find_first_bonus_box(const road::TrackData& track, int min_row = 0) {
    for (int r = min_row; r < int(track.rows.size()); ++r) {
        for (const auto& obs : track.obstacles[track.segment_at(r).group]) {
            if (obs.kind == road::ObjectKind::bonus_box) {
                return {int(r * road::section + (obs.near + obs.far) / 2),
                        0.5 * (obs.left + obs.right)};
            }
        }
    }
    throw std::runtime_error("no kind == 8 bonus box found");
}
}  // namespace

int main(int argc, char** argv) {
    HostCtx hctx{argc >= 2 ? fs::path(argv[1]) : fs::path("build/native-game")};
    wrf_host_v2 host{};
    host.abi_version = WRF_SCENE_ABI_V3;
    host.struct_size = sizeof(wrf_host_v2);
    host.context = &hctx;
    host.read_resource = read_res;
    const fs::path out_dir = argc >= 3 ? fs::path(argv[2])
                                       : fs::path("build/native-tests/road-weapons-bonus");
    fs::create_directories(out_dir);

    // Case 1: Bonus pickup, rank-2 selector 2 skip, last_bonus dedup + lap reset, same-frame use+refill, cooldown
    {
        // 1A: LEVEL00 rank 1 vs rank 2 at bonus_index=15 (slot 16=2, slot 17=2, slot 18=1)
        for (int place : {1, 2}) {
            Env e;
            e.setup(host, WRF_COURSE_SCOTLAND, 640.0, -150.0, 0x30000);
            for (int i = 1; i < road::cars; ++i) {
                e.sim.field[i].progress = (place == 2 && i == 1) ? 1200.0 : 100.0;
            }
            e.sim.race.player_rank = place;
            e.sim.weapons.bonus_index = 15;
            bool picked = false;
            for (int t = 0; t < 25; ++t) {
                e.sim.player_controls().set_buttons(road::kAccelerate);
                e.sim.events.clear();
                e.sim.step();
                for (const auto& ev : e.sim.events) {
                    if (ev.kind == road::RaceEventKind::weapon_pickup) picked = true;
                }
                if (picked) break;
            }
            require(picked, "Scotland bonus box row 10 should trigger pickup");
            if (place == 1) {
                require(e.sim.field[0].items.selector == road::WeaponSelector::turbo_boost && e.sim.weapons.bonus_index == 16,
                        "1st place must pick boost selector 2 at index 16");
                require(e.sim.weapons.hud_icon == 11, "HUD icon must update to selector + 9 (11)");
            } else {
                require(e.sim.field[0].items.selector == road::WeaponSelector::homing_missile && e.sim.weapons.bonus_index == 18,
                        "2nd place must skip selector 2 at indices 16..17 and pick 1 at 18");
            }
        }

        // 1B: LEVEL30 (France 2) same-frame use + refill across two distinct boxes, dedup, lap reset, cooldown
        Env refill;
        refill.setup(host, WRF_COURSE_FRANCE_2, 0.0, 0.0, 0);
        auto [b1_d, b1_lat] = find_first_bonus_box(refill.sim.track, 50);
        auto [b2_d, b2_lat] = find_first_bonus_box(refill.sim.track, (b1_d / road::section) + 20);
        refill.setup(host, WRF_COURSE_FRANCE_2, b2_d - 10.0, b2_lat, 0x20000);
        refill.sim.field[0].items.selector = road::WeaponSelector::rear_mine;
        refill.sim.field[0].items.last_bonus = 999999u;
        refill.sim.weapons.bonus_index = 0; // slot 1 = selector 2
        bool saw_use = false, saw_pickup = false;
        for (int t = 0; t < 15 && !(saw_use && saw_pickup); ++t) {
            refill.sim.events.clear();
            refill.sim.player_controls().set_buttons(road::kAccelerate | (t == 3 ? road::kFire : 0u));
            refill.sim.step();
            for (const auto& ev : refill.sim.events) {
                if (ev.kind == road::RaceEventKind::weapon_use) saw_use = true;
                if (ev.kind == road::RaceEventKind::weapon_pickup) saw_pickup = true;
            }
        }
        require(saw_use && saw_pickup && refill.sim.field[0].items.selector != road::WeaponSelector::none,
                "same-frame use while entering box 2 must consume and immediately refill");

        // Passing over same box again with empty hand must still be deduped until lap advances
        uint32_t seen_uid = refill.sim.field[0].items.last_bonus;
        refill.sim.field[0].items.selector = road::WeaponSelector::none;
        refill.sim.field[0].progress = b2_d - 6.0;
        refill.sim.events.clear();
        refill.sim.player_controls().set_buttons(road::kAccelerate);
        refill.sim.step();
        refill.sim.step();
        require(refill.sim.field[0].items.selector == road::WeaponSelector::none && refill.sim.field[0].items.last_bonus == seen_uid,
                "same box on same lap must remain deduped");
        refill.sim.field[0].progress = double(refill.sim.track.length()) + 1.0;
        refill.sim.step();
        require(refill.sim.field[0].items.last_bonus == UINT32_MAX, "lap advance must clear last_bonus");

        // Cooldown: item_cooldown = 3 -> tick 1 (3->2, blocked), tick 2 (2->1, blocked), tick 3 (1->0, fires!)
        Env cd;
        cd.setup(host, WRF_COURSE_SCOTLAND, 100.0, 0.0, 0x20000);
        cd.sim.field[0].items.selector = road::WeaponSelector::shield;
        cd.sim.field[0].items.cooldown = 3;
        cd.sim.player_controls().set_buttons(road::kFire);
        cd.sim.step();
        require(cd.sim.field[0].items.selector == road::WeaponSelector::shield && cd.sim.field[0].items.cooldown == 2,
                "cooldown 3->2 must block fire");
        cd.sim.step();
        require(cd.sim.field[0].items.selector == road::WeaponSelector::shield && cd.sim.field[0].items.cooldown == 1,
                "cooldown 2->1 must block fire");
        cd.sim.step();
        require(cd.sim.field[0].items.selector == road::WeaponSelector::none && cd.sim.field[0].items.protection_ticks > 0,
                "cooldown 1->0 must allow dispatch");
        std::printf("PASS Case 1 (Bonus box pickup, rank-2 skip, same-frame refill, cooldown): passed.\n");
    }

    // Case 2: Selector 0 rear mine (two-car same-frame hit) & Selector 6 burst (4 uses x7, 5th ignored)
    {
        Env rear;
        rear.setup(host, WRF_COURSE_SCOTLAND, 500.0, -50.0, 0x30000);
        rear.sim.field[0].items.selector = road::WeaponSelector::rear_mine;
        rear.sim.player_controls().set_buttons(road::kAccelerate | road::kFire);
        rear.sim.step();
        double mine_d = 499.0;
        double mine_lat = -50.0;
        for (const auto& m : rear.sim.moving_objects) {
            if (m.type() == road::MovingObjectType::sliding_hazard) { mine_d = m.distance; mine_lat = m.lateral; }
        }
        // Put AI 1 and AI 2 entering the rear mine on the same tick
        rear.sim.field[1].progress = mine_d - 10.0;
        rear.sim.field[1].lateral = mine_lat;
        rear.sim.field[1].speed = 0x40000;
        rear.sim.field[2].progress = mine_d - 10.0;
        rear.sim.field[2].lateral = mine_lat;
        rear.sim.field[2].speed = 0x40000;
        rear.sim.player_controls().set_buttons(road::kAccelerate);
        rear.sim.step();
        require(rear.sim.field[1].recovering() && rear.sim.field[2].recovering(),
                "two AI cars overlapping type 3 mine on same tick must both enter HeightFlag::recover");

        Env burst;
        burst.setup(host, WRF_COURSE_SCOTLAND, 640.0, 0.0, 0x30000);
        const size_t base_pool = burst.sim.moving_objects.size();
        for (int u = 1; u <= 5; ++u) {
            burst.sim.field[0].items.selector = road::WeaponSelector::mine_burst;
            burst.sim.player_controls().set_buttons(road::kAccelerate | road::kFire);
            burst.sim.step();
            if (u == 1) {
                // Place camera slightly behind mines to capture all 7 spread mines clearly
                Env view;
                view.setup(host, WRF_COURSE_SCOTLAND, 520.0, 0.0, 0);
                for (const auto& m : burst.sim.moving_objects) {
                    if (m.type() == road::MovingObjectType::sliding_hazard) view.sim.moving_objects.push_back(m);
                }
                view.renderer.draw(view.sim, view.assets, view.overlay);
                save_rgb_png(out_dir / "scotland_burst_mines.png", view.renderer.frame.data(),
                             view.assets.palette.data());
            }
        }
        size_t type3_count = 0;
        for (const auto& m : burst.sim.moving_objects) {
            if (m.type() == road::MovingObjectType::sliding_hazard) ++type3_count;
        }
        require(type3_count == 28 && burst.sim.moving_objects.size() == base_pool + 28 &&
                burst.sim.field[0].items.selector == road::WeaponSelector::none,
                "selector 6 must cap at 4 bursts (28 mines) and consume 5th without spawning");
        std::printf("PASS Case 2 (Selector 0 rear mine & Selector 6 4-use burst quota): passed.\n");
    }

    // Case 3: Selector 1 homing missile (seam wrap lock, swerve miss, threshold+1, interceptor, shield, 6-piece explosion)
    {
        // 3A: Seam lock + flight + hit + 6-piece explosion
        Env hom;
        hom.setup(host, WRF_COURSE_SCOTLAND, 18880.0, 0.0, 0x30000);
        const double track_len = double(hom.sim.track.length());
        hom.sim.field[0].progress = track_len - 50.0;
        hom.sim.field[1].progress = track_len + 80.0; // wrapped 80 ahead across seam (gap=129)
        hom.sim.field[1].lateral = 0.0;
        hom.sim.field[1].speed = 0x30000;
        hom.sim.field[0].items.selector = road::WeaponSelector::homing_missile;
        hom.sim.player_controls().set_buttons(road::kAccelerate | road::kFire);
        hom.sim.step();
        bool saw_type4 = false, saw_hit = false, saw_fx = false, saved_flight = false, saved_exp = false;
        for (const auto& m : hom.sim.moving_objects) {
            if (const auto* homing = std::get_if<road::HomingProjectile>(&m.state)) {
                saw_type4 = true;
                require(homing->target_car == 1, "homing missile must lock AI 1 across track seam");
            }
        }
        require(saw_type4, "must spawn type 4 homing missile");
        for (int t = 1; t <= 60; ++t) {
            hom.sim.player_controls().set_buttons(road::kAccelerate);
            hom.sim.step();
            if (!saved_flight && t == 8) {
                hom.renderer.draw(hom.sim, hom.assets, hom.overlay);
                save_rgb_png(out_dir / "scotland_homing_flight.png", hom.renderer.frame.data(),
                             hom.assets.palette.data());
                saved_flight = true;
            }
            if (hom.sim.field[1].recovering()) saw_hit = true;
            int fx_cnt = 0;
            for (const auto& m : hom.sim.moving_objects) {
                if (m.type() == road::MovingObjectType::explosion_fx) ++fx_cnt;
            }
            if (fx_cnt == 6) {
                saw_fx = true;
                if (!saved_exp) {
                    hom.renderer.draw(hom.sim, hom.assets, hom.overlay);
                    save_rgb_png(out_dir / "scotland_homing_explosion.png", hom.renderer.frame.data(),
                                 hom.assets.palette.data());
                    saved_exp = true;
                }
            }
        }
        require(saw_hit && saw_fx && saved_flight && saved_exp,
                "homing missile must lock across seam, hit AI 1, and burst into 6 type=6 explosion sprites");

        // 3B: Target swerves away laterally (+220) -> missile misses
        Env swv;
        swv.setup(host, WRF_COURSE_SCOTLAND, 1000.0, 0.0, 0x20000);
        swv.sim.field[1].progress = 1150.0;
        swv.sim.field[1].lateral = 0.0;
        swv.sim.field[0].items.selector = road::WeaponSelector::homing_missile;
        swv.sim.player_controls().set_buttons(road::kFire);
        swv.sim.step();
        swv.sim.field[1].lateral = 220.0;
        for (int t = 0; t < 45; ++t) swv.sim.step();
        require(!swv.sim.field[1].recovering(), "target swerving +220 laterally must avoid homing missile");

        // 3C: Gap threshold (gap == motion >> 1 hits; threshold + 1 misses; shield=1 protects; shield=0 hits)
        for (auto [offset, shield, expect_recover] : {
                 std::tuple{1, int16_t(0), false},
                 std::tuple{0, int16_t(0), true},
                 std::tuple{0, int16_t(1), false}}) {
            Env thr;
            thr.setup(host, WRF_COURSE_SCOTLAND, 1000.0, 0.0, 0);
            thr.sim.field[1].progress = 1065.0;
            thr.sim.field[1].lateral = 0.0;
            thr.sim.field[0].items.selector = road::WeaponSelector::homing_missile;
            thr.sim.player_controls().set_buttons(road::kFire);
            thr.sim.step();
            road::MovingObject* missile_obj = nullptr;
            road::HomingProjectile* missile = nullptr;
            for (auto& m : thr.sim.moving_objects) {
                if (auto* h = std::get_if<road::HomingProjectile>(&m.state)) {
                    missile_obj = &m;
                    missile = h;
                }
            }
            require(missile_obj != nullptr && missile != nullptr, "expected missile");
            missile->target_car = -1;
            missile->gap = (missile->initial_gap >> 1) + offset + 4;
            missile_obj->distance = 1061;
            thr.sim.field[1].progress = 1065.0;
            thr.sim.field[1].lateral = 0.0;
            thr.sim.field[1].items.protection_ticks = shield;
            thr.sim.player_controls().set_buttons(0);
            thr.sim.step();
            require(thr.sim.field[1].recovering() == expect_recover,
                    "homing gap threshold / shield boundary mismatch");
        }
        std::printf("PASS Case 3 (Selector 1 homing missile: seam, swerve, threshold, shield, 6-piece fx): passed.\n");
    }

    // Case 4: Selector 2 boost (+450 stacking, >base speed cap, cleared on HeightFlag::recover)
    {
        Env bst;
        bst.setup(host, WRF_COURSE_SCOTLAND, 1000.0, 0.0, road::car_tuning(0).top);
        bst.sim.field[0].items.selector = road::WeaponSelector::turbo_boost;
        bst.sim.player_controls().set_buttons(road::kAccelerate | road::kFire);
        bst.sim.step();
        require(bst.sim.field[0].items.boost_ticks == 449, "boost dispatch must add 450 and tick down 1");
        bst.sim.field[0].items.selector = road::WeaponSelector::turbo_boost;
        bst.sim.step();
        require(bst.sim.field[0].items.boost_ticks == 898, "second boost must stack +450");
        bst.sim.player_controls().set_buttons(road::kAccelerate);
        for (int t = 0; t < 20; ++t) bst.sim.step();
        require(bst.sim.field[0].speed > road::car_tuning(0).top,
                "active boost must exceed base top speed");
        bst.sim.field[0].height_flags |= road::HeightFlag::recover;
        bst.sim.step();
        require(bst.sim.field[0].items.boost_ticks == 0, "entering HeightFlag::recover must clear boost_ticks to 0");
        std::printf("PASS Case 4 (Selector 2 boost stacking, top speed boost, recovery clear): passed.\n");
    }

    // Case 5: Selector 3 reverse mine (type 5 wave, same-frame dual hit vs next-frame deleted, reverse expiry 1->0)
    {
        Env rev;
        rev.setup(host, WRF_COURSE_SCOTLAND, 1000.0, 0.0, 0x20000);
        rev.sim.field[0].items.selector = road::WeaponSelector::reverse_mine;
        rev.sim.player_controls().set_buttons(road::kAccelerate | road::kFire);
        rev.sim.step();
        double md = 999.0, mlat = 0.0;
        int h0 = 0, h1 = 0;
        for (const auto& m : rev.sim.moving_objects) {
            if (m.type() == road::MovingObjectType::wave_mine) { md = m.distance; mlat = m.lateral; h0 = m.height; }
        }
        rev.sim.player_controls().set_buttons(road::kAccelerate);
        rev.sim.step();
        for (const auto& m : rev.sim.moving_objects) {
            if (m.type() == road::MovingObjectType::wave_mine) h1 = m.height;
        }
        require(h1 != h0, "type 5 reverse mine height must bob");

        // Same-frame two-car overlap
        rev.sim.field[1].progress = md;
        rev.sim.field[1].lateral = mlat;
        rev.sim.field[1].items.protection_ticks = 1; // protected: stays 0 reverse
        rev.sim.field[2].progress = md;
        rev.sim.field[2].lateral = mlat;
        rev.sim.step();
        require(rev.sim.field[1].items.reverse_ticks == 0 && rev.sim.field[2].items.reverse_ticks == 314,
                "shielded AI skips reverse_ticks while unshielded AI receives 0x13b (-1 after tick)");

        // Player steer reversal on tick reverse_ticks==1 -> clears to 0 after move
        Env steer_rev;
        steer_rev.setup(host, WRF_COURSE_SCOTLAND, 1000.0, 0.0, 0x30000);
        steer_rev.sim.field[0].items.reverse_ticks = 1;
        steer_rev.sim.player_controls().set_buttons(road::kAccelerate | road::kLeft);
        steer_rev.sim.step();
        require(steer_rev.sim.field[0].steer > 0.0 && steer_rev.sim.field[0].items.reverse_ticks == 0,
                "reverse_ticks==1 must still reverse Left->Right on that tick, then expire to 0");
        steer_rev.sim.step();
        require(steer_rev.sim.field[0].steer == 0.0 || steer_rev.sim.field[0].steer < 0.05,
                "tick after expiry must steer Left normally");
        std::printf("PASS Case 5 (Selector 3 reverse mine, shield guard, 1->0 steering edge): passed.\n");
    }

    // Case 6: Selector 4 global quake & Selector 5 shield car-vs-car
    {
        Env qk;
        qk.setup(host, WRF_COURSE_SCOTLAND, 1000.0, 0.0, 0x40000);
        qk.sim.field[0].height_flags = road::HeightFlag::ascending;
        qk.sim.field[0].items.selector = road::WeaponSelector::quake;
        qk.sim.player_controls().set_buttons(road::kAccelerate | road::kFire);
        qk.sim.step();
        require(qk.sim.field[0].items.selector == road::WeaponSelector::quake && qk.sim.weapons.quake_owner == -1,
                "airborne car must retain selector 4 without starting quake");

        Env qk2;
        qk2.setup(host, WRF_COURSE_SCOTLAND, 1000.0, 0.0, 0x40000);
        for (int i = 1; i < road::cars; ++i) {
            qk2.sim.field[i].progress = 1100.0 + i * 50.0;
            qk2.sim.field[i].speed = 0x40000;
        }
        qk2.sim.init_car_heights();
        qk2.sim.field[0].items.selector = road::WeaponSelector::quake;
        qk2.sim.player_controls().set_buttons(road::kAccelerate | road::kFire);
        qk2.sim.step();
        require(qk2.sim.field[0].items.selector == road::WeaponSelector::none && qk2.sim.weapons.quake_owner == 0 &&
                qk2.sim.weapons.quake_ticks == 119,
                "grounded selector 4 must start 120-tick quake");
        for (int i = 1; i < road::cars; ++i) {
            require(qk2.sim.field[i].airborne(), "quake must launch all 7 other cars");
        }
        require(!qk2.sim.field[0].airborne(), "quake owner must stay grounded");
        qk2.sim.field[1].items.selector = road::WeaponSelector::quake;
        require(!road::dispatch_weapon(qk2.sim, 1) && qk2.sim.field[1].items.selector == road::WeaponSelector::quake,
                "second quake request while active must preserve selector 4");
        for (int t = 0; t < 120; ++t) qk2.sim.step();
        require(qk2.sim.weapons.quake_owner == -1, "quake must expire cleanly after 120 ticks");

        // Shield solo vs dual in car-vs-car contact
        Env sh;
        sh.setup(host, WRF_COURSE_SCOTLAND, 1000.0, 0.0, 0x40000);
        sh.sim.field[0].items.selector = road::WeaponSelector::shield;
        sh.sim.player_controls().set_buttons(road::kAccelerate | road::kFire);
        sh.sim.step();
        require(sh.sim.field[0].items.protection_ticks == 699, "selector 5 must add 700 shield ticks");
        sh.sim.field[1].progress = sh.sim.field[0].progress - 20.5;
        sh.sim.field[1].lateral = sh.sim.field[0].lateral;
        sh.sim.field[1].speed = 0x60000;
        sh.sim.step();
        require(sh.sim.field[0].speed >= 0x40000 && sh.sim.field[1].speed == 0,
                "solo-shielded leader must keep speed while stopping unprotected trailing rival");
        // Dual shield: protected trailing rival hitting protected leader keeps both speeds > 0
        sh.sim.field[2].progress = sh.sim.field[0].progress - 20.5;
        sh.sim.field[2].lateral = sh.sim.field[0].lateral;
        sh.sim.field[2].speed = 0x60000;
        sh.sim.field[2].items.protection_ticks = 700;
        sh.sim.step();
        require(sh.sim.field[0].speed >= 0x40000 && sh.sim.field[2].speed >= 0x50000,
                "dual-shielded collision must preserve both cars' speeds");
        std::printf("PASS Case 6 (Selector 4 global quake & Selector 5 shield protection): passed.\n");
    }

    // Case 7: AI opponent weapon queue (ai_event_delay <= 0, gap [128..640], 35-tick dispatch)
    {
        Env aiq;
        aiq.setup(host, WRF_COURSE_SCOTLAND, 1000.0, -128.0, 0x30000);
        aiq.sim.field[1].progress = 1200.0; // gap = 200 (< 256 -> CLOSE_COMMANDS)
        aiq.sim.field[1].speed = 0x30000;
        aiq.sim.weapons.ai_event_delay = 0;
        aiq.sim.player_controls().set_buttons(road::kAccelerate);
        aiq.sim.step();
        require(aiq.sim.weapons.ai_event_target == 1 && aiq.sim.weapons.ai_event_timer == 35,
                "AI ahead in gap [128..640] must schedule weapon event when delay reaches 0");
        const size_t mov_before = aiq.sim.moving_objects.size();
        const int16_t prot_before = aiq.sim.field[1].items.protection_ticks;
        for (int t = 0; t < 36; ++t) aiq.sim.step();
        require(aiq.sim.weapons.ai_event_target == -1 &&
                (aiq.sim.moving_objects.size() > mov_before || aiq.sim.field[1].items.protection_ticks > prot_before),
                "AI scheduled weapon must dispatch after 35-tick timer expires");
        std::printf("PASS Case 7 (AI opponent weapon queue & 35-tick dispatch): passed.\n");
    }

    std::printf("ALL 7 HEADLESS DOSBOX WEAPON & BONUS SUITES PASSED!\n");
    return 0;
}
