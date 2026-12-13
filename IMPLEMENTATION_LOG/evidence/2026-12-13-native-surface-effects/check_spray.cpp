#include "road.h"
#include <algorithm>
#include <filesystem>
#include <fstream>
#include <functional>
#include <iostream>
#include <numeric>
#include <stdexcept>
#include <string>

using namespace scotland;

namespace {
constexpr uint32_t accelerate = 0x20000000u;

void check(bool condition, const char* name)
{
    if (!condition) throw std::runtime_error(name);
    std::cout << name << '\n';
}

struct Resources {
    std::filesystem::path root;
    bool dust_enabled = true;
    unsigned dust_reads{};
};

int32_t read_resource(void* context, const char* name, uint64_t offset, uint8_t* dest,
                      uint32_t size, uint32_t* read)
{
    auto& resources = *static_cast<Resources*>(context);
    std::string path(name);
    if (path == "wrf/DATA/DUST.COD" || path == "wrf/DATA/DUST2.COD") ++resources.dust_reads;
    std::ifstream file(resources.root / path, std::ios::binary);
    if (!file.seekg(offset)) return -1;
    file.read(reinterpret_cast<char*>(dest), size);
    *read = file.gcount();
    if (path == "WorldRal/SETUP/SETUP.CFG" && offset == 0 && *read > 64)
        dest[64] = resources.dust_enabled;
    return file.bad() ? -1 : 0;
}

Race at(const Course& course, double progress, double lateral)
{
    Race race;
    race.course = course;
    race.countdown = 0;
    race.input = accelerate;
    race.field[0].progress = progress;
    race.field[0].lateral = lateral;
    race.field[0].speed = 4 * 65536;
    for (int i = 1; i < cars; ++i) {
        race.field[i].id = i;
        race.field[i].progress = progress - 800 - 64 * i;
        race.field[i].lateral = i % 2 ? -128 : 128;
    }
    race.camera.fly_in = 0;
    race.camera.x = -int(lateral);
    race.camera.advance(course, race.field[0]);
    return race;
}

void save_frame(const Race& race, const std::filesystem::path& output)
{
    std::ofstream file(output, std::ios::binary);
    file << "P6\n" << width << ' ' << height << "\n255\n";
    for (uint8_t pixel : race.frame)
        file.write(reinterpret_cast<const char*>(race.course.palette.data() + 3 * pixel), 3);
    if (!file) throw std::runtime_error("could not write frame");
}

void capture_effect(Race& race, const std::filesystem::path& output, const char* name)
{
    race.draw();
    save_frame(race, output);
    auto with_effect = race.frame;
    auto& player = race.field[0];
    auto spray = player.spray;
    player.spray = TyreSpray::none;
    race.draw();
    player.spray = spray;
    auto created_pixels = std::inner_product(with_effect.begin(), with_effect.end(), race.frame.begin(),
                                            0, std::plus<>(), std::not_equal_to<>());
    check(created_pixels > 100, name);
    std::cout << "  changed rendered pixels " << created_pixels << '\n';
}
}

int main(int argc, char** argv)
{
    if (argc != 3) return 2;
    Resources resources{argv[1]};
    std::filesystem::path output(argv[2]);
    std::filesystem::create_directories(output);
    wrf_host_v2 host{};
    host.context = &resources;
    host.read_resource = read_resource;
    Course course;
    course.load(host);
    check(resources.dust_reads && course.tyre_sprites[0][17].w == 176 &&
          course.tyre_sprites[1][17].w == 152, "both original COD files decode all 18 sprite frames");

    auto grass = at(course, 105 * section + 4, 419);
    check(course.segment_at(105).surface_at(419).speed_factor == .625, "Scotland grass uses the 5/8 speed factor");
    for (int tick = 1; tick <= 24; ++tick) {
        grass.step();
        if (grass.field[0].spray != (tick >= 5 && tick <= 20 ? TyreSpray::dust : TyreSpray::none))
            throw std::runtime_error("wrong pulse at tick " + std::to_string(tick));
        if (tick == 12) capture_effect(grass, output / "dust.ppm", "dust appears beside the moving car");
    }
    std::cout << "dry spray follows the sixteen-on four-off pulse\n";
    grass.input = 0;
    grass.field[0].speed = 0;
    grass.step();
    check(grass.field[0].spray == TyreSpray::none, "a stationary car emits no spray");

    auto water = at(course, 112 * section, 0);
    for (int tick = 1; tick <= 55; ++tick) water.step();
    auto& driver = water.field[0];
    check(driver.spray == TyreSpray::water && driver.water_depth == (14u << 16),
          "the moving car selects water spray and settles at the original water depth");
    capture_effect(water, output / "water.ppm", "water spray appears around the partly submerged car");
    driver.progress = 120 * section;
    water.step();
    check(driver.spray == TyreSpray::water && driver.water_depth == (13u << 16),
          "outlet tiles keep water spray while the car comes up");
    for (int i = 0; i < 13; ++i) water.step();
    check(driver.water_depth == 0, "the car returns to its dry height");

    auto& close = water.field[1];
    close.progress = water.field[0].progress - 12;
    close.lateral = 100;
    close.spray = TyreSpray::water;
    water.draw();
    std::cout << "the frame completes with an opponent spraying water just behind the player\n";

    resources.dust_enabled = false;
    resources.dust_reads = 0;
    Course disabled;
    disabled.load(host);
    auto silent = at(disabled, 112 * section, 0);
    for (int tick = 1; tick <= 10; ++tick) silent.step();
    check(!resources.dust_reads && silent.field[0].spray == TyreSpray::none &&
          silent.field[0].water_depth > 0, "graphics Dust disables particles and preserves immersion");
}
