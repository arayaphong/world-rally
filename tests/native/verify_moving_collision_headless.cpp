#include "road.h"
#include "road_course_config.h"
#include "road_input.h"
#include "road_render.h"
#include "road_sim_physics.h"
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
    return in ? 0 : -1;
}

int32_t present(void*, const uint8_t*, const uint8_t*) { return 0; }
int32_t poll_k(void*, wrf_key_event* ev) { *ev = {}; return 0; }
int32_t nop_pcm(void*, uint32_t, const uint8_t*, uint32_t) { return 0; }
int32_t nop_write(void*, const char*, const uint8_t*, uint32_t) { return 0; }
int32_t nop_track(void*, uint32_t, uint32_t) { return 0; }
int32_t nop_engine(void*, uint32_t, uint32_t) { return 0; }
int32_t nop_effect(void*, uint32_t) { return 0; }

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
        sim.track = road::load_track(wrf::Host(host), *cfg);
        assets = road::load_assets(wrf::Host(host), *cfg, sim.track);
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
        sim.camera.fly_in = 0;
        sim.camera.advance(sim.track, sim.field[0]);
    }
};
}  // namespace

int main(int argc, char** argv) {
    HostCtx hctx{argc >= 2 ? fs::path(argv[1]) : fs::path("build/native-game")};
    wrf_host_v2 host{WRF_SCENE_ABI_V3, sizeof(wrf_host_v2), &hctx,
                     read_res, present, poll_k, nop_pcm, nop_write, nop_track, nop_engine, nop_effect};
    const fs::path out_dir = argc >= 3 ? fs::path(argv[2])
                                       : fs::path("build/native-tests/road-moving-collision");
    fs::create_directories(out_dir);

    // Case 1: Inclusive edge parity (LEVEL00 row 12 d=768 LEVEL00-012-F05356: edge 475)
    {
        for (auto [lat, spd, expect_bump, label] : {
                 std::tuple{474.0, uint32_t(0x28000), true,  "REAL-011 inside 474"},
                 std::tuple{475.0, uint32_t(0x28000), true,  "REAL-001 exact edge 475"},
                 std::tuple{476.0, uint32_t(0x28000), false, "REAL-002 outside 476"},
                 std::tuple{475.0, uint32_t(0x20000), false, "below bump threshold 0x28000"}}) {
            Env env;
            // Start cleanly at distance 768 (row 12, object 9 at z=0, x=420, right=14 -> +41 = 475)
            env.setup(host, WRF_COURSE_SCOTLAND, 768.0, lat, spd);
            env.sim.player_controls().set_buttons(road::kAccelerate);
            env.sim.step();
            bool saw_bump = false;
            for (const auto& ev : env.sim.events) {
                if (ev.kind == road::RaceEventKind::bump) saw_bump = true;
            }
            require(saw_bump == expect_bump, std::string(label) + ": bump mismatch");
            if (expect_bump) {
                require(road::has_any_flag(env.sim.field[0].pending_launch, road::HeightFlag::launch),
                        std::string(label) + ": expected HeightFlag::launch queued");
                env.sim.step();
                require(road::has_any_flag(env.sim.field[0].height_flags, road::HeightFlag::ascending) &&
                        env.sim.field[0].speed < spd,
                        std::string(label) + ": expected half-speed launch on next tick");
            }
        }
        std::printf("PASS Case 1 (Inclusive bump edge REAL-001/011/002): 474 & 475 bump, 476 & <0x28000 clear.\n");
    }

    // Case 2: Bump airborne & edge_timer suppression (EDGE-003/004)
    {
        Env env_air, env_edge;
        env_air.setup(host, WRF_COURSE_SCOTLAND, 768.0, 475.0, 0x28000);
        env_air.sim.field[0].height_flags |= road::HeightFlag::ascending;
        env_air.sim.step();
        require(!road::has_any_flag(env_air.sim.field[0].pending_launch, road::HeightFlag::launch),
                "airborne car must suppress bump launch");

        env_edge.setup(host, WRF_COURSE_SCOTLAND, 768.0, 475.0, 0x28000);
        env_edge.sim.field[0].edge_timer = 10;
        env_edge.sim.step();
        require(!road::has_any_flag(env_edge.sim.field[0].pending_launch, road::HeightFlag::launch),
                "edge_timer > 0 must suppress bump launch");
        std::printf("PASS Case 2 (Airborne & edge_timer bump suppression): passed.\n");
    }

    // Case 3: Kind 9 low_launch on LEVEL12 row 235 (speed >= 0x28000 hops without halving speed)
    {
        Env hi, lo;
        hi.setup(host, WRF_COURSE_SCOTLAND_2, 235 * 64.0 - 4.0, 10.0, 0x30000);
        hi.sim.player_controls().set_buttons(road::kAccelerate);
        hi.sim.step();
        require(road::has_any_flag(hi.sim.field[0].pending_launch, road::HeightFlag::low_launch),
                "LEVEL12 kind 9 at >=0x28000 must queue HeightFlag::low_launch");
        hi.sim.step();
        require(road::has_any_flag(hi.sim.field[0].height_flags, road::HeightFlag::ascending) &&
                hi.sim.field[0].speed >= 0x30000u,
                "kind 9 low_launch must hop WITHOUT halving speed");

        lo.setup(host, WRF_COURSE_SCOTLAND_2, 235 * 64.0 - 4.0, 10.0, 0x20000);
        lo.sim.player_controls().set_buttons(0);
        lo.sim.step();
        require(!road::has_any_flag(lo.sim.field[0].pending_launch, road::HeightFlag::low_launch),
                "kind 9 below 0x28000 must stay grounded");
        std::printf("PASS Case 3 (Kind 9 low_launch LEVEL12 row 235): gate 0x28000 & full-speed hop verified.\n");
    }

    // Case 4: Moving kind 4 drifting prop (LEVEL20 Utah 2 row 73 / LEVEL01 Rio row 233)
    {
        // First hit in Utah 2 (LEVEL20 row 73 d=4672, x=-450 -> car x=-450)
        Env kick_fast, kick_slow;
        kick_fast.setup(host, WRF_COURSE_UTAH_2, 4672.0 - 16.0, -450.0, 0x20000);
        bool hit_fast = false;
        for (int t = 0; t < 20; ++t) {
            kick_fast.sim.player_controls().set_buttons(0);
            kick_fast.sim.step();
            for (const auto& ev : kick_fast.sim.events) {
                if (ev.kind == road::RaceEventKind::moving_contact && !ev.flag) {
                    require(road::RoadRumble{}.strength(kick_fast.sim) == 70, "a launch is not a forced stop");
                    hit_fast = true;
                }
            }
            if (t == 6 && hit_fast) {
                kick_fast.renderer.draw(kick_fast.sim, kick_fast.assets, kick_fast.overlay);
                save_rgb_png(out_dir / "utah2_kind4_drift.png", kick_fast.renderer.frame.pixels().data(),
                             &kick_fast.assets.palette[0].r);
            }
            kick_fast.sim.events.clear();
        }
        require(hit_fast, "must hit kind 4 moving prop in Utah 2");
        bool saw_moved = false;
        for (const auto& m : kick_fast.sim.moving_objects) {
            if (m.distance > 4672 && (m.type() == road::MovingObjectType::drifting_prop ||
                                      m.type() == road::MovingObjectType::idle_prop))
                saw_moved = true;
        }
        // Check speed < 0x18000 kicks prop WITHOUT setting HeightFlag::launch
        kick_slow.setup(host, WRF_COURSE_UTAH_2, 4672.0 - 12.0, -450.0, 0x10000);
        bool slow_hit = false;
        for (int t = 0; t < 15 && !slow_hit; ++t) {
            kick_slow.sim.player_controls().set_buttons(0);
            kick_slow.sim.step();
            for (const auto& ev : kick_slow.sim.events) {
                if (ev.kind == road::RaceEventKind::moving_contact) {
                    require(!road::RoadRumble{}.strength(kick_slow.sim), "harmless prop contact must not rumble");
                    slow_hit = true;
                }
            }
            kick_slow.sim.events.clear();
        }
        require(slow_hit && !road::has_any_flag(kick_slow.sim.field[0].pending_launch, road::HeightFlag::launch) &&
                !kick_slow.sim.field[0].airborne(),
                "kind 4 at <0x18000 must kick prop without launching car");
        require(saw_moved, "drifting kind 4 prop must move forward");
        std::printf("PASS Case 4 (Moving kind 4 drifting prop Utah 2): speed threshold & slide verified.\n");
    }

    // Case 5: Moving kind 5 shatter & fragment lifecycle (LEVEL32 New York 2 row 98 oid=7 param=0)
    {
        Env sh;
        sh.setup(host, WRF_COURSE_NEW_YORK_2, 6272.0 - 18.0, 0.0, 0x50000);
        const size_t initial_pool = sh.sim.moving_objects.size();
        bool shattered = false, saw_8_frags = false, shot_saved = false;
        for (int t = 1; t <= 320; ++t) {
            sh.sim.player_controls().set_buttons(shattered ? road::kBrake : road::kAccelerate);
            sh.sim.events.clear();
            sh.sim.step();
            for (const auto& ev : sh.sim.events) {
                if (ev.kind == road::RaceEventKind::moving_contact && ev.flag) shattered = true;
            }
            if (sh.sim.moving_objects.size() >= initial_pool + 7)
                saw_8_frags = true;
            if (saw_8_frags && !shot_saved) {
                sh.renderer.draw(sh.sim, sh.assets, sh.overlay);
                save_rgb_png(out_dir / "new_york2_kind5_shatter.png", sh.renderer.frame.pixels().data(),
                             &sh.assets.palette[0].r);
                shot_saved = true;
            }
        }
        // After 160 ticks fragments around 6272 should have finished 4 bounces & despawned
        int remaining_type2 = 0;
        for (const auto& m : sh.sim.moving_objects) {
            if (m.type() == road::MovingObjectType::fragment) ++remaining_type2;
        }
        require(shattered && saw_8_frags && shot_saved && remaining_type2 == 0,
                "kind 5 crate must shatter into 8 fragments and cleanly despawn after 4 bounces");
        std::printf("PASS Case 5 (Moving kind 5 shatter LEVEL32): spawned 8 fragments & despawned cleanly.\n");
    }

    // Case 6: Stuck solid contact recovery (>=16 ticks) & AI-vs-AI separation
    {
        // Solid contact stuck for 16 ticks on Scotland wall
        Env stuck;
        stuck.setup(host, WRF_COURSE_SCOTLAND, 100.0, 0.0, 0x30000);
        // Find first solid obstacle row on Scotland (e.g. side hedge or wall)
        int target_row = -1;
        road::Obstacle target_obs{};
        for (size_t r = 1; r < stuck.sim.track.rows.size() && target_row < 0; ++r) {
            for (const auto& obs : stuck.sim.track.obstacles[stuck.sim.track.rows[r].group]) {
                if (obs.kind == road::ObjectKind::solid && obs.top <= -10 && obs.bottom >= -10) {
                    target_row = int(r);
                    target_obs = obs;
                    break;
                }
            }
        }
        require(target_row >= 0, "must find solid obstacle on Scotland");
        double front_d = target_row * 64.0 + target_obs.near - 21.0;
        double mid_lat = 0.5 * (target_obs.left + target_obs.right);
        stuck.setup(host, WRF_COURSE_SCOTLAND, front_d, mid_lat, 0x30000);
        bool entered_recover = false;
        road::RoadRumble rumble;
        for (int t = 1; t <= 20; ++t) {
            stuck.sim.events.clear();
            stuck.sim.player_controls().set_buttons(road::kAccelerate);
            stuck.sim.step();
            const auto strength = rumble.strength(stuck.sim);
            if (t == 1) {
                const auto& car = stuck.sim.field[0];
                require(car.contact.blocked_ahead && car.speed > 0 && strength == 100,
                        "a front block at low speed must rumble fully despite residual speed");
                std::printf("Scotland front block: residual speed=%u, rumble=%u\n", car.speed, strength);
            } else {
                require(strength == 0, "holding throttle against the same obstacle must not replay the impact");
            }
            if (stuck.sim.field[0].recovering()) {
                entered_recover = true;
                break;
            }
        }
        require(entered_recover, "16 consecutive ticks pushing a solid obstacle must trigger recovery");

        // Scrape the left wall on the Scotland starting straight until recovery stops the car.
        Env scrape;
        scrape.setup(host, WRF_COURSE_SCOTLAND, 18485.0, -474.0, 0x30000);
        auto& driver = scrape.sim.field[0];
        bool glanced = false;
        for (int t = 0; t < 40 && !driver.recovering(); ++t) {
            scrape.sim.events.clear();
            scrape.sim.player_controls().set_buttons(road::kAccelerate | road::kLeft);
            scrape.sim.step();
            const auto strength = rumble.strength(scrape.sim);
            if (driver.recovering()) {
                require(strength == 100, "a sustained scrape forcing recovery must give full rumble");
            } else {
                require(strength < 100, "a glancing hit must not signal a stop");
                if (strength) glanced = true;
            }
        }
        require(glanced && driver.recovering(), "Scotland wall must slow the car before forcing a stop");
        scrape.sim.events.clear();
        scrape.sim.step();
        require(driver.speed == 0 && !rumble.strength(scrape.sim), "recovery must stop without repeating rumble");

        // AI-vs-AI converging side collision: gap closes 83.0 -> 79.8 across 2*kCarHalfWidth (82)
        Env ai;
        ai.setup(host, WRF_COURSE_SCOTLAND, 6592.0, -500.0, 0);
        ai.sim.field[1].progress = 6592.0;
        ai.sim.field[1].lateral = 83.0;
        ai.sim.field[1].speed = 200000;
        ai.sim.field[2].progress = 6592.0;
        ai.sim.field[2].lateral = 0.0;
        ai.sim.field[2].speed = 200000;
        ai.sim.step();
        require(!road::RoadRumble{}.strength(ai.sim), "AI-only collisions must not rumble");
        require(std::abs(ai.sim.field[1].lateral - ai.sim.field[2].lateral) >= 82.0 - 1e-6 &&
                ai.sim.field[1].speed < 200000 && ai.sim.field[2].speed < 200000,
                "converging AI cars must collide, separate laterally >= 82, and lose speed");
        std::printf("PASS Case 6 (Stuck recovery >=16 ticks & AI-vs-AI collision): passed.\n");
    }

    std::printf("All 6 movement and collision cases passed.\n");
    return 0;
}
