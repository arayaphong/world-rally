// Diagnostic-only build. Enter the normal ROAD scene, then inspect its draw stages
// before the game clock advances. The shipped .so and the game sources are untouched.
#include "road.cpp"
#include "road_render.cpp"
#include <fstream>
#include <filesystem>
#include <iostream>

namespace fs = std::filesystem;

int32_t read_file(void* ctx, const char* name, uint64_t offset, uint8_t* out,
                  uint32_t capacity, uint32_t* count)
{
    std::ifstream f(*static_cast<fs::path*>(ctx) / name, std::ios::binary);
    if (!f || !f.seekg(offset)) return -1;
    f.read(reinterpret_cast<char*>(out), capacity);
    *count = f.gcount();
    return f.bad() ? -1 : 0;
}

void save(const fs::path& name, const scotland::Frame& pixels)
{
    std::ofstream f(name, std::ios::binary);
    f.exceptions(std::ios::badbit | std::ios::failbit);
    f.write(reinterpret_cast<const char*>(pixels.data()), pixels.size());
}

int main(int argc, char** argv)
{
    if (argc != 4) return 2;
    fs::path assets(argv[1]), out(argv[3]);
    wrf_state_v1 state{};
    std::ifstream s(argv[2], std::ios::binary);
    if (!s.read(reinterpret_cast<char*>(state.bytes), sizeof(state.bytes))) return 1;
    wrf_host_v1 host{};
    host.struct_size = sizeof(host);
    host.abi_version = WRF_SCENE_ABI_V1;
    host.context = &assets;
    host.read_resource = read_file;
    host.present_frame = [](void*, const uint8_t*, const uint8_t*) -> int32_t { return 0; };
    host.set_track = host.set_engine = [](void*, uint32_t, uint32_t) -> int32_t { return 0; };
    host.play_effect = [](void*, uint32_t) -> int32_t { return 0; };
    if (scotland::enter(&host, &state, WRF_SCENE_ROAD)) return 1;
    auto& race = *scotland::active;
    save(out / "native-frame.bin", race.frame);
    scotland::Projection camera(race);
    scotland::Frame sky{};
    scotland::background(sky, camera);
    save(out / "native-sky.bin", sky);

    // Use the pattern from the original GROUND.OUT stage-isolation probe for untouched pixels.
    const uint8_t pattern[] = {0xc3, 0x3c, 0xa5, 0x5a};
    auto ground = [&](const char* file) {
        scotland::Frame pixels;
        for (size_t i = 0; i < pixels.size(); ++i) pixels[i] = pattern[i % sizeof(pattern)];
        scotland::Canvas target{pixels};
        scotland::draw_ground(target, camera);
        save(out / file, pixels);
    };
    ground("native-ground.bin");
    // The DOS row builder adds its CAMERA_X; the native screen projection subtracts eye_x.
    camera.eye_x = -96;
    ground("native-ground-x96.bin");
    scotland::leave(&host, &state);
}
