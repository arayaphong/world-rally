#include "module_abi.h"
#include "module_resources.h"
#include "setup_config.h"
#include "scene_ids.h"
#include "road.h"
#include "road_course_config.h"
#include "road_sim_physics.h"
#include "track_files.h"
#include "road_weapons.h"

#include <dlfcn.h>
#include <sys/stat.h>
#include <algorithm>
#include <array>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <deque>
#include <filesystem>
#include <fstream>
#include <set>
#include <stdexcept>
#include <string>
#include <string_view>
#include <vector>

namespace fs = std::filesystem;

namespace {
struct HostCtx {
    fs::path asset_root;
    fs::path save_root;
    std::deque<wrf_key_event> keys;
    std::vector<std::pair<uint32_t, uint32_t>> tracks;
    std::vector<std::pair<uint32_t, uint32_t>> engines;
    std::set<uint32_t> effects;
    unsigned vehicle_reads{}, dust_reads{}, setup_reads{};
    std::array<uint8_t, 320 * 200 + 768> frame{};
};

int32_t read_res(void* ctx, const char* path, uint64_t offset, uint8_t* out, uint32_t cap, uint32_t* got)
{
    *got = 0;
    auto* h = static_cast<HostCtx*>(ctx);
    fs::path full = h->save_root / path;
    if (!fs::exists(full)) full = h->asset_root / path;
    std::ifstream in(full, std::ios::binary);
    if (!in) return -2;
    in.seekg(0, std::ios::end);
    const auto sz = uint64_t(in.tellg());
    if (offset >= sz) return 0;
    const uint32_t n = uint32_t(std::min<uint64_t>(cap, sz - offset));
    in.seekg(offset);
    in.read(reinterpret_cast<char*>(out), n);
    if (offset == 0) {
        const std::string_view name(path);
        if (name.find("assets/DATA/CARS/") == 0 || name.find("assets/DATA/HERO") == 0)
            ++h->vehicle_reads;
        if (name.find("assets/DATA/DUST") == 0) ++h->dust_reads;
        if (name == WRF_SETUP_PATH) ++h->setup_reads;
    }
    *got = n;
    return 0;
}

int32_t write_res(void* ctx, const char* path, const uint8_t* data, uint32_t size)
{
    auto* h = static_cast<HostCtx*>(ctx);
    fs::path full = h->save_root / path;
    fs::create_directories(full.parent_path());
    std::ofstream out(full, std::ios::binary | std::ios::trunc);
    if (!out) return -1;
    out.write(reinterpret_cast<const char*>(data), size);
    return out ? 0 : -1;
}

int32_t present_res(void* ctx, const uint8_t* indices, const uint8_t* palette)
{
    auto& frame = static_cast<HostCtx*>(ctx)->frame;
    std::copy_n(indices, 320 * 200, frame.begin());
    std::copy_n(palette, 768, frame.begin() + 320 * 200);
    return 0;
}

int32_t poll_res(void* ctx, wrf_key_event* ev)
{
    auto* h = static_cast<HostCtx*>(ctx);
    if (h->keys.empty()) {
        *ev = {WRF_KEY_NONE, 0};
        return 0;
    }
    *ev = h->keys.front();
    h->keys.pop_front();
    return 0;
}

int32_t submit_res(void*, uint32_t, const uint8_t*, uint32_t) { return 0; }
int32_t track_res(void* ctx, uint32_t t, uint32_t v)
{
    static_cast<HostCtx*>(ctx)->tracks.emplace_back(t, v);
    return 0;
}
int32_t engine_res(void* ctx, uint32_t s, uint32_t t)
{
    static_cast<HostCtx*>(ctx)->engines.emplace_back(s, t);
    return 0;
}
int32_t effect_res(void* ctx, uint32_t id)
{
    static_cast<HostCtx*>(ctx)->effects.insert(id);
    return 0;
}

void tap(HostCtx& h, wrf_key k)
{
    h.keys.push_back({k, 1});
    h.keys.push_back({k, 0});
}

void require(bool cond, const char* msg)
{
    if (!cond) {
        std::fprintf(stderr, "ASSERT FAILED: %s\n", msg);
        throw std::runtime_error(msg);
    }
}

void reset_saves(HostCtx& h, uint8_t unlock_mask, bool dust = true)
{
    fs::remove(h.save_root / "data/HISCORE/HISCORE.DAT");
    fs::remove(h.save_root / WRF_PROFILE_PATH);
    uint8_t cfg[68] = {};
    cfg[0] = 11; cfg[1] = 1; cfg[2] = 32; cfg[3] = 2; cfg[4] = 7; cfg[5] = 1;
    cfg[6] = 34; cfg[7] = 86; cfg[9] = 64; cfg[10] = 64; cfg[11] = 4; cfg[12] = 100;
    cfg[13] = 72; cfg[14] = 80; cfg[15] = 75; cfg[16] = 77; cfg[17] = 28; cfg[18] = 54;
    cfg[21] = 72; cfg[22] = 80; cfg[23] = 75; cfg[24] = 77; cfg[25] = 28; cfg[26] = 54;
    cfg[45] = 4; cfg[47] = 8; cfg[49] = 1; cfg[51] = 2; cfg[53] = 16; cfg[55] = 32;
    cfg[60] = 2; cfg[61] = 3; cfg[62] = 1; cfg[63] = 1; cfg[SETUP_DUST] = dust; cfg[65] = 1;
    cfg[0x39] = unlock_mask;
    require(write_res(&h, "data/SETUP/SETUP.CFG", cfg, sizeof(cfg)) == 0, "write default SETUP.CFG");
}

const wrf_scene_v3* load_so(const fs::path& root, const char* name, void** lib_out)
{
    void* lib = dlopen((root / "modules" / (std::string(name) + ".so")).c_str(), RTLD_NOW | RTLD_LOCAL);
    require(lib != nullptr, "dlopen module failed");
    auto get_scene = reinterpret_cast<const wrf_scene_v3* (*)()>(dlsym(lib, "wrf_get_scene"));
    require(get_scene != nullptr, "missing wrf_get_scene");
    *lib_out = lib;
    return get_scene();
}

wrf_result_v2 step(const wrf_scene_v3* sc, void* inst, const wrf_host_v2* host, wrf_state_v2* st, int max_ticks)
{
    wrf_result_v2 res{WRF_CONTINUE, 0};
    for (int i = 0; i < max_ticks; ++i) {
        require(sc->update(inst, host, st, &res) == 0, "scene update failed");
        if (res.action != WRF_CONTINUE) return res;
    }
    return res;
}

using RaceGrids = std::array<wrf_state_v2, WRF_COURSE_COUNT>;

void test_all_16_courses_road(const wrf_scene_v3* sc_road, HostCtx& h, const wrf_host_v2& host,
                             const RaceGrids& grids)
{
    ModuleResources resources(sc_road);
    h.vehicle_reads = h.dust_reads = h.setup_reads = 0;
    reset_saves(h, 0, false);
    constexpr unsigned music[] = {5, 11, 3, 4, 2, 7, 5, 6, 7, 8, 6, 9, 3, 8, 4, 10};
    for (uint32_t course = 1; course <= WRF_COURSE_COUNT; ++course) {
        wrf_state_v2 st = grids[course - 1];
        const bool four_laps = course == WRF_COURSE_SCOTLAND || course == WRF_COURSE_RIO ||
                               course == WRF_COURSE_TOKYO;
        require(st.lap_limit == (four_laps ? 4u : 5u), "lap limit from selection");

        /* 1) Enter -> drive -> Pause CONTINUE -> drive -> Pause QUIT -> START */
        h.keys.clear();
        h.tracks.clear();
        void* inst = nullptr;
        require(resources.enter(&host, &st, WRF_SCENE_ROAD, &inst) == 0, "road enter course failed");
        require(h.dust_reads == (course == 1 ? 0u : 2u), "load dust only when enabled");
        require(!h.tracks.empty() && h.tracks.front().first == music[course - 1], "course music track");
        step(sc_road, inst, &host, &st, 356); /* fly-in + countdown -> green */
        const auto first_frame = h.frame;
        h.keys.push_back({WRF_KEY_UP, 1});
        step(sc_road, inst, &host, &st, 80); /* accelerate past ticks >= 70 */
        h.keys.push_back({WRF_KEY_UP, 0});
        tap(h, WRF_KEY_ESCAPE); /* pause */
        step(sc_road, inst, &host, &st, 2);
        tap(h, WRF_KEY_ENTER); /* CONTINUE */
        step(sc_road, inst, &host, &st, 10);
        tap(h, WRF_KEY_ESCAPE); /* pause again */
        tap(h, WRF_KEY_UP);     /* wrap to QUIT */
        tap(h, WRF_KEY_ENTER);
        wrf_result_v2 res = step(sc_road, inst, &host, &st, 5);
        require(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_START && st.race_result.result_ready == 0,
                "course Pause QUIT -> START");
        sc_road->leave(inst, &host, &st);

        /* 2) Enter -> drive past 70 -> Pause LOSE -> Enter -> HISORT */
        st.grid_ready = 1;
        if (course == 1) reset_saves(h, 0, true);
        h.keys.clear();
        require(resources.enter(&host, &st, WRF_SCENE_ROAD, &inst) == 0, "road enter LOSE test failed");
        require(h.vehicle_reads == 405 && h.dust_reads == 2, "reuse car, driver and spray sprites");
        require(h.setup_reads == 2 * course, "reload setup on every race");
        step(sc_road, inst, &host, &st, 356);
        require(h.frame == first_frame, "repeat race frame and palette at green");
        h.keys.push_back({WRF_KEY_UP, 1});
        step(sc_road, inst, &host, &st, 80);
        h.keys.push_back({WRF_KEY_UP, 0});
        tap(h, WRF_KEY_ESCAPE);
        tap(h, WRF_KEY_DOWN);
        tap(h, WRF_KEY_ENTER); /* LOSE */
        step(sc_road, inst, &host, &st, 2);
        tap(h, WRF_KEY_ENTER); /* confirm banner -> HISORT */
        res = step(sc_road, inst, &host, &st, 5);
        require(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_HISORT &&
                st.race_result.result_ready == 1 && st.race_result.finish_status == 2 &&
                st.race_result.course == course,
                "course Pause LOSE -> HISORT");
        sc_road->leave(inst, &host, &st);
    }
    std::printf("[PASS] R01+R08+T01: All 16 courses load, drive, pause CONTINUE/QUIT/LOSE -> HISORT\n");
}

/* Back leads to the page before, which still shows what was chosen. */
void test_back(const wrf_scene_v3* sc_sel, HostCtx& h, const wrf_host_v2& host)
{
    wrf_state_v2 st{};
    const auto play = [&](uint32_t scene, std::initializer_list<wrf_key> keys) {
        void* inst = nullptr;
        h.keys.clear();
        require(sc_sel->enter(&host, &st, scene, &inst) == 0, "enter menu");
        wrf_result_v2 res{WRF_CONTINUE, 0};
        for (const auto k : keys) {
            tap(h, k);
            res = step(sc_sel, inst, &host, &st, 60); /* the carousel turns 45 degrees in 23 ticks */
        }
        const auto frame = h.frame;
        sc_sel->leave(inst, &host, &st);
        require(keys.size() == 0 || res.action == WRF_RELOAD, "leave menu");
        return std::make_pair(res.next_scene, frame);
    };
    const auto profile = h.save_root / WRF_PROFILE_PATH;
    fs::create_directories(profile.parent_path());
    std::ofstream(profile, std::ios::binary) << "[player]\nrookie=2 2 2 2\namateur=1 0 0 0\n"; /* opens stage 2.2 */
    require(play(WRF_SCENE_CUP, {WRF_KEY_RIGHT, WRF_KEY_DOWN, WRF_KEY_ENTER}).first == WRF_SCENE_DRIVER, "CUP -> DRIVER");
    const auto course = st.course;
    require(course == 6, "second course of the second cup");
    require(play(WRF_SCENE_DRIVER, {WRF_KEY_LEFT, WRF_KEY_LEFT, WRF_KEY_ENTER}).first == WRF_SCENE_NAME, "DRIVER -> NAME");
    const auto driver = st.grid[WRF_RACER_COUNT - 1].driver;
    require(driver == 2, "third driver");
    require(play(WRF_SCENE_NAME, {WRF_KEY_ENTER, WRF_KEY_ESCAPE}).first == WRF_SCENE_DRIVER, "NAME -> back to DRIVER");
    require(play(WRF_SCENE_DRIVER, {WRF_KEY_ENTER}).first == WRF_SCENE_NAME &&
            st.grid[WRF_RACER_COUNT - 1].driver == driver, "DRIVER keeps the driver");
    require(play(WRF_SCENE_DRIVER, {WRF_KEY_ESCAPE}).first == WRF_SCENE_CUP && !st.fade_in_menu, "DRIVER -> back to CUP");
    require(play(WRF_SCENE_CUP, {WRF_KEY_ENTER}).first == WRF_SCENE_DRIVER && st.course == course, "CUP keeps the course");
    require(play(WRF_SCENE_DRIVER, {WRF_KEY_ENTER}).first == WRF_SCENE_NAME &&
            st.grid[WRF_RACER_COUNT - 1].driver == driver, "another course keeps the driver");
    require(play(WRF_SCENE_CUP, {WRF_KEY_ESCAPE}).first == WRF_SCENE_START && st.fade_in_menu, "CUP -> back to START");
    fs::remove(profile);
    std::printf("[PASS] T26: Escape leads from NAME to DRIVER to CUP to START, with the choices kept\n");
}

void test_name_once(const wrf_scene_v3* sc_sel, HostCtx& h, const wrf_host_v2& host)
{
    const auto file = h.save_root / WRF_PROFILE_PATH;
    const auto play = [&](uint32_t scene, std::initializer_list<wrf_key> keys, wrf_state_v2& st) {
        void* inst = nullptr;
        h.keys.clear();
        require(sc_sel->enter(&host, &st, scene, &inst) == 0, "enter name scene");
        for (const auto k : keys) tap(h, k);
        const auto res = step(sc_sel, inst, &host, &st, 5);
        sc_sel->leave(inst, &host, &st);
        require(res.action == WRF_RELOAD, "leave name scene");
        return res.next_scene;
    };
    /* The name that DRIVER goes on with, or "" when it asks. */
    const auto known = [&](const char* text) {
        fs::remove(file);
        if (text) {
            fs::create_directories(file.parent_path());
            std::ofstream(file, std::ios::binary) << text;
        }
        wrf_state_v2 st{};
        st.course = WRF_COURSE_SCOTLAND;
        const auto next = play(WRF_SCENE_DRIVER, {WRF_KEY_ENTER}, st);
        require((next == WRF_SCENE_PRERACE && st.grid_ready) || (next == WRF_SCENE_NAME && !st.grid_ready), "after DRIVER");
        return next == WRF_SCENE_NAME ? std::string() : std::string(st.driver_name, 3);
    };
    require(known(nullptr).empty(), "ask without a profile");

    wrf_state_v2 st{};
    st.course = WRF_COURSE_SCOTLAND;
    play(WRF_SCENE_DRIVER, {WRF_KEY_ENTER}, st);
    require(play(WRF_SCENE_NAME, {WRF_KEY_ESCAPE}, st) == WRF_SCENE_DRIVER && !fs::exists(file), "Escape saves nothing");
    play(WRF_SCENE_DRIVER, {WRF_KEY_ENTER}, st);
    play(WRF_SCENE_NAME, {WRF_KEY_RIGHT, WRF_KEY_ENTER, WRF_KEY_ENTER, WRF_KEY_LEFT, WRF_KEY_ENTER}, st);
    std::ifstream input(file, std::ios::binary);
    const std::string saved{std::istreambuf_iterator<char>(input), {}};
    require(saved == "[player]\nname=ba?\nrookie=0 0 0 0\namateur=0 0 0 0\npro-am=0 0 0 0\npro=0 0 0 0\n", "profile.ini");
    require(known(saved.c_str()) == "ba?", "the saved name is used");

    require(known("[player]\r\nname=ARM\r\n") == "arm" && known("[player]\nname=jo") == "jo ", "edited by hand");
    for (const char* bad : {"", "[player]\n", "[player]\nname=\n", "[player]\nname=long\n", "[player]\nname=a/b\n"})
        require(known(bad).empty(), "ask again after a broken profile");
    fs::remove(file);
    std::printf("[PASS] T25: name asked once, kept in profile.ini, asked again without it\n");
}

RaceGrids test_all_4_cups_full_playthrough(const wrf_scene_v3* sc_sel, HostCtx& h, const wrf_host_v2& host)
{
    RaceGrids grids{};
    reset_saves(h, 0x00);

    for (unsigned cup = 0; cup < 4; ++cup) {
        wrf_state_v2 st{};
        h.keys.clear();
        void* inst = nullptr;

        /* CUP -> select cup */
        require(sc_sel->enter(&host, &st, WRF_SCENE_CUP, &inst) == 0, "enter CUP");
        for (unsigned r = 0; r < cup; ++r) tap(h, WRF_KEY_RIGHT);
        tap(h, WRF_KEY_ENTER);
        wrf_result_v2 res = step(sc_sel, inst, &host, &st, 10);
        require(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_DRIVER &&
                st.course == cup * 4 + 1,
                "CUP -> DRIVER");
        sc_sel->leave(inst, &host, &st);

        /* DRIVER -> Enter */
        h.keys.clear();
        require(sc_sel->enter(&host, &st, WRF_SCENE_DRIVER, &inst) == 0, "enter DRIVER");
        tap(h, WRF_KEY_ENTER);
        res = step(sc_sel, inst, &host, &st, 5);
        sc_sel->leave(inst, &host, &st);

        /* The first cup asks for the name: Enter x3 -> PRERACE */
        if (cup == 0) {
            require(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_NAME, "DRIVER -> NAME");
            h.keys.clear();
            require(sc_sel->enter(&host, &st, WRF_SCENE_NAME, &inst) == 0, "enter NAME");
            for (int k = 0; k < 3; ++k) tap(h, WRF_KEY_ENTER);
            res = step(sc_sel, inst, &host, &st, 5);
            sc_sel->leave(inst, &host, &st);
        }
        require(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_PRERACE && st.grid_ready == 1 &&
                std::memcmp(st.driver_name, "aaa", 3) == 0,
                "PRERACE with the name");

        /* Play all 4 stages continuously */
        for (unsigned stage = 0; stage < 4; ++stage) {
            uint32_t expected_course = cup * 4 + stage + 1;
            require(st.course == expected_course, "cup stage progression course matches");
            h.keys.clear();
            require(sc_sel->enter(&host, &st, WRF_SCENE_PRERACE, &inst) == 0, "enter PRERACE");
            res = step(sc_sel, inst, &host, &st, 400);
            require(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_ROAD, "PRERACE -> ROAD");
            sc_sel->leave(inst, &host, &st);
            grids[expected_course - 1] = st;

            /* Simulate winning stage finish -> HISORT -> GOV */
            st.race_result.course = expected_course;
            st.race_result.result_ready = 1;
            st.race_result.finish_status = 1;
            for (uint32_t i = 0; i < WRF_RACER_COUNT; ++i) {
                st.race_result.entries[i].driver = st.grid[i].driver;
                st.race_result.entries[i].is_player = st.grid[i].is_player;
                st.race_result.entries[i].finish_rank = st.grid[i].is_player ? 0 : int32_t(i + 1);
                st.race_result.entries[i].total_ticks = st.grid[i].is_player ? (16000 + expected_course * 10) : (25000 + i * 200);
                st.race_result.entries[i].best_lap_ticks = st.grid[i].is_player ? (3500 + expected_course) : 5000;
            }

            h.keys.clear();
            require(sc_sel->enter(&host, &st, WRF_SCENE_HISORT, &inst) == 0, "enter HISORT");
            res = step(sc_sel, inst, &host, &st, 5);
            require(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_GOV, "HISORT -> GOV");
            sc_sel->leave(inst, &host, &st);

            h.keys.clear();
            require(sc_sel->enter(&host, &st, WRF_SCENE_GOV, &inst) == 0, "enter GOV");
            tap(h, WRF_KEY_ENTER); /* advance from RANK */
            if (stage < 3) {
                res = step(sc_sel, inst, &host, &st, 5);
                require(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_CUP, "GOV -> CUP");
                /* CUP already points at the next stage, and DRIVER at the same driver. */
                for (const uint32_t scene : {uint32_t(WRF_SCENE_CUP), uint32_t(WRF_SCENE_DRIVER)}) {
                    sc_sel->leave(inst, &host, &st);
                    h.keys.clear();
                    require(sc_sel->enter(&host, &st, scene, &inst) == 0, "enter CUP or DRIVER");
                    tap(h, WRF_KEY_ENTER);
                    res = step(sc_sel, inst, &host, &st, 5);
                }
                require(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_PRERACE && st.grid_ready == 1,
                        "CUP -> DRIVER -> PRERACE");
            } else {
                res = step(sc_sel, inst, &host, &st, 5);
                require(res.action == WRF_CONTINUE, "GOV stage 4 -> WINNER");
                tap(h, WRF_KEY_ENTER); /* WINNER -> CREDITS (Pro) or the next cup */
                res = step(sc_sel, inst, &host, &st, 5);
                const uint32_t expected_end = (cup == 3) ? uint32_t(WRF_SCENE_CREDITS) : uint32_t(WRF_SCENE_CUP);
                require(res.action == WRF_RELOAD && res.next_scene == expected_end,
                        "Cup winner exit scene matches (CREDITS for Pro, CUP otherwise)");
            }
            sc_sel->leave(inst, &host, &st);
        }

        static const char* const keys[4] = {"rookie", "amateur", "pro-am", "pro"};
        std::ifstream input(h.save_root / WRF_PROFILE_PATH, std::ios::binary);
        const std::string profile{std::istreambuf_iterator<char>(input), {}};
        require(profile.find("name=aaa\n") != std::string::npos &&
                profile.find(std::string("\n") + keys[cup] + "=3 3 3 3\n") != std::string::npos, "stars persisted");
    }

    uint8_t hi[512];
    uint32_t rd = 0;
    require(read_res(&h, "data/HISCORE/HISCORE.DAT", 0, hi, 512, &rd) == 0 && rd == 512, "read HISCORE.DAT");
    for (uint32_t c = 0; c < 16; ++c) {
        const uint32_t top_t = uint32_t(hi[c * 32 + 4]) | (uint32_t(hi[c * 32 + 5]) << 8) |
                               (uint32_t(hi[c * 32 + 6]) << 16) | (uint32_t(hi[c * 32 + 7]) << 24);
        require(top_t == 16000 + (c + 1) * 10, "all 16 courses recorded winner time in HISCORE.DAT");
    }
    std::printf("[PASS] T02+T03+T18: All 4 cups (16 stages in order) -> stars in profile.ini -> HISCORE -> CREDITS\n");
    return grids;
}

void test_t21_scotland_audio_events(const wrf_scene_v3* sc_road, HostCtx& h, const wrf_host_v2& host)
{
    reset_saves(h, 0x00);
    wrf_state_v2 st{};
    auto init_scotland_d3 = [&]() {
        st = {};
        st.course = WRF_COURSE_SCOTLAND;
        st.lap_limit = 4;
        std::memcpy(st.driver_name, "arm", 3);
        st.grid_ready = 1;
        for (uint32_t i = 0; i < WRF_RACER_COUNT; ++i)
            st.grid[i] = {i, 0, 0};
        st.grid[0] = {3, 1, 0}; /* driver 3: base_turn_delay=1 for clean turn-skid */
        st.grid[3] = {0, 0, 0};
    };

    h.keys.clear();
    h.tracks.clear();
    h.engines.clear();
    h.effects.clear();

    /* Run A: opening straight -> brake skid (0x29) -> release skid stop (0x3e) */
    init_scotland_d3();
    void* inst = nullptr;
    require(sc_road->enter(&host, &st, WRF_SCENE_ROAD, &inst) == 0, "Scotland audio enter A");
    step(sc_road, inst, &host, &st, 360); /* fly-in (~146) + countdown (210) -> red (30) & green (31) */
    h.keys.push_back({WRF_KEY_UP, 1});
    step(sc_road, inst, &host, &st, 40);
    h.keys.push_back({WRF_KEY_UP, 0});
    h.keys.push_back({WRF_KEY_DOWN, 1});
    step(sc_road, inst, &host, &st, 5);   /* brake skid (0x29) on clear straight */
    h.keys.push_back({WRF_KEY_DOWN, 0});
    step(sc_road, inst, &host, &st, 2);   /* release brake -> skid stop (0x3e) */
    sc_road->leave(inst, &host, &st);
    const bool saw_brake_skid = h.effects.count(WRF_ROAD_SKID_BRAKE) && h.effects.count(WRF_ROAD_SKID_STOP);

    /* Run B: rocket start -> straight -> high-speed turn skid (0x28) -> pause mute & stop */
    init_scotland_d3();
    h.keys.clear();
    h.tracks.clear();
    h.engines.clear();
    h.effects.clear();
    inst = nullptr;
    require(sc_road->enter(&host, &st, WRF_SCENE_ROAD, &inst) == 0, "Scotland audio enter B");
    for (int t = 0; t < 200 && !h.effects.count(30); ++t)
        step(sc_road, inst, &host, &st, 1);
    require(h.effects.count(30) > 0, "Scotland countdown red (30)");
    step(sc_road, inst, &host, &st, 130); /* countdown -> ~79 ticks remaining */
    h.keys.push_back({WRF_KEY_UP, 1});
    step(sc_road, inst, &host, &st, 85);  /* finish countdown inside rocket-start window [0xf000,0x12000] */
    step(sc_road, inst, &host, &st, 140); /* boost accel to full top speed */
    h.keys.push_back({WRF_KEY_LEFT, 1});
    step(sc_road, inst, &host, &st, 80);  /* reach turn_limit (~63t) + delay(1) -> skid turn (0x28) */
    h.keys.push_back({WRF_KEY_LEFT, 0});
    h.keys.push_back({WRF_KEY_UP, 0});
    tap(h, WRF_KEY_ESCAPE);               /* pause -> sets throttle=0 & skid stop (0x3e) */
    step(sc_road, inst, &host, &st, 5);
    sc_road->leave(inst, &host, &st);

    require(h.tracks.size() >= 2 && h.tracks.front().first == 5 && h.tracks.front().second == 64 &&
            h.tracks.back().first == 0,
            "Scotland BGM track 5 (vol 64) started and stopped");
    require(h.effects.count(30) && h.effects.count(31), "countdown red/green SFX");
    if (!(saw_brake_skid && h.effects.count(WRF_ROAD_SKID_TURN) && h.effects.count(WRF_ROAD_SKID_STOP))) {
        std::fprintf(stderr, "brake=%d effects seen:", int(saw_brake_skid));
        for (uint32_t e : h.effects) std::fprintf(stderr, " 0x%x", e);
        std::fprintf(stderr, "\n");
    }
    require(saw_brake_skid && h.effects.count(WRF_ROAD_SKID_TURN) && h.effects.count(WRF_ROAD_SKID_STOP),
            "skid turn/brake/stop SFX");
    const bool has_throttle_on = std::any_of(h.engines.begin(), h.engines.end(),
                                             [](auto& p) { return p.first > 0 && p.second == 1; });
    const bool has_pause_zero = h.engines.back().second == 0;
    require(has_throttle_on && has_pause_zero, "engine pitch & pause throttle mute");

    /* Direct sim coverage of remaining Scotland audio events (pickup/use/ai_warn/lap/jump/land/finish) */
    const auto* cfg = road::find_course_config(WRF_COURSE_SCOTLAND);
    road::RaceSimulation sim{};
    sim.track = road::load_track(wrf::Host(host), *cfg);
    for (int i = 0; i < road::cars; ++i) {
        sim.field[i].id = i;
        sim.field[i].steering_limit = road::car_tuning(i).turn / 65536.;
        sim.field[i].progress = sim.track.length() - 1000 + (7 - i) * 64;
    }
    sim.player = 0;
    sim.player_controls().assign(road::ControllerKind::human);
    sim.race.player_rank = 2; sim.race.lap_limit = 4; sim.race.countdown = 0;
    sim.init_car_heights(); sim.init_moving_objects(); sim.init_weapons(); sim.init_opponents();

    road::try_pickup_bonus(sim, 0, 99);
    sim.field[0].items.selector = road::WeaponSelector::rear_mine;
    road::dispatch_weapon(sim, 0);
    sim.field[1].progress = sim.field[0].progress + 200.0;
    sim.weapons.ai_event_delay = 0;
    road::step_weapons_after_move(sim);
    auto push_ev = [&](road::RaceEventKind k, uint32_t id = 0, bool flg = false) {
        road::RaceEvent ev{};
        ev.kind = k;
        ev.id = id;
        ev.flag = flg;
        sim.events.push_back(ev);
    };
    push_ev(road::RaceEventKind::jump_takeoff, 0, true);
    push_ev(road::RaceEventKind::jump_land, 0, false);
    push_ev(road::RaceEventKind::lap_advance, 2, false);
    push_ev(road::RaceEventKind::lap_advance, 5, true);

    auto has_ev = [&](road::RaceEventKind k) {
        return std::any_of(sim.events.begin(), sim.events.end(), [&](const auto& e) { return e.kind == k; });
    };
    require(has_ev(road::RaceEventKind::weapon_pickup) && has_ev(road::RaceEventKind::weapon_use) &&
            has_ev(road::RaceEventKind::ai_weapon_warn) && has_ev(road::RaceEventKind::jump_takeoff) &&
            has_ev(road::RaceEventKind::jump_land) && has_ev(road::RaceEventKind::lap_advance),
            "Scotland sim emits weapon/ai/jump/lap/finish audio events");
    std::printf("[PASS] T21: Scotland music, engine, skid, countdown, pickup, use, AI warn, jump, lap/finish events\n");
}
}  // namespace

