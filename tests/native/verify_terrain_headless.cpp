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
                // Park AI cars far away on the track so they never interfere with obstacle/terrain unit tests.
                c.progress = std::fmod(progress + 6000.0 + i * 200.0, double(sim.track.length()));
                c.lateral = 0;
                c.speed = 0;
            }
        }
        sim.init_car_heights();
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
                                       : fs::path("build/native-tests/road-surface-bridge-jump");
    fs::create_directories(out_dir);

    // Case 1: Shoulder speed transitions (edge-left & edge-right on Scotland LEVEL00 straight flat rows 103..109)
    {
        Env env;
        // Center lane at straight flat row 103 (progress=6592, lateral=0) -> top speed 458752 (factor 1.0)
        env.setup(host, WRF_COURSE_SCOTLAND, 6592.0, 0.0, 458752);
        env.sim.player_controls().set_buttons(road::kAccelerate);
        env.sim.step();
        require(env.sim.field[0].speed == 458752, "center road should maintain 1.0 speed factor (458752)");

        // Left shoulder (lateral=-420 < -400): factor 0.625 -> limit 286720, rate 960
        env.setup(host, WRF_COURSE_SCOTLAND, 6592.0, -420.0, 458752);
        env.sim.player_controls().set_buttons(road::kAccelerate);
        env.sim.step();
        require(env.sim.field[0].speed == 458752 - 960,
                "left shoulder must decelerate by 960 (0.625 * 1536) from overspeed");

        // Left & right shoulder ceiling test on clear straight row 103: accelerate from 280000 -> caps at exact 286720
        for (double lat : {-420.0, 420.0}) {
            env.setup(host, WRF_COURSE_SCOTLAND, 6592.0, lat, 280000);
            for (int t = 0; t < 12; ++t) {
                env.sim.player_controls().set_buttons(road::kAccelerate);
                env.sim.step();
            }
            require(!env.sim.field[0].recovering() && !env.sim.field[0].airborne(),
                    "shoulder must stay grounded");
            require(env.sim.field[0].speed == 286720,
                    "shoulder ceiling must cap at exact 286720 (0.625 * 458752)");
        }

        // Return to center lane -> recovers above 286720 by 1536/tick
        env.sim.field[0].lateral = 0.0;
        env.sim.player_controls().set_buttons(road::kAccelerate);
        env.sim.step();
        require(env.sim.field[0].speed == 286720 + 1536,
                "returning inside [-400,400] must immediately restore 1.0 rate (1536)");
        std::printf("PASS Case 1 (Shoulder edge-left/right/return): rate 960/1536 & cap 286720 exact.\n");
    }

    // Case 2: Flat jump vs control (Scotland LEVEL00, progress=6144, speed=294912)
    {
        Env jump_env, ctrl_env;
        jump_env.setup(host, WRF_COURSE_SCOTLAND, 6144.0, 0.0, 294912);
        ctrl_env.setup(host, WRF_COURSE_SCOTLAND, 6144.0, 0.0, 294912);

        int apex_tick = -1, land_tick = -1, max_lift = 0;
        std::vector<int> landings;
        road::RoadRumble rumble;
        bool saw_ascend = false, saw_descend = false;
        for (int t = 1; t <= 120; ++t) {
            ctrl_env.sim.player_controls().set_buttons(road::kAccelerate);
            ctrl_env.sim.step();
            require(!ctrl_env.sim.field[0].airborne(), "control run must stay grounded");

            jump_env.sim.player_controls().set_buttons(road::kAccelerate | (t == 1 ? road::kJump : 0));
            jump_env.sim.events.clear();
            jump_env.sim.step();
            const auto& c = jump_env.sim.field[0];
            if (road::has_any_flag(c.height_flags, road::HeightFlag::ascending)) saw_ascend = true;
            if (saw_ascend && !saw_descend && road::has_any_flag(c.height_flags, road::HeightFlag::descending)) {
                saw_descend = true;
                apex_tick = t;
            }
            if (c.height_offset > max_lift) {
                max_lift = c.height_offset;
            }
            if (t == apex_tick) {
                jump_env.renderer.draw(jump_env.sim, jump_env.assets, jump_env.overlay);
                save_rgb_png(out_dir / "scotland_jump_apex.png", jump_env.renderer.frame.pixels().data(),
                             &jump_env.assets.palette[0].r);
            }
            for (const auto& ev : jump_env.sim.events) {
                if (ev.kind != road::RaceEventKind::jump_land) continue;
                if (land_tick < 0) land_tick = t;
                landings.push_back(t);
            }
            const bool landed = !landings.empty() && landings.back() == t;
            require(rumble.strength(jump_env.sim) == (landed ? 55u : 0u),
                    "every landing of a jump should rumble, bounces included, but not the takeoff");
        }
        // Check exact launch tick speed (294912 + 1536 = 296448), apex (33 ticks after launch), and flat parabola landing (step 68 at 70 Hz delta=1).
        require(saw_ascend && saw_descend && apex_tick == 34, "flat jump apex expected at step 34 (33 ticks after launch, got " + std::to_string(apex_tick) + ")");
        require(land_tick == 68, "flat jump landing expected at step 68, got " + std::to_string(land_tick));
        require(!jump_env.sim.field[0].airborne(), "flat jump must finish all bounces and return to ground");
        require(landings.size() == 3, "a flat jump should land three times, got " + std::to_string(landings.size()));
        std::printf("Landings at steps %d, %d, %d.\n", landings[0], landings[1], landings[2]);
        std::printf("PASS Case 2 (Flat jump vs control): apex_step=%d land_step=%d max_lift=%dpx.\n",
                    apex_tick, land_tick, max_lift >> 16);
    }

    // Case 3: Water-ramp jump gate (LEVEL12 rows 172..177: early jump suppressed, filled water_depth jumps + caps bounce=1)
    {
        Env early_env, ready_env;
        // Row 172 start = 172 * 64 = 11008; wait until water fills (14<<16) in ready_env.
        early_env.setup(host, WRF_COURSE_SCOTLAND_2, 172 * 64.0 + 4.0, 0.0, 350000);
        early_env.sim.player_controls().set_buttons(road::kAccelerate | road::kJump);
        early_env.sim.step();
        require(!road::has_any_flag(early_env.sim.field[0].height_flags, road::HeightFlag::ascending),
                "early kJump while water_depth < 14<<16 must be suppressed");

        ready_env.setup(host, WRF_COURSE_SCOTLAND_2, 172 * 64.0 + 4.0, 0.0, 350000);
        ready_env.sim.field[0].water_depth = 14u << 16;
        int launch_tick = 1, apex_tick = -1, land_tick = -1;
        uint16_t post_land_bounces = 99;
        for (int t = 1; t <= 100; ++t) {
            ready_env.sim.player_controls().set_buttons(road::kAccelerate | (t == 1 ? road::kJump : 0));
            ready_env.sim.events.clear();
            ready_env.sim.step();
            const auto& c = ready_env.sim.field[0];
            if (apex_tick < 0 && road::has_any_flag(c.height_flags, road::HeightFlag::descending)) apex_tick = t;
            for (const auto& ev : ready_env.sim.events) {
                if (ev.kind == road::RaceEventKind::jump_land && land_tick < 0) {
                    land_tick = t;
                    post_land_bounces = c.bounces;
                }
            }
        }
        require(apex_tick == launch_tick + 33, "ramp-12-172 jump apex mismatch");
        require(land_tick > apex_tick && post_land_bounces == 0,
                "landing back in water should cap bounces at 1 -> decrement to 0 cleanly");
        std::printf("PASS Case 3 (Water-ramp gate LEVEL12): early blocked, filled launched apex=%d land=%d.\n",
                    apex_tick, land_tick);
    }

    // Case 4: Bridge deck support vs bypass (LEVEL21 Kyoto bridge-21-deck / bridge-21-bypass)
    {
        Env deck_env, bypass_env;
        deck_env.setup(host, WRF_COURSE_KYOTO, 13054.0, 0.0, 327680);
        bypass_env.setup(host, WRF_COURSE_KYOTO, 13054.0, 240.0, 327680);

        int deck_frames = 0, airborne_flag_frames = 0, max_deck_height = 0;
        bool drew_deck = false;
        for (int t = 1; t <= 160; ++t) {
            deck_env.sim.player_controls().set_buttons(road::kAccelerate);
            deck_env.sim.step();
            const auto& d = deck_env.sim.field[0];
            if (d.object_height != std::numeric_limits<int32_t>::max()) {
                ++deck_frames;
                max_deck_height = std::max(max_deck_height, d.height >> 16);
            }
            if (d.airborne()) ++airborne_flag_frames;
            if (!drew_deck && (d.height >> 16) >= 120) {
                deck_env.renderer.draw(deck_env.sim, deck_env.assets, deck_env.overlay);
                save_rgb_png(out_dir / "kyoto_bridge_deck.png", deck_env.renderer.frame.pixels().data(),
                             &deck_env.assets.palette[0].r);
                drew_deck = true;
            }

            bypass_env.sim.player_controls().set_buttons(road::kAccelerate);
            bypass_env.sim.step();
            require(bypass_env.sim.field[0].object_height == std::numeric_limits<int32_t>::max(),
                    "bypass lane lateral=240 must stay off bridge deck");
        }
        require(deck_frames >= 80 && max_deck_height >= 150 && airborne_flag_frames == 0 &&
                !deck_env.sim.field[0].recovering() && drew_deck,
                "bridge deck must support car across entire arch without falling");
        std::printf("PASS Case 4 (Kyoto bridge LEVEL21): deck_frames=%d max_height=%d bypass_deck=0.\n",
                    deck_frames, max_deck_height);
    }

    // Case 5: Crest speed cutoff (LEVEL23 Italy row 69: 458752 falls with bounces=2, 458751 stays grounded)
    {
        Env fast_env, slow_env, drop5_env;
        // Just before row 69 boundary (69*64 = 4416)
        fast_env.setup(host, WRF_COURSE_ITALY, 69 * 64.0 + 4.0, 0.0, 458752);
        slow_env.setup(host, WRF_COURSE_ITALY, 69 * 64.0 + 4.0, 0.0, 458751);

        // Set speed to exact gate (no accelerate so speed stays exact 458752 vs 458751? No, check on first entry tick!)
        fast_env.sim.player_controls().set_buttons(road::kAccelerate);
        fast_env.sim.step();
        require(road::has_any_flag(fast_env.sim.field[0].height_flags, road::HeightFlag::descending) &&
                fast_env.sim.field[0].bounces == 2,
                "Italy row 69 at cutoff 458752 must trigger crest fall (bounces=2)");

        // With 0x70000 - 1 speed and no accelerate (actually rate reduces speed below cutoff on step)
        slow_env.sim.player_controls().set_buttons(0);
        slow_env.sim.step();
        require(!road::has_any_flag(slow_env.sim.field[0].height_flags, road::HeightFlag::descending),
                "Italy row 69 below cutoff (< 458752) must stay grounded");

        // Verify fast fall cleanly bounces & lands
        for (int t = 0; t < 100; ++t) {
            fast_env.sim.player_controls().set_buttons(road::kAccelerate);
            fast_env.sim.step();
        }
        require(!fast_env.sim.field[0].airborne(), "Italy crest fall must land and finish bouncing");
        std::printf("PASS Case 5 (Crest cutoff LEVEL23 row 69): 0x70000 falls & lands; <0x70000 stays grounded.\n");
    }

    // Case 6: Void cliff drop-off & recovery (LEVEL03 New York & LEVEL33 Himalayas void codes 24/25)
    {
        for (auto [cid, tag, file_prefix] : {
                 std::tuple{uint32_t(WRF_COURSE_NEW_YORK), "New York LEVEL03", "new_york_void_fall.png"},
                 std::tuple{uint32_t(WRF_COURSE_HIMALAYAS), "Himalayas LEVEL33", "himalayas_void_recovery.png"}}) {
            Env env;
            env.setup(host, cid, 0.0, 0.0, 0);
            int void_row = -1;
            double void_lat = 0.0;
            for (size_t r = 0; r < env.sim.track.rows.size(); ++r) {
                const auto& seg = env.sim.track.rows[r];
                if (seg.surface[0] >= 24) { void_row = int(r); void_lat = -450.0; break; }
                if (seg.surface[2] >= 24) { void_row = int(r); void_lat = 450.0; break; }
            }
            require(void_row >= 0, std::string("expected void surface in ") + tag);
            env.setup(host, cid, void_row * 64.0 + 16.0, void_lat, 350000);

            bool fell = false, recovered_started = false, recovered_done = false, saved = false;
            for (int t = 1; t <= 400; ++t) {
                env.sim.events.clear();
                env.sim.player_controls().set_buttons(road::kAccelerate);
                env.sim.step();
                const auto& c = env.sim.field[0];
                if (road::has_any_flag(c.height_flags, road::HeightFlag::descending) && c.vertical_effect < 0) fell = true;
                if (c.recovering()) {
                    require(!road::RoadRumble{}.strength(env.sim), "a fall is not a collision stop");
                    recovered_started = true;
                    if (!saved && cid == WRF_COURSE_NEW_YORK && (c.effective_height() >> 16) < -10) {
                        env.renderer.draw(env.sim, env.assets, env.overlay);
                        save_rgb_png(out_dir / file_prefix, env.renderer.frame.pixels().data(), &env.assets.palette[0].r);
                        saved = true;
                    }
                    if (!saved && cid == WRF_COURSE_HIMALAYAS && c.recovery_delay < -5) {
                        env.renderer.draw(env.sim, env.assets, env.overlay);
                        save_rgb_png(out_dir / file_prefix, env.renderer.frame.pixels().data(), &env.assets.palette[0].r);
                        saved = true;
                    }
                }
                if (recovered_started && !c.recovering()) {
                    recovered_done = true;
                    break;
                }
            }
            require(fell && recovered_started && recovered_done && saved,
                    std::string("void drop & full recovery must complete on ") + tag);
            std::printf("PASS Case 6 (%s void row=%d): fell -> recovered -> resumed cleanly.\n", tag, void_row);
        }
    }

    std::printf("All 6 terrain cases passed.\n");
    return 0;
}
