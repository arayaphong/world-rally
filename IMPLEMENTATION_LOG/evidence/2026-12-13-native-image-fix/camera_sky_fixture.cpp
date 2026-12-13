// Inspect the production camera and pre-sprite background under a normal Scotland asset load.
#include "road_render.cpp"
#include <filesystem>
#include <fstream>
#include <iostream>

int32_t read_file(void* context, const char* name, uint64_t offset, uint8_t* data,
                  uint32_t capacity, uint32_t* count)
{
    const auto& base = *static_cast<std::filesystem::path*>(context);
    std::ifstream f(base / name, std::ios::binary);
    if (!f.seekg(offset)) return -1;
    f.read(reinterpret_cast<char*>(data), capacity);
    *count = f.gcount();
    return f.bad() ? -1 : 0;
}

int main(int argc, char** argv)
{
    if (argc != 3) return 1;
    std::filesystem::path game(argv[1]), out(argv[2]);
    wrf_host_v2 host{};
    host.context = &game;
    host.read_resource = read_file;
    scotland::Race race{};
    race.course.load(host);
    auto& driver = race.field[race.player];
    driver.progress = race.course.length() - 1000;
    driver.lateral = -128;
    race.camera.advance(race.course, driver);
    for (int tick = 1; tick <= 146; ++tick) {
        if (tick != 1) race.step();
        if (tick == 1 || tick == 2 || tick == 128 || tick == 145 || tick == 146) {
            scotland::RoadFrame sky{};
            scotland::background(sky, scotland::Projection(race));
            std::ofstream image(out / ("sky-" + std::to_string(tick) + ".bin"), std::ios::binary);
            image.write(reinterpret_cast<const char*>(sky.data()), sky.size());
            if (!image) return 1;
            const auto& c = race.camera;
            std::cout << tick << " " << c.x << " " << c.y << " " << c.yaw << " " << c.slope
                      << " " << (c.front_scroll >> 17) << " " << (c.back_scroll >> 17)
                      << " " << race.countdown << "\n";
        }
    }
    std::string name;
    int y, pitch, front, back;
    while (std::cin >> name >> y >> pitch >> front >> back) {
        auto& c = race.camera;
        c.y = y;
        c.slope = pitch;
        c.front_scroll = int64_t(front) * 131072;
        c.back_scroll = int64_t(back) * 131072;
        scotland::RoadFrame sky{};
        scotland::background(sky, scotland::Projection(race));
        std::ofstream image(out / ("sky-" + name + ".bin"), std::ios::binary);
        image.write(reinterpret_cast<const char*>(sky.data()), sky.size());
        if (!image) return 1;
    }
}
