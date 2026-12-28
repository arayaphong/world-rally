// Play every scene with a fixed input and write down everything the host can see:
//   scene_trace GAME GROUP OUTPUT [pixel|save|effect|wheel|measure]
// One line per tick holds the picture, the shared state, the result and every other host call.
// scripts/verify_scenes_match.py compares the lines of two builds. "pixel", "save" and "effect"
// spoil one pixel, one saved byte or one sound, and "wheel" turns the wheel 1% less, to
// prove that the comparison notices.
#include "module_abi.h"
#include "scene_ids.h"
#include <algorithm>
#include <array>
#include <chrono>
#include <cctype>
#include <cinttypes>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <deque>
#include <dlfcn.h>
#include <fstream>
#include <initializer_list>
#include <iterator>
#include <malloc.h>
#include <map>
#include <new>
#include <random>
#include <set>
#include <stdexcept>
#include <string>
#include <vector>
#include <zlib.h>

// "memory" lets a scene run out of memory at every allocation in turn. This operator new also
// serves the modules. Allocations of the host callbacks do not count.
static bool in_scene;
static int allocations_left = -1;

[[gnu::noinline]] void* operator new(std::size_t size)
{
    if (in_scene && allocations_left >= 0 && allocations_left-- == 0) throw std::bad_alloc();
    if (void* at = std::malloc(size ? size : 1)) return at;
    throw std::bad_alloc();
}
[[gnu::noinline]] void operator delete(void* at) noexcept { std::free(at); }
[[gnu::noinline]] void operator delete(void* at, std::size_t) noexcept { std::free(at); }

namespace {
// Time and heap of the scenes themselves, for scripts/measure_scenes.py.
using Clock = std::chrono::steady_clock;
Clock::duration scene_time{};
Clock::time_point scene_since;
std::size_t scene_heap;

struct InScene {
    explicit InScene(bool inside) : before(in_scene) { change(inside); }
    ~InScene() { change(before); }
    const bool before;

    static void change(bool inside)
    {
        const auto now = Clock::now();
        if (in_scene) scene_time += now - scene_since;
        scene_since = now;
        in_scene = inside;
    }
};

using Bytes = std::vector<std::uint8_t>;
const std::string setup_path = "data/SETUP/SETUP.CFG", scores_path = "data/HISCORE/HISCORE.DAT",
                  profile_path = "data/profile.ini";

struct Hash {
    std::uint64_t value = 0xcbf29ce484222325u;
    void add(std::uint64_t word) { value = (value ^ word) * 0x100000001b3u; value ^= value >> 29; }
    void bytes(const std::uint8_t* at, std::size_t size)
    {
        for (; size >= 8; at += 8, size -= 8) {
            std::uint64_t word;
            std::memcpy(&word, at, 8);
            add(word);
        }
        while (size--) add(*at++);
    }
};

enum class Damage { none, missing, error, truncated, bad_checksum, true_colour, other_picture, oversized, count };
enum class Call { none, present, poll, write, track, effect, volume, engine, steering, rumble, menu };

class Player {
public:
    Player(std::string root, const std::string& output, std::string spoil)
        : game(std::move(root)), spoil(std::move(spoil)), out(std::fopen(output.c_str(), "w"))
    {
        if (!out) throw std::runtime_error("cannot write " + output);
        front = load("front");
        selection = load("selection");
        road = load("road");
        auto& base = host.base.base.base.base.base;
        base = {WRF_SCENE_ABI_V3, sizeof host, this, read, present, poll, pcm, write, track, engine, effect};
        host.base.base.base.set_effect_volume = volume;
        host.base.base.read_steering = steering;
        host.base.rumble = rumble;
        host.set_menu_open = menu_open;
    }
    ~Player()
    {
        leave();
        drop_resources();
        std::fclose(out);
    }
    Player(const Player&) = delete;
    Player& operator=(const Player&) = delete;

    wrf_state_v2 state{};
    wrf_result_v2 result{};
    std::map<std::string, Bytes> saves;
    std::set<std::string> paths; // read by the last enter
    std::string damaged_path;
    Damage damage = Damage::none;
    Call failing_call = Call::none;
    int calls_before_failure = 0;
    std::int32_t wheel = 0;
    // ROAD can keep its files between races, and draw once for several ticks. 0 calls update instead.
    bool keep_resources = false;
    int ticks_per_picture = 0;

    // A new scenario starts without saves, except the retail settings of the game.
    void start(const std::string& name)
    {
        leave();
        std::fprintf(out, "== %s\n", name.c_str());
        state = {};
        saves.clear();
        keys.clear();
        host.base.base.base.base = {host.base.base.base.base.base, {}};
        offer(sizeof host);
        damage = Damage::none;
        failing_call = Call::none;
        wheel = 0;
        keep_resources = false;
        ticks_per_picture = 0;
        drop_resources();
    }
    // A host of an older version ends after fewer callbacks.
    void offer(std::size_t size) { host.base.base.base.base.base.struct_size = std::uint32_t(size); }
    const std::string& root() const { return game; }
    void hold(unsigned key) { host.base.base.base.base.held[key] = 1; }

    bool enter(std::uint32_t scene)
    {
        leave();
        paths.clear();
        module = scene == WRF_SCENE_ROAD || scene == WRF_SCENE_ROLLING      ? road
                 : scene <= WRF_SCENE_HISCORE || scene == WRF_SCENE_CREDITS ? front
                                                                            : selection;
        ticks_without_picture = 0;
        const auto heap = mallinfo2().uordblks + mallinfo2().hblkhd;
        int status;
        {
            const InScene scene_code(true);
            const auto* services = &host.base.base.base.base.base;
            status = keep_resources ? drawing().base.enter_cached(services, &state, scene, &instance, &resources)
                                    : module->enter(services, &state, scene, &instance);
        }
        const auto held = mallinfo2().uordblks + mallinfo2().hblkhd;
        if (held > heap) scene_heap = std::max(scene_heap, held - heap);
        // The number of an error is for the log. What counts is that the scene stops.
        std::fprintf(out, "enter %u: %s %d", scene, status ? "fails" : "ok", instance != nullptr);
        line();
        result = {};
        return !status;
    }
    void leave()
    {
        if (!instance) return;
        module->leave(instance, &host.base.base.base.base.base, &state);
        instance = nullptr;
        std::fprintf(out, "leave");
        line();
    }

    // Returns whether the scene goes on.
    bool tick()
    {
        int status;
        {
            const InScene scene_code(true);
            const auto* services = &host.base.base.base.base.base;
            if (ticks_per_picture) {
                result = {UINT32_MAX, 0};
                status = drawing().advance(instance, services, &state, &result);
                if (!status && (++ticks_without_picture == ticks_per_picture || result.action != WRF_CONTINUE)) {
                    ticks_without_picture = 0;
                    status = drawing().render(instance, services);
                }
            } else {
                status = module->update(instance, services, &state, &result);
            }
        }
        ++tick_count;
        if (status) std::fprintf(out, "fails"); // the host ignores the result then
        else std::fprintf(out, "%u", result.action);
        if (!status && result.action != WRF_CONTINUE) std::fprintf(out, " -> %u", result.next_scene);
        line();
        if (status) leave();
        return !status && result.action == WRF_CONTINUE;
    }
    bool ticks(int count)
    {
        while (count-- > 0)
            if (!tick()) return false;
        return true;
    }
    void event(unsigned key, unsigned pressed) { keys.push_back({wrf_key(key), std::uint8_t(pressed)}); }
    bool tap(unsigned key, int wait = 1)
    {
        event(key, 1);
        event(key, 0);
        return ticks(wait);
    }
    bool type(std::initializer_list<unsigned> list, int wait = 1)
    {
        for (const auto key : list)
            if (!tap(key, wait)) return false;
        return true;
    }

private:
    std::string game, spoil;
    std::FILE* out;
    const wrf_scene_v3 *front, *selection, *road, *module{};
    void *instance{}, *resources{};
    int ticks_without_picture = 0, tick_count = 0;
    wrf_host_with_menu host{};
    std::deque<wrf_key_event> keys;
    std::string events;

