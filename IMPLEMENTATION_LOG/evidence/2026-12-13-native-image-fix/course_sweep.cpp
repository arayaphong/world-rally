// Exercise every Scotland map row with both steering directions under sanitizers.
#include "road.h"
#include <filesystem>
#include <fstream>
#include <iostream>

int main(int argc, char** argv)
{
    if (argc != 2) return 2;
    std::filesystem::path game(argv[1]);
    wrf_host_v2 host{};
    host.context = &game;
    host.read_resource = [](void* context, const char* name, uint64_t offset, uint8_t* dst,
                            uint32_t size, uint32_t* read) -> int32_t {
        std::ifstream f(*static_cast<std::filesystem::path*>(context) / name, std::ios::binary);
        if (!f.seekg(offset)) return -1;
        f.read(reinterpret_cast<char*>(dst), size);
        *read = f.gcount();
        return f.bad() ? -1 : 0;
    };
    scotland::Race race{};
    race.course.load(host);
    race.player = 3;
    race.countdown = 0;
    for (size_t row = 0; row < race.course.rows.size(); ++row) {
        for (int side : {-1, 1}) {
            for (int slot = 0; slot < scotland::cars; ++slot) {
                auto& car = race.field[slot];
                car.id = slot;
                car.progress = race.course.length() + row * 64 + (slot - race.player)*32 + (side < 0 ? 0 : 63);
                car.lateral = (slot == race.player ? 800 : 128) * side;
                car.steer = side * 7.;
            }
            race.camera.advance(race.course, race.field[race.player]);
            race.draw();
        }
    }
    std::cout << race.course.rows.size() * 2 << " track views rendered\n";
}