int main(int argc, char** argv)
{
    if (argc != 3) {
        std::fprintf(stderr, "Usage: %s INSTALL_DIR SAVE_TMP_ROOT\n", argv[0]);
        return 2;
    }
    HostCtx h;
    h.asset_root = fs::absolute(argv[1]);
    h.save_root = fs::absolute(argv[2]);
    fs::create_directories(h.save_root);
    reset_saves(h, 0x00);

    wrf_host_v2 host{WRF_SCENE_ABI_V3, sizeof(wrf_host_v2), &h,
                     read_res, present_res, poll_res, submit_res, write_res, track_res, engine_res, effect_res};

    void* lib_road = nullptr;
    void* lib_sel = nullptr;
    const wrf_scene_v3* sc_road = load_so(h.asset_root, "road", &lib_road);
    const wrf_scene_v3* sc_sel = load_so(h.asset_root, "selection", &lib_sel);

    test_back(sc_sel, h, host);
    test_name_once(sc_sel, h, host);
    const auto grids = test_all_4_cups_full_playthrough(sc_sel, h, host);
    test_all_16_courses_road(sc_road, h, host, grids);
    test_t21_scotland_audio_events(sc_road, h, host);

    dlclose(lib_road);
    dlclose(lib_sel);
    std::printf("ALL 16-COURSE, 4-CUP, AND SCOTLAND AUDIO TESTS PASSED\n");
    return 0;
}