    const wrf_scene_v3* load(const std::string& name)
    {
        void* library = dlopen((game + "/modules/" + name + ".so").c_str(), RTLD_NOW | RTLD_LOCAL);
        if (!library) throw std::runtime_error(dlerror());
        const auto get = reinterpret_cast<const wrf_scene_v3* (*)()>(dlsym(library, "wrf_get_scene"));
        if (!get) throw std::runtime_error("no wrf_get_scene in " + name);
        return get();
    }

    // ROAD with its optional functions.
    const wrf_scene_with_render& drawing() const
    {
        if (module->struct_size < sizeof(wrf_scene_with_render)) throw std::runtime_error("the scene cannot draw separately");
        return *reinterpret_cast<const wrf_scene_with_render*>(module);
    }
    void drop_resources()
    {
        if (resources) reinterpret_cast<const wrf_scene_with_render*>(road)->base.release_resources(resources);
        resources = nullptr;
    }

    void line()
    {
        Hash hash;
        for (const auto& row : state.grid) hash.add(row.driver), hash.add(row.is_player), hash.add(row.alternate_color);
        hash.add(state.course), hash.add(state.lap_limit);
        hash.bytes(reinterpret_cast<const std::uint8_t*>(state.driver_name), sizeof state.driver_name);
        hash.add(state.grid_ready), hash.add(state.skip_setup), hash.add(state.fade_in_menu);
        const auto& race = state.race_result;
        for (const auto& row : race.entries) {
            hash.add(row.driver), hash.add(std::uint32_t(row.finish_rank)), hash.add(row.total_ticks);
            hash.add(row.best_lap_ticks), hash.add(row.is_player), hash.add(row.alternate_color);
        }
        hash.add(race.course), hash.add(race.result_ready), hash.add(race.finish_status);
        hash.add(state.attract_index), hash.add(state.rolling_index);
        std::fprintf(out, " course=%u state=%016" PRIx64 "%s\n", state.course, hash.value, events.c_str());
        events.clear();
    }
    void damage_file(Bytes& data, Damage damage) const
    {
        const bool png = data.size() > 33 && data[1] == 'P';
        if (damage == Damage::truncated) data.resize(data.size() / 2);
        if (damage == Damage::oversized) data.resize((png ? 2100 : 1100) * 1024); // more than the game reads of a picture
        if (damage == Damage::bad_checksum && png) data[29] ^= 1;
        if (damage == Damage::true_colour && png) {
            data[25] = 2; // the colour type in the header, which ends with a checksum
            const auto sum = crc32(0, data.data() + 12, 17);
            for (int i = 0; i < 4; ++i) data[29 + i] = std::uint8_t(sum >> (24 - 8 * i));
        }
        if (damage == Damage::other_picture && png) {
            std::ifstream file(game + "/assets/HISCORE/PORT16.png", std::ios::binary);
            data = Bytes(std::istreambuf_iterator<char>(file), {});
        }
    }
    template <class... T> void note(const char* format, T... values)
    {
        char text[160];
        std::snprintf(text, sizeof text, format, values...);
        events += text;
    }
    bool fails(Call call) { return call == failing_call && calls_before_failure-- == 0; }

