#include "audio_output.h"
#include "module_abi.h"
#include "native_mixer.h"
#include "road.h"
#include "road_course_config.h"
#include "road_render.h"
#include "road_sim_physics.h"
#include "simd_blit.h"

#include <algorithm>
#include <array>
#include <chrono>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <numeric>
#include <stdexcept>
#include <string>
#include <thread>
#include <vector>

namespace fs = std::filesystem;

namespace {
struct HostCtx {
    fs::path root;
};

int32_t read_res(void* ctx, const char* path, uint64_t offset, uint8_t* out, uint32_t cap, uint32_t* got)
{
    *got = 0;
    const fs::path full = static_cast<HostCtx*>(ctx)->root / path;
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

void init_flat_car(road::RaceSimulation& sim, double progress, double lateral, uint32_t speed)
{
    for (int i = 0; i < road::cars; ++i) {
        sim.field[i] = {};
        sim.field[i].id = i;
        sim.field[i].steering_limit = road::car_tuning(i).turn / 65536.;
        sim.field[i].progress = std::max(0.0, progress - (i + 1) * 400.0);
        sim.field[i].lateral = i % 2 ? -120.0 : 120.0;
    }
    sim.player = 0;
    sim.player_controls().assign(road::ControllerKind::human);
    sim.race.countdown = 0;
    sim.race.lap_limit = 4;
    sim.field[0].progress = progress;
    sim.field[0].lateral = lateral;
    sim.field[0].speed = speed;
    sim.init_car_heights();
    sim.init_moving_objects();
    sim.init_weapons();
    sim.init_opponents();
    sim.field[0].progress = progress;
    sim.field[0].lateral = lateral;
    sim.field[0].speed = speed;
    sim.init_car_heights();
}

void test_r04_contacts_16courses(const wrf_host_v2& host)
{
    size_t total_rows = 0;
    size_t total_obstacles = 0;
    int wall_hit_tests = 0;
    int solid_hit_tests = 0;
    int same_row_multi_checked = 0;
    int hawaii2_row9_obstacles = 0;

    for (uint32_t course = 1; course <= 16; ++course) {
        const auto* cfg = road::find_course_config(course);
        require(cfg != nullptr, "find_course_config non-null for all 16 courses");
        road::TrackData track;
        track.load(host, *cfg);
        require(!track.rows.empty(), "track rows non-empty");
        require(!track.object_descriptors.empty(), "track object_descriptors non-empty");
        require(!track.obstacles.empty(), "track obstacles non-empty");
        total_rows += track.rows.size();

        for (const auto& grp : track.obstacles) {
            total_obstacles += grp.size();
            for (const auto& obs : grp) {
                require(obs.left <= obs.right, "obstacle left <= right");
                require(obs.near <= obs.far, "obstacle near <= far");
            }
        }

        if (course == WRF_COURSE_HAWAII_2) {
            require(track.rows.size() > 9, "LEVEL22 has row 9");
            hawaii2_row9_obstacles = int(track.obstacles[track.segment_at(9).group].size());
            require(hawaii2_row9_obstacles > 0, "LEVEL22 row 9 has obstacle contact group");
        }

        /* Find and test a wall contact (kind == 1, id >= 0x1000) on courses that have walls */
        if (wall_hit_tests == 0) {
            for (size_t r = 8; r + 8 < track.rows.size() && wall_hit_tests == 0; ++r) {
                const auto& obs_list = track.obstacles[track.rows[r].group];
                for (const auto& obs : obs_list) {
                    if (obs.kind != road::ObjectKind::wall || obs.id < 0x1000u) continue;
                    const double mid_lat = 0.5 * (obs.left + obs.right);
                    if (mid_lat < -double(road::kLateralLimit) + 40.0 ||
                        mid_lat > double(road::kLateralLimit) - 40.0)
                        continue;
                    road::RaceSimulation sim;
                    sim.track = track;
                    const double p_start = double(r) * road::section + double(obs.near) - 70.0;
                    const double elev = sim.track.elevation_at(double(r) * road::section + 0.5 * (obs.near + obs.far));
                    (void)elev;
                    init_flat_car(sim, p_start, mid_lat, 0x50000u);
                    if (obs.top > 0 || obs.bottom < 0) continue;
                    sim.player_controls().set_buttons(road::kAccelerate);
                    bool hit_wall = false;
                    for (int t = 0; t < 30; ++t) {
                        sim.step();
                        for (const auto& ev : sim.events) {
                            if (ev.kind == road::RaceEventKind::track_contact &&
                                ev.id >= 0x1000u && ev.id < 0x2000u) {
                                require(ev.speed_after <= ev.speed_before, "wall contact must not gain speed");
                                hit_wall = true;
                            }
                        }
                        if (hit_wall) break;
                    }
                    if (hit_wall) ++wall_hit_tests;
                    break;
                }
            }
        }

        /* On Scotland, verify solid object hit inside bounds vs clean pass outside bounds */
        if (course == WRF_COURSE_SCOTLAND && solid_hit_tests == 0) {
            for (size_t r = 6; r + 6 < track.rows.size() && solid_hit_tests == 0; ++r) {
                const auto& obs_list = track.obstacles[track.rows[r].group];
                for (const auto& obs : obs_list) {
                    if (obs.kind != road::ObjectKind::solid || obs.id >= 0x1000u) continue;
                    if (obs.top > 0 || obs.bottom < -46) continue;
                    const double mid_lat = 0.5 * (obs.left + obs.right);
                    if (std::abs(mid_lat) > 700.0) continue;

                    const double p_start = double(r) * road::section + double(obs.near) - 40.0;
                    road::RaceSimulation sim_hit;
                    sim_hit.track = track;
                    init_flat_car(sim_hit, p_start, mid_lat, 0x50000u);
                    sim_hit.player_controls().set_buttons(road::kAccelerate);
                    bool saw_hit = false;
                    for (int t = 0; t < 25; ++t) {
                        sim_hit.step();
                        for (const auto& ev : sim_hit.events) {
                            if (ev.kind == road::RaceEventKind::track_contact && ev.id < 0x1000u)
                                saw_hit = true;
                        }
                    }
                    if (!saw_hit) continue;

                    /* Offset laterally well clear of any obstacle in adjacent rows */
                    const double clear_lat = mid_lat > 0.0 ? mid_lat - 250.0 : mid_lat + 250.0;
                    road::RaceSimulation sim_miss;
                    sim_miss.track = track;
                    init_flat_car(sim_miss, p_start, clear_lat, 0x50000u);
                    sim_miss.player_controls().set_buttons(road::kAccelerate);
                    bool saw_miss_hit = false;
                    for (int t = 0; t < 15; ++t) {
                        sim_miss.step();
                        for (const auto& ev : sim_miss.events) {
                            if (ev.kind == road::RaceEventKind::track_contact &&
                                std::abs(ev.lateral - clear_lat) < 60.0 && ev.id == obs.id)
                                saw_miss_hit = true;
                        }
                    }
                    require(!saw_miss_hit, "driving clear laterally must not hit target obstacle");
                    ++solid_hit_tests;
                    break;
                }
            }
        }

        /* Verify same-row & cross-row nearest-crossing ordering on LEVEL00 straight section */
        if (course == WRF_COURSE_SCOTLAND && same_row_multi_checked == 0) {
            auto add_group = [](road::TrackData& tr, std::vector<road::Obstacle> obs) {
                const unsigned g = unsigned(tr.obstacles.size());
                tr.groups.emplace_back();
                tr.decks.emplace_back();
                tr.obstacles.push_back(std::move(obs));
                return g;
            };

            road::RaceSimulation sim_same;
            sim_same.track = track;
            const size_t test_row = 20;
            const unsigned empty_same = add_group(sim_same.track, {});
            const unsigned grp_same = add_group(sim_same.track, {
                {101u, -60, -100, 60, 100, 36, 48, road::ObjectKind::solid},
                {102u, -60, -100, 60, 100, 12, 24, road::ObjectKind::solid},
            });
            sim_same.track.rows[test_row - 1].group = empty_same;
            sim_same.track.rows[test_row].group = grp_same;
            sim_same.track.rows[test_row + 1].group = empty_same;
            init_flat_car(sim_same, double(test_row) * road::section - 30.0, 0.0, 0x50000u);
            sim_same.player_controls().set_buttons(road::kAccelerate);
            std::optional<unsigned> same_hit;
            for (int t = 0; t < 20 && !same_hit; ++t) {
                sim_same.step();
                for (const auto& ev : sim_same.events) {
                    if (ev.kind == road::RaceEventKind::track_contact) {
                        same_hit = ev.id;
                        break;
                    }
                }
            }
            require(same_hit && *same_hit == 102u, "same-row must hit earliest near (id=102) regardless of order");

            // Staying against a solid obstacle must not replay the contact sound.
            const auto& contact = sim_same.field[sim_same.player].contact;
            require(contact.blocked_ahead && contact.last == 102u, "driver owns the front contact");
            sim_same.events.clear();
            sim_same.step();
            require(contact.blocked_ahead && contact.last == 102u, "front contact persists");
            for (const auto& ev : sim_same.events)
                require(ev.kind != road::RaceEventKind::track_contact, "continued contact emitted twice");
            sim_same.field[sim_same.player].progress -= 40;
            sim_same.step();
            require(!contact.blocked_ahead && !contact.last, "separating clears the contact");

            /* Cross-row: row r has id=201 near end, row r+1 has id=202 near start -> must hit row r (201) */
            road::RaceSimulation sim_cross;
            sim_cross.track = track;
            const unsigned empty_cross = add_group(sim_cross.track, {});
            const unsigned g1 = add_group(sim_cross.track, {{201u, -60, -100, 60, 100, 44, 56, road::ObjectKind::solid}});
            const unsigned g2 = add_group(sim_cross.track, {{202u, -60, -100, 60, 100, 4, 16, road::ObjectKind::solid}});
            sim_cross.track.rows[test_row - 1].group = empty_cross;
            sim_cross.track.rows[test_row].group = g1;
            sim_cross.track.rows[test_row + 1].group = g2;
            init_flat_car(sim_cross, double(test_row) * road::section + 10.0, 0.0, 0x50000u);
            sim_cross.player_controls().set_buttons(road::kAccelerate);
            std::optional<unsigned> cross_hit;
            for (int t = 0; t < 25 && !cross_hit; ++t) {
                sim_cross.step();
                for (const auto& ev : sim_cross.events) {
                    if (ev.kind == road::RaceEventKind::track_contact) {
                        cross_hit = ev.id;
                        break;
                    }
                }
            }
            require(cross_hit && *cross_hit == 201u, "cross-row must hit row r (id=201) before row r+1 (id=202)");
            ++same_row_multi_checked;
        }
    }

    require(total_rows > 1000 && total_obstacles > 1000, "all 16 courses loaded substantial contact tables");
    require(hawaii2_row9_obstacles > 0, "LEVEL22 row 9 checked");
    require(wall_hit_tests >= 1, "verified wall contact (id >= 0x1000)");
    require(solid_hit_tests >= 1, "verified solid object hit vs lateral clear");
    require(same_row_multi_checked >= 1, "verified multi-obstacle earliest near selection");
    std::printf("[PASS] R04: 16-course contact tables (%zu rows, %zu obstacles), wall>=0x1000, solid hit/miss, same-row ordering\n",
                total_rows, total_obstacles);
}

void test_r09_simd_render_mixer(const fs::path& game_root, const wrf_host_v2& host, const fs::path& tmp_dir)
{
    /* 1. Highway SIMD parity across all edge/tail lengths and unaligned offsets */
    const char* simd_name = wrf_simd_target_name();
    require(simd_name != nullptr && std::strlen(simd_name) > 0, "Highway SIMD target non-empty");

    std::array<uint32_t, 256> lut{};
    for (size_t i = 0; i < 256; ++i)
        lut[i] = uint32_t(0xff000000u | ((i * 3u & 0xffu) << 16) | ((i * 7u & 0xffu) << 8) | (i ^ 0x5au));

    const size_t lengths[] = {0, 1, 7, 15, 16, 17, 31, 32, 33, 63, 64, 65, 320, 64000};
    std::vector<uint8_t> src(64016), back(64016), dst_simd(64016), dst_ref(64016);
    std::vector<uint32_t> u32_simd(64016), u32_ref(64016);
    for (size_t i = 0; i < src.size(); ++i) {
        src[i] = (i % 5 == 0) ? 0u : uint8_t((i * 19u + 3u) & 0xffu);
        back[i] = uint8_t((i * 11u + 7u) & 0xffu);
    }

    for (size_t off : {size_t(0), size_t(1), size_t(3)}) {
        for (size_t len : lengths) {
            std::fill(dst_simd.begin(), dst_simd.end(), 0x2au);
            std::fill(dst_ref.begin(), dst_ref.end(), 0x2au);
            wrf_simd_blit_masked_u8(dst_simd.data() + off, src.data() + off, len);
            for (size_t i = 0; i < len; ++i)
                if (src[off + i] != 0) dst_ref[off + i] = src[off + i];
            require(std::memcmp(dst_simd.data(), dst_ref.data(), off + len + 4) == 0,
                    "wrf_simd_blit_masked_u8 scalar parity");

            std::fill(dst_simd.begin(), dst_simd.end(), 0u);
            std::fill(dst_ref.begin(), dst_ref.end(), 0u);
            wrf_simd_blend_sky_u8(dst_simd.data() + off, src.data() + off, back.data() + off, len);
            for (size_t i = 0; i < len; ++i)
                dst_ref[off + i] = src[off + i] ? src[off + i] : back[off + i];
            require(std::memcmp(dst_simd.data(), dst_ref.data(), off + len + 4) == 0,
                    "wrf_simd_blend_sky_u8 scalar parity");

            std::fill(u32_simd.begin(), u32_simd.end(), 0u);
            std::fill(u32_ref.begin(), u32_ref.end(), 0u);
            wrf_simd_palette_u8_to_u32(u32_simd.data() + off, back.data() + off, lut.data(), len);
            for (size_t i = 0; i < len; ++i)
                u32_ref[off + i] = lut[back[off + i]];
            require(std::memcmp(u32_simd.data(), u32_ref.data(), (off + len + 4) * sizeof(uint32_t)) == 0,
                    "wrf_simd_palette_u8_to_u32 scalar parity");
        }
    }

    /* 2. RoadRenderer textured vs flat rendering + dust flag + present_road_view */
    const auto* cfg = road::find_course_config(WRF_COURSE_SCOTLAND);
    road::RaceSimulation sim;
    sim.track.load(host, *cfg);
    init_flat_car(sim, 6592.0, 0.0, 0x40000u);
    sim.camera.fly_in = 0;
    for (int i = 0; i < 20; ++i)
        sim.camera.advance(sim.track, sim.field[0]);
    road::CourseAssets assets;
    assets.load(host, *cfg, sim.track);

    road::RoadOverlay overlay{};
    road::RoadRenderer r_tex, r_flat;
    assets.textured = true;
    sim.track.dust_enabled = true;
    r_tex.draw(sim, assets, overlay);

    assets.textured = false;
    sim.track.dust_enabled = false;
    r_flat.draw(sim, assets, overlay);

    require(r_tex.frame.size() == 320u * 200u && r_flat.frame.size() == 320u * 200u, "320x200 RoadFrame");
    const auto non_zero_px = std::count_if(r_tex.frame.begin(), r_tex.frame.end(), [](uint8_t p) { return p != 0; });
    require(non_zero_px > 20000, "textured render frame must draw non-trivial pixels");
    require(r_tex.frame != r_flat.frame, "textured vs flat road render must produce distinct frames");

    road::RoadFrame displayed{};
    road::present_road_view(r_tex.frame, displayed, assets, 0.15);
    require(std::count_if(displayed.begin(), displayed.end(), [](uint8_t p) { return p != 0; }) > 20000,
            "present_road_view produced 320x200 displayed frame");

    /* 3. NativeMixer + AudioOutput capture under WRF_AUDIO_DEVICE=null */
    const fs::path pcm_path = tmp_dir / "r09_mixer_capture.u8";
    fs::remove(pcm_path);
    setenv("WRF_AUDIO_DEVICE", "null", 1);
    setenv("WRF_NATIVE_PCM_CAPTURE", pcm_path.c_str(), 1);
    {
        NativeMixer mixer(game_root);
        AudioOutput out;
        mixer.track(5, 64);
        mixer.engine(120, true);
        mixer.effect(30);
        mixer.effect(WRF_ROAD_SKID_TURN);
        mixer.effect(WRF_ROAD_HIT_WALL);
        std::this_thread::sleep_for(std::chrono::milliseconds(45));
        mixer.pump(out);
        mixer.effect(WRF_ROAD_SKID_BRAKE);
        std::this_thread::sleep_for(std::chrono::milliseconds(45));
        mixer.pump(out);
        mixer.effect(WRF_ROAD_SKID_STOP);
        mixer.engine(0, false);
        mixer.track(0, 0);
        out.finish();
    }
    unsetenv("WRF_NATIVE_PCM_CAPTURE");

    std::ifstream pcm(pcm_path, std::ios::binary);
    require(bool(pcm), "NativeMixer capture file must exist");
    std::vector<uint8_t> samples((std::istreambuf_iterator<char>(pcm)), std::istreambuf_iterator<char>());
    require(samples.size() >= 1000, "NativeMixer must capture >= 1000 U8 samples");
    const bool has_audio_energy = std::any_of(samples.begin(), samples.end(), [](uint8_t s) { return s != 128; });
    require(has_audio_energy, "NativeMixer captured PCM must contain non-silent samples");

    std::printf("[PASS] R09: Highway SIMD (%s) scalar parity, textured/flat 320x200 render, NativeMixer capture (%zu U8 samples)\n",
                simd_name, samples.size());
}
}  // namespace

int main(int argc, char** argv)
{
    if (argc != 3) {
        std::fprintf(stderr, "Usage: %s GAME_ROOT TMP_OUT_DIR\n", argv[0]);
        return 2;
    }
    const fs::path game_root = fs::absolute(argv[1]);
    const fs::path tmp_dir = fs::absolute(argv[2]);
    fs::create_directories(tmp_dir);

    HostCtx hctx{game_root};
    wrf_host_v2 host{WRF_SCENE_ABI_V3, sizeof(wrf_host_v2), &hctx,
                     read_res, present_res, poll_res, submit_res, write_res, track_res, engine_res, effect_res};

    test_r04_contacts_16courses(host);
    test_r09_simd_render_mixer(game_root, host, tmp_dir);
    std::printf("ALL R04 CONTACT AND R09 SIMD/RENDER/MIXER TESTS PASSED\n");
    return 0;
}
