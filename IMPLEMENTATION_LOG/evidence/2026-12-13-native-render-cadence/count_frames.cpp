// Measure calls to the scene present callback through the same ABI as wrf-runner.
#include "module_abi.h"
#include "scene_ids.h"
#include <array>
#include <chrono>
#include <cstdio>
#include <cstring>
#include <deque>
#include <dlfcn.h>
#include <filesystem>
#include <fstream>
#include <stdexcept>

using Clock = std::chrono::steady_clock;
namespace fs = std::filesystem;

struct FrameCounts {
    unsigned submitted{}, identical{};
    double longest_gap_ms{};
};

struct TestHost {
    fs::path root;
    std::array<uint8_t, WRF_FRAME_WIDTH * WRF_FRAME_HEIGHT> last{};
    std::deque<uint8_t> keys;
    FrameCounts counts;
    Clock::time_point last_submit{};

    void reset() { counts = {}; last_submit = {}; }
};

int32_t read_resource(void* context, const char* name, uint64_t offset, uint8_t* output,
                      uint32_t size, uint32_t* count)
{
    auto& host = *static_cast<TestHost*>(context);
    std::ifstream file(host.root / name, std::ios::binary);
    if (!file.seekg(offset)) return 1;
    file.read(reinterpret_cast<char*>(output), size);
    *count = file.gcount();
    return file.bad();
}

int32_t present(void* context, const uint8_t* pixels, const uint8_t*)
{
    auto& host = *static_cast<TestHost*>(context);
    auto now = Clock::now();
    if (host.counts.submitted) {
        const double gap = std::chrono::duration<double, std::milli>(now - host.last_submit).count();
        if (gap > host.counts.longest_gap_ms) host.counts.longest_gap_ms = gap;
        host.counts.identical += std::memcmp(pixels, host.last.data(), host.last.size()) == 0;
    }
    ++host.counts.submitted;
    host.last_submit = now;
    std::memcpy(host.last.data(), pixels, host.last.size());
    return 0;
}

int32_t poll_key(void* context, uint8_t* scan, uint32_t* has_key)
{
    auto& keys = static_cast<TestHost*>(context)->keys;
    *has_key = !keys.empty();
    if (*has_key) {
        *scan = keys.front();
        keys.pop_front();
    }
    return 0;
}

void run(const fs::path& game, const fs::path& handoff)
{
    TestHost host{};
    host.root = game;
    wrf_host_v1 api{};
    api.abi_version = WRF_SCENE_ABI_V1;
    api.struct_size = sizeof(api);
    api.context = &host;
    api.read_resource = read_resource;
    api.present_frame = present;
    api.poll_key = poll_key;
    api.set_track = api.set_engine = [](void*, uint32_t, uint32_t) -> int32_t { return 0; };
    api.play_effect = [](void*, uint32_t) -> int32_t { return 0; };
    wrf_state_v1 state{};
    std::ifstream file(handoff, std::ios::binary);
    if (!file.read(reinterpret_cast<char*>(state.bytes), sizeof(state.bytes)))
        throw std::runtime_error("read Scotland handoff");
    void* lib = dlopen((game / "modules/road.so").c_str(), RTLD_NOW);
    if (!lib) throw std::runtime_error(dlerror());
    auto getter = reinterpret_cast<decltype(&wrf_get_scene)>(dlsym(lib, "wrf_get_scene"));
    if (!getter) throw std::runtime_error(dlerror());
    const auto* scene = getter();
    if (scene->enter(&api, &state, WRF_SCENE_ROAD)) throw std::runtime_error("scene enter");
    wrf_result_v1 result{};
    auto next = [&] {
        if (scene->update(&api, &state, &result) || result.action != WRF_CONTINUE)
            throw std::runtime_error("scene update");
    };
    auto sample = [&](const char* label, int ms) {
        host.reset();
        auto end = Clock::now() + std::chrono::milliseconds(ms);
        while (Clock::now() < end) next();
        std::printf("%s %u %u %.3f\n", label, host.counts.submitted,
                    host.counts.identical, host.counts.longest_gap_ms);
    };
    sample("grid_and_countdown", 5000);
    host.keys = {0xe0, 0x48};
    sample("accelerating", 1500);
    host.keys = {0xe0, 0xc8, 0x01, 0x81};
    next();
    sample("paused", 500);
    host.keys = {0xe0, 0x48, 0xe0, 0xc8};
    sample("pause_selection", 230);
    scene->leave(&api, &state);
    dlclose(lib);
}

int main(int argc, char** argv)
{
    if (argc != 3) return 2;
    try {
        run(fs::absolute(argv[1]), argv[2]);
    } catch (const std::exception& e) {
        std::fprintf(stderr, "%s\n", e.what());
        return 1;
    }
}