    static Player& self(void* context) { return *static_cast<Player*>(context); }
    static std::int32_t read(void* context, const char* path, std::uint64_t offset, std::uint8_t* to,
                             std::uint32_t capacity, std::uint32_t* count)
    {
        const InScene host(false);
        auto& p = self(context);
        *count = 0;
        p.paths.insert(path);
        const auto damage = path == p.damaged_path ? p.damage : Damage::none;
        if (damage == Damage::missing) return -2;
        if (damage == Damage::error) return -1;
        // Files do not change while the program runs.
        static std::map<std::string, Bytes> files;
        const auto saved = p.saves.find(path);
        if (saved == p.saves.end() && !files.count(path)) {
            std::ifstream file(p.game + "/" + path, std::ios::binary);
            if (!file) return -2;
            files[path] = Bytes(std::istreambuf_iterator<char>(file), {});
        }
        Bytes changed;
        const Bytes* data = saved == p.saves.end() ? &files[path] : &saved->second;
        if (damage != Damage::none) {
            changed = *data;
            p.damage_file(changed, damage);
            data = &changed;
        }
        if (offset >= data->size() || !capacity) return 0;
        *count = std::uint32_t(std::min<std::uint64_t>(capacity, data->size() - offset));
        std::memcpy(to, data->data() + offset, *count);
        return 0;
    }
    static std::int32_t present(void* context, const std::uint8_t* pixels, const std::uint8_t* palette)
    {
        const InScene host(false);
        auto& p = self(context);
        Hash hash;
        hash.bytes(pixels, WRF_FRAME_WIDTH * WRF_FRAME_HEIGHT);
        hash.bytes(palette, WRF_PALETTE_BYTES);
        if (p.spoil == "pixel") {
            Bytes other(pixels, pixels + WRF_FRAME_WIDTH * WRF_FRAME_HEIGHT);
            other[WRF_FRAME_WIDTH * 100 + 160] ^= 1;
            hash = {};
            hash.bytes(other.data(), other.size());
            hash.bytes(palette, WRF_PALETTE_BYTES);
            p.spoil.clear();
        }
        p.note(" picture=%016" PRIx64, hash.value);
        return p.fails(Call::present) ? 5 : 0;
    }
    static std::int32_t poll(void* context, wrf_key_event* event)
    {
        const InScene host(false);
        auto& p = self(context);
        *event = {WRF_KEY_NONE, 0};
        if (p.fails(Call::poll)) return 6;
        if (p.keys.empty()) return 0;
        *event = p.keys.front();
        p.keys.pop_front();
        if (event->key < WRF_KEY_COUNT) p.host.base.base.base.base.held[event->key] = event->pressed;
        return 0;
    }
    static std::int32_t write(void* context, const char* path, const std::uint8_t* data, std::uint32_t size)
    {
        const InScene host(false);
        auto& p = self(context);
        if (p.fails(Call::write)) {
            p.note(" write-fails=%s", path);
            return 7;
        }
        auto& file = p.saves[path] = Bytes(data, data + size);
        if (p.spoil == "save") {
            file.back() ^= 1;
            p.spoil.clear();
        }
        Hash hash;
        hash.bytes(file.data(), file.size());
        p.note(" write=%s:%u:%016" PRIx64, path, size, hash.value);
        return 0;
    }
    static std::int32_t track(void* context, std::uint32_t number, std::uint32_t volume)
    {
        const InScene host(false);
        self(context).note(" track=%u:%u", number, volume);
        return self(context).fails(Call::track) ? 8 : 0;
    }
    static std::int32_t engine(void* context, std::uint32_t speed, std::uint32_t throttle)
    {
        const InScene host(false);
        self(context).note(" engine=%u:%u", speed, throttle);
        return self(context).fails(Call::engine) ? 11 : 0;
    }
    static std::int32_t effect(void* context, std::uint32_t number)
    {
        const InScene host(false);
        if (self(context).spoil == "effect" && self(context).tick_count > 500) {
            self(context).spoil.clear();
            ++number;
        }
        self(context).note(" effect=%u", number);
        return self(context).fails(Call::effect) ? 9 : 0;
    }
    static std::int32_t volume(void* context, std::uint32_t percent)
    {
        const InScene host(false);
        self(context).note(" volume=%u", percent);
        return self(context).fails(Call::volume) ? 10 : 0;
    }
    static std::int32_t rumble(void* context, std::uint32_t percent)
    {
        const InScene host(false);
        self(context).note(" rumble=%u", percent);
        return self(context).fails(Call::rumble) ? 12 : 0;
    }
    static std::int32_t menu_open(void* context, std::uint32_t open)
    {
        const InScene host(false);
        self(context).note(" menu=%u", open);
        return self(context).fails(Call::menu) ? 13 : 0;
    }
    static std::int32_t pcm(void* context, std::uint32_t rate, const std::uint8_t*, std::uint32_t count)
    {
        const InScene host(false);
        self(context).note(" pcm=%u:%u", rate, count);
        return 0;
    }
    static std::int32_t steering(void* context, std::int32_t* position)
    {
        const InScene host(false);
        auto& p = self(context);
        *position = p.wheel;
        // One tick is not enough: the wheel is only a goal, and the car soon steers the same way again.
        if (p.spoil == "wheel") *position -= p.wheel / 100;
        return p.fails(Call::steering) ? 14 : 0;
    }
};

Bytes text(const std::string& s) { return Bytes(s.begin(), s.end()); }

// Every cup with the stars of its four stages.
std::string profile(std::array<const char*, 4> stars, const char* name = "arm")
{
    std::string s = "[player]\nname=" + std::string(name) + "\n";
    const char* const cups[] = {"rookie", "amateur", "pro-am", "pro"};
    for (int i = 0; i < 4; ++i) s += std::string(cups[i]) + "=" + stars[i] + "\n";
    return s;
}
const std::vector<std::string> profiles = {
    "",
    profile({"0 0 0 0", "0 0 0 0", "0 0 0 0", "0 0 0 0"}),
    profile({"3 0 0 0", "0 0 0 0", "0 0 0 0", "0 0 0 0"}),
    profile({"1 1 1 1", "0 0 0 0", "0 0 0 0", "0 0 0 0"}),
    profile({"2 2 2 1", "0 0 0 0", "0 0 0 0", "0 0 0 0"}),
    profile({"2 2 2 2", "1 2 1 0", "0 0 0 0", "0 0 0 0"}),
    profile({"3 3 3 3", "1 1 2 2", "1 1 0 0", "0 0 0 0"}),
    profile({"3 3 3 3", "3 3 3 3", "1 1 1 1", "3 2 1 0"}, "a-1"),
    profile({"3 3 3 3", "3 3 3 3", "3 3 3 3", "1 2 3 3"}, "zzz"),
    "[player]\nname=long\nrookie=9 1 1 1\namateur=1 1\n\nnonsense",
};

// The race that ROAD would report, with the player at the given place.
void finish_race(Player& p, int rank, bool lost, unsigned ticks)
{
    auto& race = p.state.race_result;
    race = {};
    race.course = p.state.course;
    race.result_ready = 1;
    race.finish_status = lost ? 2 : 1;
    int other = 0;
    for (unsigned i = 0; i < WRF_RACER_COUNT; ++i) {
        const auto& row = p.state.grid[i];
        auto& entry = race.entries[i];
        entry.driver = row.driver;
        entry.is_player = row.is_player;
        entry.alternate_color = row.alternate_color;
        if (row.is_player) entry.finish_rank = lost ? -1 : rank;
        else entry.finish_rank = other + (!lost && other >= rank), ++other;
        if (entry.finish_rank >= 0) entry.total_ticks = ticks + 137 * unsigned(entry.finish_rank);
        entry.best_lap_ticks = ticks / 5 + 11 * i;
    }
}

void line_up(Player& p, unsigned course, unsigned driver)
{
    p.state.course = course;
    p.state.lap_limit = 4;
    p.state.grid_ready = 1;
    std::memcpy(p.state.driver_name, "arm", 3);
    for (unsigned i = 0; i < WRF_RACER_COUNT; ++i) {
        const unsigned id = (driver + i + 1) % WRF_RACER_COUNT;
        p.state.grid[i] = {id, id == driver, id == driver};
    }
}

void intro(Player& p)
{
    p.start("boot");
    p.state.skip_setup = 1;
    if (p.enter(WRF_SCENE_SETUP)) p.ticks(2);
    for (const unsigned scene : {WRF_SCENE_FADE, WRF_SCENE_SPLIT, WRF_SCENE_BIGI, WRF_SCENE_CREDITS, WRF_SCENE_HISCORE}) {
        p.start("whole scene " + std::to_string(scene));
        if (p.enter(scene)) p.ticks(12000);
        for (const int wait : {0, 1, 40, 150, 333, 700, 1500})
            for (const unsigned key : {WRF_KEY_ENTER, WRF_KEY_SPACE, WRF_KEY_ESCAPE, WRF_KEY_DOWN}) {
                p.start("scene " + std::to_string(scene) + " key " + std::to_string(key) + " after " + std::to_string(wait));
                if (p.enter(scene) && p.ticks(wait) && p.tap(key, 90)) p.tap(key, 90);
            }
    }
    p.start("high scores of a player");
    Bytes scores(512);
    for (unsigned i = 0; i < scores.size(); ++i) scores[i] = std::uint8_t(i % 8 ? i % 8 < 4 ? 'a' + i % 26 : i % 8 < 6 ? i * 7 : 0 : i / 8 % 8);
    p.saves[scores_path] = scores;
    if (p.enter(WRF_SCENE_HISCORE)) p.ticks(4000);
    for (const unsigned size : {0u, 8u, 511u, 513u}) {
        p.start("high scores of " + std::to_string(size) + " bytes");
        p.saves[scores_path] = Bytes(size, 200);
        if (p.enter(WRF_SCENE_HISCORE)) p.ticks(300);
    }

    p.start("START demonstrations");
    for (int i = 0; i < 9; ++i)
        if (p.enter(WRF_SCENE_START)) p.ticks(900);
    for (int item = 0; item < 5; ++item)
        for (const unsigned key : {WRF_KEY_ENTER, WRF_KEY_SPACE, WRF_KEY_ESCAPE}) {
            p.start("START item " + std::to_string(item) + " key " + std::to_string(key));
            p.state.fade_in_menu = item % 2;
            if (!p.enter(WRF_SCENE_START)) continue;
            for (int i = 0; i < item; ++i) p.tap(item == 4 ? WRF_KEY_UP : WRF_KEY_DOWN, 20);
            p.tap(key, 60);
        }
}

// Visit every row of every page. A page opens and closes with the same number of steps.
void setup(Player& p)
{
    const unsigned ok = WRF_KEY_ENTER, down = WRF_KEY_DOWN;
    for (int row = 0; row < 8; ++row)
        for (int inner = 0; inner < 9; ++inner)
            for (const unsigned change : {WRF_KEY_LEFT, WRF_KEY_RIGHT, WRF_KEY_ENTER, WRF_KEY_ESCAPE}) {
                p.start("SETUP " + std::to_string(row) + "." + std::to_string(inner) + " key " + std::to_string(change));
                if (!p.enter(WRF_SCENE_SETUP)) continue;
                bool open = true;
                for (int i = 0; open && i < row; ++i) open = p.tap(down);
                open = open && p.tap(ok);
                for (int i = 0; open && i < inner; ++i) open = p.tap(down);
                open = open && p.tap(change) && p.tap(change) && p.tap(WRF_KEY_G) && p.tap(WRF_PAD_LB);
                for (int i = 0; open && i < 12; ++i) open = p.tap(down) && p.tap(ok);
                for (int i = 0; open && i < 8; ++i) open = p.tap(WRF_KEY_UP) && p.tap(ok);
            }
    // Random keys and buttons in SETUP alone, on top of settings with the sound off.
    std::mt19937 random(7);
    p.start("SETUP random");
    for (int round = 0; round < 60; ++round) {
        if (round % 6 == 0) {
            Bytes cfg(68);
            cfg[0] = 11;
            for (int i = 0; i < 6; ++i) cfg[13 + i] = cfg[21 + i] = std::uint8_t("\x48\x50\x4b\x4d\x1c\x36"[i]);
            p.saves[setup_path] = cfg;
        }
        if (!p.enter(WRF_SCENE_SETUP)) break;
        static const unsigned pad[] = {WRF_PAD_UP, WRF_PAD_DOWN, WRF_PAD_DOWN, WRF_PAD_LEFT, WRF_PAD_RIGHT, WRF_PAD_A, WRF_PAD_A,
                                       WRF_PAD_X, WRF_PAD_LB, WRF_PAD_RB, WRF_PAD_Y, WRF_PAD_B};
        for (int i = 0; i < 160; ++i) {
            const unsigned button = pad[random() % std::size(pad)];
            const bool keyboard = random() % 8 == 0;
            if (!p.tap(keyboard ? 1 + random() % (WRF_KEY_COUNT - 1) : button)) break;
        }
    }
    for (const unsigned button : {WRF_PAD_START, WRF_PAD_X, WRF_PAD_RB}) {
        p.start("SETUP.CFG with button " + std::to_string(button));
        Bytes cfg(68);
        cfg[0] = 11;
        const unsigned rows[] = {button, WRF_PAD_X, 0xff, 0xff};
        std::copy(std::begin(rows), std::end(rows), cfg.begin() + 29);
        p.saves[setup_path] = cfg;
        if (p.enter(WRF_SCENE_SETUP)) p.ticks(3);
    }
    for (const int size : {0, 10, 67, 68, 69})
        for (const int version : {11, 12}) {
            p.start("SETUP.CFG " + std::to_string(size) + " version " + std::to_string(version));
            Bytes cfg(size);
            if (size) cfg[0] = std::uint8_t(version);
            p.saves[setup_path] = cfg;
            for (const unsigned scene : {WRF_SCENE_SETUP, WRF_SCENE_CUP})
                if (p.enter(scene)) p.ticks(3);
        }
}

void selection(Player& p)
{
    for (std::size_t i = 0; i < profiles.size(); ++i)
        for (unsigned course = 0; course <= WRF_COURSE_COUNT; ++course) {
            p.start("SELECT CUP profile " + std::to_string(i) + " course " + std::to_string(course));
            if (i) p.saves[profile_path] = text(profiles[i]);
            p.state.course = course;
            if (p.enter(WRF_SCENE_CUP) && p.ticks(17)) p.tap(WRF_KEY_ENTER, 3);
        }
    for (const unsigned mask : {1u, 2u, 5u, 7u, 15u}) {
        p.start("cups won in SETUP.CFG " + std::to_string(mask));
        Bytes cfg(68);
        cfg[0] = 11, cfg[1] = 33, cfg[10] = 200, cfg[11] = 8, cfg[12] = 70, cfg[0x39] = std::uint8_t(mask);
        p.saves[setup_path] = cfg;
        if (p.enter(WRF_SCENE_CUP))
            for (int cup = 0; cup < 5; ++cup) p.type({WRF_KEY_DOWN, WRF_KEY_DOWN, WRF_KEY_UP, WRF_KEY_RIGHT}, 5);
    }
    p.start("cheat");
    if (p.enter(WRF_SCENE_CUP)) {
        p.type({WRF_KEY_R, WRF_KEY_F, WRF_KEY_R, WRF_KEY_F, WRF_KEY_T, WRF_KEY_O, WRF_KEY_S, WRF_KEY_C, WRF_KEY_A, WRF_KEY_N, WRF_KEY_A}, 2);
        p.type({WRF_KEY_LEFT, WRF_KEY_DOWN, WRF_KEY_ENTER, WRF_KEY_UP, WRF_KEY_ENTER}, 4);
    }
    for (unsigned driver = 0; driver < WRF_RACER_COUNT; ++driver)
        for (const bool named : {false, true}) {
            p.start("driver " + std::to_string(driver) + (named ? " named" : ""));
            if (named) p.saves[profile_path] = text(profiles[1]);
            if (driver % 2) line_up(p, 3, 7 - driver);
            else p.state.course = 3;
            if (!p.enter(WRF_SCENE_DRIVER)) continue;
            for (unsigned i = 0; i < driver; ++i) p.tap(driver % 3 ? WRF_KEY_LEFT : WRF_KEY_RIGHT, i % 2 ? 40 : 7);
            p.ticks(30);
            if (p.tap(WRF_KEY_ENTER, 4) || p.result.next_scene != WRF_SCENE_NAME || !p.enter(WRF_SCENE_NAME)) continue;
            for (unsigned slot = 0; slot < 3; ++slot) {
                for (unsigned i = 0; i < 9 * slot + driver; ++i)
                    if (!p.tap(slot % 2 ? WRF_KEY_LEFT : WRF_KEY_RIGHT, 3)) break;
                if (!p.tap(WRF_KEY_ENTER, 12)) break;
            }
        }
    for (const unsigned scene : {WRF_SCENE_CUP, WRF_SCENE_DRIVER, WRF_SCENE_NAME}) {
        p.start("Escape in scene " + std::to_string(scene));
        line_up(p, 5, 6);
        if (p.enter(scene) && p.ticks(4)) p.tap(WRF_KEY_ESCAPE, 2);
    }
    p.start("no driver");
    if (p.enter(WRF_SCENE_PRERACE)) p.tick();
    for (unsigned course = 1; course <= WRF_COURSE_COUNT; ++course) {
        p.start("PRERACE " + std::to_string(course));
        line_up(p, course, course % 8);
        if (p.enter(WRF_SCENE_PRERACE)) p.ticks(600);
    }
}

// Every place in every stage, and after it the page that the game shows next.
void results(Player& p)
{
    for (std::size_t i = 1; i < profiles.size(); ++i)
        for (unsigned course = 1; course <= WRF_COURSE_COUNT; ++course)
            for (const int rank : {0, 1, 2, 3, 7, -1}) {
                p.start("profile " + std::to_string(i) + " course " + std::to_string(course) + " rank " + std::to_string(rank));
                p.saves[profile_path] = text(profiles[i]);
                line_up(p, course, (course + unsigned(rank + 1)) % 8);
                finish_race(p, rank, rank < 0, 9000 + 1500 * course);
                if (!p.enter(WRF_SCENE_HISORT) || p.tick() || !p.enter(WRF_SCENE_GOV)) continue;
                const bool wait = rank == 0 && course % 4 == 0;
                if (wait ? !p.ticks(3000) : p.ticks(3) && !p.tap(WRF_KEY_ENTER, 12)) continue;
                p.tap(course % 2 ? WRF_KEY_ESCAPE : WRF_KEY_SPACE, 3);
            }
    for (const char* const name : {"\0\0\0", "A/z", "? !"}) {
        p.start("player with an unusual name");
        line_up(p, 7, 3);
        std::memcpy(p.state.driver_name, name, sizeof p.state.driver_name);
        finish_race(p, 0, false, 5000);
        if (p.enter(WRF_SCENE_HISORT) && !p.tick() && p.enter(WRF_SCENE_GOV)) p.ticks(5);
    }
    p.start("race without a result");
    line_up(p, 2, 4);
    if (p.enter(WRF_SCENE_HISORT)) p.tick();
    if (p.enter(WRF_SCENE_GOV)) p.ticks(5);
    for (const unsigned size : {0u, 100u, 512u}) {
        p.start("scores of " + std::to_string(size) + " bytes");
        p.saves[scores_path] = Bytes(size, 9);
        line_up(p, 6, 2);
        finish_race(p, 1, false, 20000);
        if (p.enter(WRF_SCENE_HISORT)) p.tick();
    }
}

void prepare(Player& p, unsigned scene)
{
    p.saves[profile_path] = text(profiles[scene == WRF_SCENE_DRIVER ? 0 : 8]);
    line_up(p, 16, 5);
    if (scene == WRF_SCENE_HISORT || scene == WRF_SCENE_GOV) finish_race(p, 0, false, 8000);
}

// Damaged files and host calls that fail must end the same way.
void faults(Player& p)
{
    p.start("unknown scene");
    if (p.enter(WRF_SCENE_ROLLING)) p.tick();
    for (unsigned scene = 0; scene <= WRF_SCENE_CREDITS; ++scene) {
        if (scene == WRF_SCENE_ROAD) continue;
        const auto name = "scene " + std::to_string(scene) + " ";
        p.start(name + "paths");
        prepare(p, scene);
        if (!p.enter(scene)) throw std::runtime_error(name + "does not start");
        auto paths = p.paths;
        // The C++17 build read these fonts without using them.
        if (scene == WRF_SCENE_DRIVER) paths.erase("assets/DATA/FONT8X82.png");
        if (scene == WRF_SCENE_START) paths.erase("assets/DATA/FON16X16.png");
        for (const auto& path : paths)
            for (int damage = 1; damage < int(Damage::count); ++damage) {
                p.start(name + path + " damage " + std::to_string(damage));
                prepare(p, scene);
                p.damaged_path = path;
                p.damage = Damage(damage);
                if (p.enter(scene)) p.ticks(4);
            }
        for (const auto call : {Call::present, Call::poll, Call::write, Call::track, Call::effect, Call::volume})
            for (int after = 0; after < 4; ++after) {
                // This page now stops like all others. The C++17 build went on without the sound.
                if (scene == WRF_SCENE_GOV && call == Call::effect) continue;
                p.start(name + "call " + std::to_string(int(call)) + " fails after " + std::to_string(after));
                prepare(p, scene);
                p.failing_call = call;
                p.calls_before_failure = after;
                if (!p.enter(scene)) continue;
                p.type({WRF_KEY_DOWN, WRF_KEY_LEFT, WRF_KEY_ENTER, WRF_KEY_ENTER, WRF_KEY_ENTER}, 50);
            }
    }
}

Bytes settings(std::initializer_list<std::pair<int, int>> changes)
{
    Bytes cfg(68);
    cfg[0] = 11, cfg[1] = 33, cfg[10] = 200, cfg[11] = 8, cfg[12] = 70, cfg[59] = 2;
    std::copy_n("\x48\x50\x4b\x4d\x1c\x36", 6, cfg.begin() + 13);
    for (const auto& [at, value] : changes) cfg[std::size_t(at)] = std::uint8_t(value);
    return cfg;
}

// Hold the throttle and steer, jump, fire, brake and pause at random. Half the time the wheel steers.
bool drive(Player& p, std::mt19937& random, int ticks, bool pause)
{
    const auto below = [&](unsigned n) { return unsigned(random() % n); };
    p.event(WRF_KEY_UP, 1);
    for (int left = ticks; left > 0;) {
        const unsigned what = below(20);
        const int hold = 1 + int(below(25));
        unsigned key = WRF_KEY_NONE;
        if (what < 6) p.wheel = int(below(2 * WRF_STEERING_FULL + 1)) - WRF_STEERING_FULL;
        else if (what < 12) key = what % 2 ? WRF_KEY_LEFT : WRF_KEY_RIGHT, p.wheel = 0;
        else if (what < 14) key = WRF_KEY_ENTER;
        else if (what < 16) key = WRF_KEY_RSHIFT;
        else if (what < 17) key = WRF_KEY_DOWN;
        else if (what < 18) key = WRF_PAD_A + below(WRF_PAD_LT - WRF_PAD_A + 1);
        else if (pause && what == 19 && !below(3)) {
            // Open the pause menu, look at every row and drive on. The throttle key also moves the marker.
            p.event(WRF_KEY_UP, 0);
            if (!p.tap(below(2) ? unsigned(WRF_KEY_ESCAPE) : unsigned(WRF_PAD_START), 5)) return false;
            for (int i = 0; i < 3; ++i)
                if (!p.tap(below(2) ? unsigned(WRF_KEY_DOWN) : unsigned(WRF_PAD_DOWN), 3)) return false;
            // A row above the first and back, then confirm it.
            if (!p.tap(WRF_KEY_UP, 2) || !p.tap(WRF_KEY_DOWN, 2) || !p.tap(below(2) ? unsigned(WRF_KEY_ENTER) : unsigned(WRF_PAD_A), 2)) return false;
            p.event(WRF_KEY_UP, 1);
            left -= 24;
            continue;
        }
        if (key != WRF_KEY_NONE) p.event(key, 1);
        if (!p.ticks(hold)) return false;
        if (key != WRF_KEY_NONE) p.event(key, 0);
        left -= hold;
    }
    return true;
}

// One race on each course, driven to the finish when the time allows.
void race(Player& p, unsigned course)
{
    std::mt19937 random(course);
    p.start("race on course " + std::to_string(course));
    p.saves[setup_path] = settings({{59, int(course % 4)}, {44, course % 8 == 0}});
    line_up(p, course, course % 8);
    p.state.lap_limit = 1;
    p.keep_resources = course % 2;
    p.ticks_per_picture = int(course % 3);
    if (!p.enter(WRF_SCENE_ROAD)) throw std::runtime_error("the race does not start");
    drive(p, random, 14000, true);
    // Another race with the files of the first one, left through the pause menu.
    line_up(p, course, (course + 3) % 8);
    p.wheel = 0;
    if (!p.enter(WRF_SCENE_ROAD) || !drive(p, random, 600, false)) throw std::runtime_error("the second race stops early");
    p.event(WRF_KEY_UP, 0);
    if (!p.tap(WRF_KEY_ESCAPE, 3) || !p.tap(WRF_KEY_UP, 3) || p.tap(WRF_KEY_ENTER, 3) || p.result.next_scene != WRF_SCENE_START)
        throw std::runtime_error("the pause menu does not quit the race");
}

struct GoodRace {
    unsigned course, laps, place;
    std::vector<std::pair<int, int>> turns;
};
const std::vector<GoodRace> good_races = {
#include "fixtures/good_races.inc"
};

// Races near the front, where rivals use weapons against the player, and with a prize at the end.
void good_race(Player& p, const GoodRace& race)
{
    p.start("good race on course " + std::to_string(race.course));
    line_up(p, race.course, 7);
    p.state.lap_limit = race.laps;
    if (!p.enter(WRF_SCENE_ROAD)) throw std::runtime_error("the race does not start");
    p.event(WRF_KEY_UP, 1);
    int tick = 0;
    for (const auto& [turn, count] : race.turns)
        for (const int end = tick + 8 * count; tick < end && !p.state.race_result.result_ready; ++tick) {
            p.wheel = turn * 1024;
            if (tick % 210 == 205) p.event(WRF_KEY_RSHIFT, 1);
            if (tick % 210 == 0) p.event(WRF_KEY_RSHIFT, 0);
            if (!p.tick()) throw std::runtime_error("the good race stops");
        }
    const auto& player = p.state.race_result.entries[WRF_RACER_COUNT - 1];
    if (!p.state.race_result.result_ready || player.finish_rank + 1 != int(race.place))
        throw std::runtime_error("the good race ends in place " + std::to_string(player.finish_rank + 1));
    p.ticks(20);
    p.tap(WRF_KEY_ENTER, 2);
}

// The wheel at its end for a long time makes the car drag its tyres.
void full_lock(Player& p)
{
    for (unsigned course = 1; course <= 16; ++course) {
        p.start("full lock on course " + std::to_string(course));
        line_up(p, course, (course + 5) % 8);
        p.ticks_per_picture = 6;
        if (!p.enter(WRF_SCENE_ROAD)) throw std::runtime_error("the race does not start");
        p.event(WRF_KEY_UP, 1);
        p.ticks(500);
        for (int turn = 0; turn < 12; ++turn) {
            const unsigned key = turn % 2 ? WRF_KEY_LEFT : WRF_KEY_RIGHT;
            p.event(key, 1);
            p.ticks(90);
            p.event(key, 0);
            p.ticks(30 * (turn % 3));
        }
    }
}

// Without WRF_TRACE nothing may be printed. The modules read it only once, so this needs its own program.
void quiet(Player& p)
{
    std::mt19937 random(3);
    p.start("race without a log");
    line_up(p, 11, 4);
    if (!p.enter(WRF_SCENE_ROAD) || !drive(p, random, 4000, true)) return;
    p.event(WRF_KEY_UP, 0);
    for (const unsigned key : {WRF_KEY_ESCAPE, WRF_KEY_DOWN, WRF_KEY_ENTER, WRF_KEY_ENTER}) p.tap(key, 3);
}

// The other ways through ROAD: menus, endings, settings and older hosts.
void races(Player& p)
{
    std::mt19937 random(1);
    for (const unsigned confirm : std::initializer_list<unsigned>{WRF_KEY_ENTER, WRF_KEY_ESCAPE, WRF_PAD_A, WRF_PAD_START, WRF_PAD_BACK}) {
        p.start("give up, key " + std::to_string(confirm));
        line_up(p, 4, 2);
        if (!p.enter(WRF_SCENE_ROAD)) continue;
        // Escape does nothing before the start of the race.
        if (!p.ticks(20) || !p.tap(WRF_KEY_ESCAPE, 3) || !drive(p, random, 700, false)) continue;
        if (p.tap(WRF_PAD_START, 4) && p.tap(WRF_PAD_DOWN, 4) && p.tap(WRF_PAD_A, 60)) p.tap(confirm, 2);
    }
    for (const unsigned back : std::initializer_list<unsigned>{WRF_KEY_ESCAPE, WRF_PAD_START, WRF_PAD_BACK}) {
        p.start("close the pause menu, key " + std::to_string(back));
        line_up(p, 1, 6);
        if (p.enter(WRF_SCENE_ROAD) && drive(p, random, 500, false) && p.tap(WRF_KEY_ESCAPE, 30)) p.tap(back, 40);
    }
    p.start("keys held since the last scene");
    line_up(p, 2, 1);
    for (const unsigned key : {WRF_KEY_UP, WRF_KEY_LEFT, WRF_KEY_ENTER, WRF_KEY_RSHIFT}) p.hold(key);
    if (p.enter(WRF_SCENE_ROAD)) p.ticks(400);
    p.start("keys that no keyboard has");
    line_up(p, 2, 1);
    if (p.enter(WRF_SCENE_ROAD))
        for (const unsigned key : std::initializer_list<unsigned>{WRF_KEY_COUNT, WRF_PAD_UP - 1, WRF_PAD_END, 255, WRF_KEY_UP}) p.tap(key, 20);
    p.start("host without sound");
    line_up(p, 2, 1);
    p.offer(sizeof(wrf_host_v2) - 4);
    p.enter(WRF_SCENE_ROAD);
    p.start("buttons held since the last scene");
    line_up(p, 2, 1);
    if (p.enter(WRF_SCENE_ROAD)) {
        for (const unsigned key : {WRF_PAD_RT, WRF_PAD_A, WRF_PAD_START, WRF_PAD_LEFT}) p.event(key, WRF_PAD_HELD);
        p.ticks(400);
    }
    for (int start = 0; start < 8; ++start) {
        p.start("throttle before the green light " + std::to_string(start));
        line_up(p, 9, unsigned(start));
        if (p.enter(WRF_SCENE_ROAD) && p.ticks(30 * start) && (p.event(WRF_KEY_UP, 1), true)) p.ticks(450 - 30 * start);
    }
    const std::vector<std::pair<const char*, Bytes>> configurations = {
        {"no sound card", settings({{1, 0}})}, {"no music", settings({{43, 1}})}, {"effects at zero", settings({{12, 0}})},
        {"no rumble", settings({{44, 1}})}, {"other keys", settings({{13, 0x11}, {14, 0x1f}, {15, 0x1e}, {16, 0x20}, {17, 0x39}, {18, 0x2a}})},
        {"other buttons", settings({{29, WRF_PAD_A}, {30, WRF_PAD_X}, {31, WRF_PAD_RT}, {32, WRF_PAD_LT}})},
        {"no buttons", settings({{29, 0xff}, {30, 0xff}, {31, 0xff}, {32, 0xff}})}, {"graphics 0", settings({{59, 0}})},
        {"graphics 1", settings({{59, 1}})}, {"graphics 3", settings({{59, 3}})}, {"graphics 9", settings({{59, 9}, {60, 1}, {61, 1}, {63, 1}, {64, 1}})},
        {"short file", Bytes(10, 11)}, {"other version", settings({{0, 12}})}};
    for (const auto& [name, cfg] : configurations) {
        p.start(std::string("race with ") + name);
        p.saves[setup_path] = cfg;
        line_up(p, 6, 3);
        if (!p.enter(WRF_SCENE_ROAD)) continue;
        for (const unsigned key : std::initializer_list<unsigned>{WRF_KEY_W, WRF_PAD_A, WRF_PAD_RT}) p.event(key, 1);
        drive(p, random, 900, false);
    }
    for (const auto size : {sizeof(wrf_host_v2), sizeof(wrf_host_with_keys), sizeof(wrf_host_with_effect_volume),
                            sizeof(wrf_host_with_steering), sizeof(wrf_host_with_rumble)}) {
        p.start("host of " + std::to_string(size) + " bytes");
        p.offer(size);
        line_up(p, 7, 5);
        if (p.enter(WRF_SCENE_ROAD)) drive(p, random, 900, true);
    }
    const std::vector<std::pair<const char*, void (*)(Player&)>> grids = {
        {"no course", [](Player& q) { q.state.course = 0; }}, {"course 17", [](Player& q) { q.state.course = 17; }},
        {"no grid", [](Player& q) { q.state.grid_ready = 0; }}, {"no player", [](Player& q) { for (auto& row : q.state.grid) row.is_player = 0; }},
        {"two players", [](Player& q) { q.state.grid[0].is_player = 1; }}, {"driver 8", [](Player& q) { q.state.grid[1].driver = 8; }},
        {"a driver twice", [](Player& q) { q.state.grid[1].driver = q.state.grid[2].driver; }}, {"no laps", [](Player& q) { q.state.lap_limit = 0; }}};
    for (const auto& [name, change] : grids) {
        p.start(std::string("race with ") + name);
        line_up(p, 3, 4);
        change(p);
        if (p.enter(WRF_SCENE_ROAD)) p.ticks(300);
    }
}

// The demonstration drives by itself until its time is over or a key stops it.
void demonstrations(Player& p)
{
    for (const unsigned course : {2u, 3u, 13u})
        for (const int stop : {0, 1, 200, 2000}) {
            p.start("demonstration " + std::to_string(course) + " until " + std::to_string(stop));
            line_up(p, course, course % 8);
            p.ticks_per_picture = stop == 200 ? 2 : 0;
            if (!p.enter(WRF_SCENE_ROLLING)) continue;
            if (!stop) p.ticks(3900);
            else if (p.ticks(stop)) p.tap(WRF_KEY_SPACE, 110);
        }
}

// The race ends after 42,000 ticks, however far the player is.
void timeout(Player& p)
{
    p.start("no driver at the wheel");
    line_up(p, 1, 0);
    p.ticks_per_picture = 5;
    if (p.enter(WRF_SCENE_ROAD) && p.ticks(42600)) p.tap(WRF_KEY_ENTER, 2);
}

// Course files with other numbers in them. Some still make a course, the others must stop the race.
void course_files(Player& p, bool json)
{
    std::mt19937 random(7);
    const auto below = [&](std::size_t n) { return std::size_t(random() % n); };
    const auto run = [&](const std::string& name, const std::string& path, const Bytes& data) {
        p.start("course file " + path + " " + name);
        line_up(p, 10, 5);
        p.saves[setup_path] = settings({{59, 0}, {64, 0}}); // without dust, so that the entry is faster
        p.saves[path] = data;
        if (!p.enter(WRF_SCENE_ROAD)) return;
        p.event(WRF_KEY_UP, 1);
        p.ticks(500);
    };
    const auto original = [&](const std::string& path) {
        std::ifstream file(p.root() + "/" + path, std::ios::binary);
        return Bytes(std::istreambuf_iterator<char>(file), {});
    };
    const std::string course = "assets/MAP/LEVEL21.json",
                      contacts = "assets/OBJS/OBJS21_contacts.txt", sine = "assets/DATA/SIN512.BIN";
    for (const auto& path : json ? std::vector{course} : std::vector{contacts, sine}) {
        const Bytes data = original(path);
        run("empty", path, {});
        run("one byte", path, Bytes(data.begin(), data.begin() + 1));
        for (const std::size_t less : {1, 2, 3, 13, 14, 20}) run("without " + std::to_string(less), path, Bytes(data.begin(), data.end() - long(less)));
    }
    if (json) {
        for (int damage = 1; damage < int(Damage::count); ++damage) {
            p.start("course file damage " + std::to_string(damage));
            line_up(p, 10, 5);
            p.damaged_path = course;
            p.damage = Damage(damage);
            if (p.enter(WRF_SCENE_ROAD)) p.ticks(4);
        }
        const Bytes file = original(course);
        const std::string whole(file.begin(), file.end());
        std::vector<std::string> lines;
        std::vector<std::size_t> rows, objects;
        std::istringstream input(whole);
        for (std::string line; std::getline(input, line); lines.push_back(line)) {
            if (line.find("\"heading\"") != std::string::npos) rows.push_back(lines.size());
            if (line.find("\"at\"") != std::string::npos) objects.push_back(lines.size());
        }
        const auto joined = [](const std::vector<std::string>& parts) {
            std::string all;
            for (const auto& part : parts) all += part + "\n";
            return text(all);
        };
        // Give a number of a line, counted from the left, another value.
        const auto put = [](std::string& line, std::size_t which, int value) {
            std::size_t at = 0, end = 0;
            for (std::size_t i = 0; i <= which; ++i) {
                at = line.find_first_of("-0123456789", end);
                if (at == std::string::npos) return;
                end = std::min(line.find_first_not_of("-0123456789", at), line.size());
            }
            line.replace(at, end - at, std::to_string(value));
        };
        // Group, height, three surfaces, heading, line of the rivals. The race starts 1,000 units, or 16 rows,
        // before the end of the course.
        for (int i = 0; i < 24; ++i) {
            auto changed = lines;
            for (int j = 0; j < 10; ++j) {
                const std::size_t row = j % 2 ? below(rows.size() / 2) : rows.size() - 1 - below(16);
                const std::size_t number = i < 7 ? std::size_t(i) : 1 + below(6);
                const bool surface = number >= 2 && number <= 4;
                put(changed[rows[row]], number, surface ? int(below(i % 3 ? 32 : 33)) : int(below(number == 0 ? 60 : 1024)) - (number == 6 ? 512 : 0));
            }
            run("rows " + std::to_string(i), course, joined(changed));
        }
        // The number of an object and its place.
        for (int i = 0; i < 16; ++i) {
            auto changed = lines;
            for (int j = 0; j < 1 + i % 4; ++j)
                put(changed[objects[below(objects.size())]], below(4), int(below(i % 2 ? 28 : 256)) * (i % 3 ? 1 : 100));
            run("objects " + std::to_string(i), course, joined(changed));
        }
        for (const auto& [from, to] : std::vector<std::pair<std::string, std::string>>{
                 {"\"version\": 1", "\"version\": 2"}, {"\"heading\"", "\"height\""}, {"\"rival_jump\": false", "\"rival_jump\": 0"},
                 {"\"object\"", "\"wall\""}, {"\"at\": [", "\"at\": [1.5, "}, {"\"rows\": [", "\"rows\": [,"}, {"\"groups\"", "\"gr\\u006fups\""}}) {
            std::string changed = whole;
            changed.replace(changed.find(from), from.size(), to);
            run("with " + to, course, text(changed));
        }
        return;
    }
    for (const char* line : {"# only a comment\n", "\n", "0 0 0 8 -1 -1 1 1", "x\n", "H\n", "H 0 0 0\n", "H 0 5 16\n", "H 0 5 3 9\n", "H 99 5 1\n",
                             "H 1 40 7\n", "0 0 0 8 -1 -1 1 1 1\n", "99 0 0 8 -1 -1 1 1\n", "0 10 0 8 -1 -1 1 1\n", "0 0 0 8 1 -1 -1 1\n",
                             "0 0 0 8 1.5 1 1 1\n", "1 4 0 8 -20 -30 20 0\n2 5 1 8 -20 -30 20 0\n", "0 3 0 64 -300 -20 300 0\n", "1 9 0 32 -90 -9 90 0\n",
                             "0 99999999999 0 8 -1 -1 1 1\n", " 0 0 300 8 -1 -1 1 1\r\n", "3 8 0 8 -50 -50 50 0\n4 7 0 8 -50 -50 50 0\n"}) {
        Bytes data = original(contacts);
        data.insert(data.end(), line, line + std::strlen(line));
        run(std::string("with ") + std::string(line, std::strcspn(line, "\r\n")), contacts, data);
    }
    // More props than a race can move.
    Bytes data = text("H 0 60 3\n");
    for (int i = 0; i < 28; ++i) {
        const auto row = text(std::to_string(i) + " 4 0 8 -20 -30 20 0\n");
        data.insert(data.end(), row.begin(), row.end());
    }
    run("where every object moves", contacts, data);
}

void road_faults(Player& p)
{
    const auto prepare = [&p] { line_up(p, 10, 5); };
    p.start("race paths");
    prepare();
    if (!p.enter(WRF_SCENE_ROAD)) throw std::runtime_error("the race does not start");
    int frame = 0;
    for (const auto& path : std::set<std::string>(p.paths)) {
        if (path.starts_with("assets/MAP/") && !path.ends_with(".png")) continue; // see course_files
        // Hundreds of files are frames such as 012.png. They take turns, every other file gets every damage.
        const bool numbered = path.size() > 5 && std::isdigit(static_cast<unsigned char>(path[path.size() - 5])) &&
                              std::isdigit(static_cast<unsigned char>(path[path.size() - 6]));
        const int turn = 1 + frame++ % (int(Damage::count) - 1);
        for (int damage = 1; damage < int(Damage::count); ++damage) {
            if (numbered && damage != turn) continue;
            p.start("race " + path + " damage " + std::to_string(damage));
            prepare();
            p.damaged_path = path;
            p.damage = Damage(damage);
            if (p.enter(WRF_SCENE_ROAD)) p.ticks(4);
        }
    }
    for (const auto call : {Call::present, Call::poll, Call::track, Call::effect, Call::volume, Call::engine, Call::steering,
                            Call::rumble, Call::menu})
        for (int after = 0; after < 6; ++after) {
            p.start("race call " + std::to_string(int(call)) + " fails after " + std::to_string(after));
            prepare();
            p.failing_call = call;
            p.calls_before_failure = after;
            std::mt19937 random(5);
            if (p.enter(WRF_SCENE_ROAD)) drive(p, random, 900, true);
        }
}

// Without memory a scene must end with an error, never with a crash or a leak.
void memory(Player& p)
{
    for (unsigned scene = 0; scene <= WRF_SCENE_CREDITS; ++scene) {
        if (scene == WRF_SCENE_ROAD) continue;
        int failures = 0;
        for (bool failed = true; failed; ++failures) {
            p.start("scene " + std::to_string(scene) + " allocation " + std::to_string(failures));
            prepare(p, scene);
            allocations_left = failures;
            const bool open = p.enter(scene) && p.ticks(3);
            failed = allocations_left < 0;
            allocations_left = -1;
            if (failed && (open || p.result.action != WRF_CONTINUE))
                throw std::runtime_error("scene " + std::to_string(scene) + " ignores a failed allocation");
        }
        std::printf("scene %u survives %d failed allocations\n", scene, failures - 1);
    }
}

// A race allocates too often to try every place, so the steps between the failures grow.
void road_memory(Player& p)
{
    int failures = 0, tried = 0;
    for (bool failed = true; failed; failures += 1 + failures / 40, ++tried) {
        p.start("race allocation " + std::to_string(failures));
        line_up(p, 10, 5);
        p.keep_resources = tried % 2;
        allocations_left = failures;
        const bool open = p.enter(WRF_SCENE_ROAD) && p.ticks(3);
        failed = allocations_left < 0;
        allocations_left = -1;
        if (failed && open) throw std::runtime_error("the race ignores failed allocation " + std::to_string(failures));
    }
    std::printf("race survives %d failed allocations out of %d\n", tried - 1, failures);
}

// Follow the game from scene to scene with keys from a fixed sequence of random numbers.
void walk(Player& p, unsigned seed)
{
    std::mt19937 random(seed);
    const auto below = [&](unsigned n) { return unsigned(random() % n); };
    p.start("walk " + std::to_string(seed));
    p.saves[profile_path] = text(profiles[seed % profiles.size()]);
    unsigned scene = seed % 2 ? WRF_SCENE_SETUP : WRF_SCENE_START;
    for (int left = 9000; left > 0;) {
        if (scene == WRF_SCENE_ROAD || scene == WRF_SCENE_ROLLING) {
            const bool race = scene == WRF_SCENE_ROAD;
            if (race) finish_race(p, int(below(5)), below(6) == 0, 6000 + below(20000));
            scene = race ? WRF_SCENE_HISORT : WRF_SCENE_START;
        }
        if (!p.enter(scene)) throw std::runtime_error("walk cannot enter scene " + std::to_string(scene));
        bool open = true;
        while (open && left > 0) {
            static const unsigned common[] = {WRF_KEY_UP, WRF_KEY_DOWN, WRF_KEY_DOWN, WRF_KEY_LEFT, WRF_KEY_RIGHT, WRF_KEY_ENTER,
                                              WRF_KEY_ENTER, WRF_KEY_SPACE};
            const unsigned key = below(12) ? common[below(std::size(common))] : 1 + below(WRF_PAD_END - 1);
            const int hold = int(below(4)), wait = below(20) ? 1 + int(below(9)) : 60;
            p.event(key, 1);
            open = p.ticks(hold);
            p.event(key, 0);
            open = open && p.ticks(wait);
            left -= hold + wait;
        }
        if (!open) {
            if (p.result.action == WRF_FINISH) p.start("again");
            scene = p.result.action == WRF_RELOAD ? p.result.next_scene : unsigned(WRF_SCENE_START);
        }
    }
}
} // namespace

