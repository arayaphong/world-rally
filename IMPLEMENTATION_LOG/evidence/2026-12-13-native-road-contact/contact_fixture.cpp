#include "road.h"
#include <cmath>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <iostream>

namespace {
constexpr uint32_t throttle = 0x20000000, left = 0x80000000, right = 0x40000000;
constexpr uint32_t speed = 5 * 65536;

void check(bool condition, const char* label)
{
    if (!condition) {
        std::cerr << "FAIL: " << label << '\n';
        std::exit(1);
    }
    std::cout << label << '\n';
}

scotland::Race start(const scotland::Course& course, double progress, double lateral, double steer = 0)
{
    scotland::Race race;
    race.course = course;
    race.countdown = 0;
    race.input = throttle;
    race.field[0].progress = progress;
    race.field[0].lateral = lateral;
    race.field[0].steer = steer;
    race.field[0].speed = speed;
    for (int i = 1; i < scotland::cars; ++i) {
        race.field[i].id = i;
        race.field[i].progress = progress + 200 + i * 64;
        race.field[i].lateral = i % 2 ? -128 : 128;
    }
    return race;
}
}

int main(int argc, char** argv)
{
    if (argc != 2) return 2;
    std::filesystem::path root(argv[1]);
    wrf_host_v2 host{};
    host.context = &root;
    host.read_resource = [](void* ctx, const char* name, uint64_t offset, uint8_t* data,
                            uint32_t size, uint32_t* read) -> int32_t {
        std::ifstream file(*static_cast<std::filesystem::path*>(ctx) / name, std::ios::binary);
        if (!file.seekg(offset)) return -1;
        file.read(reinterpret_cast<char*>(data), size);
        *read = file.gcount();
        return file.bad() ? -1 : 0;
    };
    scotland::Course course;
    course.load(host);

    auto wall = start(course, 287 * 64 + 24, 353, 6);
    wall.input |= right;
    wall.step();
    check(wall.field[0].lateral == 355 && wall.field[0].speed < speed &&
          wall.field[0].progress > 287 * 64 + 24, "side wall blocks sideways motion and lets the car slide");
    for (int tick = 0; tick < 6; ++tick) wall.step();
    check(wall.field[0].lateral == 355, "sustained steering stays on the near side of the wall");
    wall.input = throttle | left;
    wall.step();
    check(wall.field[0].lateral < 355, "steering away releases wall contact");

    const double wall_front = 286 * 64 - 20;
    auto frontal = start(course, wall_front - 3, 400);
    frontal.step();
    check(frontal.field[0].progress == wall_front && frontal.field[0].speed < speed / 2,
          "head-on wall contact stops forward progress and cuts speed");
    frontal.input |= left;
    for (int tick = 0; tick < 30; ++tick) frontal.step();
    check(frontal.field[0].progress > wall_front && frontal.field[0].lateral < 355,
          "steering with throttle can recover from a head-on wall contact");

    auto scenery = start(course, 8 * 64 + 4, 429, 6);
    scenery.input |= right;
    scenery.step();
    check(scenery.field[0].lateral == 433 && scenery.field[0].speed < speed,
          "solid roadside scenery uses the contact bounds from its MAW sprite");

    auto bump = start(course, 4 * 64 - 27, 420);
    bump.step();
    check(bump.field[0].speed < speed && bump.field[0].progress > 4 * 64 - 23,
          "bump slows the car and lets it continue forward");
    const auto bumped_speed = bump.field[0].speed;
    bump.step();
    check(bump.field[0].speed > bumped_speed, "continuous bump contact applies the speed loss once");

    auto sign = start(course, course.length() + 4, 0);
    for (int tick = 0; tick < 11; ++tick) sign.step();
    check(sign.field[0].progress > course.length() + 56 && sign.field[0].speed > speed,
          "car passes under the elevated start banner without a collision");

    auto catch_up = start(course, course.length() - 11, -128);
    catch_up.camera.fly_in = 0;
    catch_up.camera.x = 128;
    catch_up.field[1].progress = 11;
    catch_up.field[1].speed = 65536;
    catch_up.step();
    const auto& driver = catch_up.field[0];
    const auto& leader = catch_up.field[1];
    check(std::abs(std::remainder(leader.progress - driver.progress, course.length()) - 20) < 0.00001 &&
          driver.speed < speed && driver.lap == 0, "rear-end contact keeps the gap across the lap seam");

    check(catch_up.car_impact && catch_up.car_impact->visible && catch_up.car_impact->start_tick == catch_up.ticks,
          "rear-end contact starts an impact animation");
    catch_up.course.graphics_mode = 0;
    constexpr int impact_ticks = scotland::CarImpact::ticks_per_frame;
    const int impact_start = catch_up.ticks;
    for (int image = 0; image < scotland::CarImpact::frames; ++image) {
        catch_up.ticks = impact_start + image * impact_ticks;
        catch_up.draw();
        auto with_impact = catch_up.frame;
        catch_up.car_impact->visible = false;
        catch_up.draw();
        catch_up.car_impact->visible = true;
        check(with_impact != catch_up.frame, "impact image changes the framebuffer");
        constexpr int size = scotland::CarImpact::size;
        // Graphics mode zero presents world row five at displayed row one.
        const int x = catch_up.car_impact->x;
        const int y = catch_up.car_impact->y - 4;
        for (int row = 0; row < size; ++row)
            for (int col = 0; col < size; ++col) {
                uint8_t pixel = course.impact_sprites[(image * size + row) * size + col];
                if (pixel) catch_up.frame[(y + row) * scotland::width + x + col] = pixel;
            }
        check(with_impact == catch_up.frame, "the correct sprite frame is stamped at the contact point");
    }
    catch_up.field[1].progress = catch_up.field[0].progress + 100;
    catch_up.ticks = impact_start + scotland::CarImpact::frames * impact_ticks - 1;
    catch_up.step();
    check(!catch_up.car_impact, "the impact expires after four frames");

    auto rear = start(course, 284 * 64 + 31, -128);
    rear.field[0].speed = 65536;
    rear.field[1].progress = rear.field[0].progress - 22;
    rear.field[1].speed = speed;
    rear.step();
    check(rear.field[0].progress - rear.field[1].progress == 20 &&
          rear.field[0].speed > 2 * 65536 - 2500 && rear.field[1].speed < speed,
          "an opponent approaching from behind also hits the player");

    auto side = start(course, 284 * 64 + 31, -45, -6);
    side.input |= left;
    side.field[1].progress = side.field[0].progress;
    side.field[1].speed = speed;
    side.step();
    check(side.field[0].lateral - side.field[1].lateral == 82 && side.field[0].speed < speed,
          "cars travelling alongside each other collide when one steers into the other");

    auto near_miss = start(course, 284 * 64 + 31, -44);
    near_miss.field[1].progress = near_miss.field[0].progress + 22;
    near_miss.field[1].speed = 65536;
    near_miss.step();
    check(near_miss.field[0].speed > speed && !near_miss.car_impact &&
          near_miss.field[1].progress - near_miss.field[0].progress < 20,
          "an opponent with lateral clearance can be overtaken");
}