int main(int argc, char** argv)
try {
    if (argc < 4) throw std::runtime_error("Usage: scene_trace GAME GROUP OUTPUT [pixel|save|effect|wheel|measure]");
    const std::string group = argv[2];
    if (group == "quiet") unsetenv("WRF_TRACE");
    Player player(argv[1], argv[3], argc > 4 ? argv[4] : "");
    if (group == "intro") intro(player);
    else if (group == "setup") setup(player);
    else if (group == "selection") selection(player);
    else if (group == "results") results(player);
    else if (group == "faults") faults(player);
    else if (group == "memory") memory(player);
    else if (group == "races") races(player);
    else if (group == "demonstrations") demonstrations(player);
    else if (group == "timeout") timeout(player);
    else if (group == "road-faults") road_faults(player);
    else if (group == "course-files") course_files(player, false);
    else if (group == "course-json") course_files(player, true);
    else if (group == "full-lock") full_lock(player);
    else if (group == "quiet") quiet(player);
    else if (group == "good-races") for (const auto& race : good_races) good_race(player, race);
    else if (group == "road-memory") road_memory(player);
    else if (!group.compare(0, 5, "race-")) race(player, unsigned(std::stoul(group.substr(5))));
    else walk(player, unsigned(std::stoul(group)));
    player.leave();
    if (argc > 4 && !std::strcmp(argv[4], "measure"))
        std::printf("%.6f %zu\n", std::chrono::duration<double>(scene_time).count(), scene_heap);
    return 0;
} catch (const std::exception& error) {
    std::fprintf(stderr, "scene_trace: %s\n", error.what());
    return 1;
}
