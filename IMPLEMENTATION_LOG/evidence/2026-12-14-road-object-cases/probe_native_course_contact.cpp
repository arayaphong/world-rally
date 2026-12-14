#include "road.h"

#include <algorithm>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <map>
#include <string_view>

namespace {
constexpr unsigned target_row = 4, sprite_id = 9;
constexpr uint32_t throttle = 0x20000000, initial_speed = 0x28000;

scotland::Car advance(const scotland::Course& course, int lateral, bool with_bump, uint32_t speed)
{
    scotland::Race race;
    race.course = course;
    if (!with_bump) {
        race.course.obstacles[course.rows[target_row].group].clear();
    }
    race.countdown = 0;
    race.input = throttle;
    race.field[0].progress = target_row * scotland::section;
    race.field[0].lateral = lateral;
    race.field[0].speed = speed;
    for (int slot = 1; slot < scotland::cars; ++slot) {
        auto& opponent = race.field[slot];
        opponent.id = slot;
        opponent.progress = 1024 + slot * scotland::section;
        opponent.lateral = slot % 2 ? -128 : 128;
    }
    race.step();
    return race.field[0];
}

void inventory(const scotland::Course& course)
{
    struct Counts { size_t placements{}, boxes{}; };
    std::map<unsigned, Counts> by_id;
    for (const auto& row : course.rows) {
        for (const auto& object : course.groups[row.group]) ++by_id[object.id].placements;
        for (const auto& box : course.obstacles[row.group]) ++by_id[box.id].boxes;
    }
    std::cout << "object_id,placements,contact_boxes\n";
    for (const auto& [id, counts] : by_id) {
        std::cout << id << ',' << counts.placements << ',' << counts.boxes << '\n';
    }
}
}

int main(int argc, char** argv)
{
    const bool speed_cases = argc == 3 && std::string_view(argv[2]) == "--speed";
    const bool inventory_only = argc == 3 && std::string_view(argv[2]) == "--inventory";
    if (argc != 2 && !speed_cases && !inventory_only) return 2;
    std::filesystem::path install(argv[1]);
    wrf_host_v2 host{};
    host.context = &install;
    host.read_resource = [](void* context, const char* name, uint64_t offset, uint8_t* data,
                            uint32_t size, uint32_t* count) -> int32_t {
        const auto& root = *static_cast<const std::filesystem::path*>(context);
        std::ifstream file(root / name, std::ios::binary);
        if (!file.seekg(offset)) return -1;
        file.read(reinterpret_cast<char*>(data), size);
        *count = file.gcount();
        return file.bad() ? -1 : 0;
    };
    scotland::Course course;
    course.load(host);
    if (inventory_only) {
        inventory(course);
        return 0;
    }
    const auto group = course.rows[target_row].group;
    const auto& obstacles = course.obstacles[group];
    auto target = std::find_if(obstacles.begin(), obstacles.end(), [](const scotland::Obstacle& obstacle) {
        return obstacle.id == sprite_id && obstacle.bump && obstacle.left == 406 && obstacle.right == 434
            && obstacle.near == -4 && obstacle.far == 4;
    });
    if (target == obstacles.end()) {
        std::cerr << "LEVEL00 row 4 target geometry was not loaded\n";
        return 1;
    }
    const auto bump = *target;
    for (auto& list : course.obstacles) list.clear();
    for (auto& row : course.rows) row.heading = 0;
    course.obstacles[group].push_back(bump);
    if (speed_cases) {
        constexpr int lateral = 474;
        const auto baseline = advance(course, lateral, false, initial_speed);
        const int64_t acceleration = int64_t(baseline.speed) - initial_speed;
        std::cout << "speed_at_contact,start_speed,clear_speed,with_bump_speed\n";
        for (uint32_t speed : {initial_speed - 1, initial_speed, initial_speed + 1}) {
            const auto start = uint32_t(int64_t(speed) - acceleration);
            const auto clear = advance(course, lateral, false, start);
            const auto with_bump = advance(course, lateral, true, start);
            if (clear.speed != speed || clear.lateral != lateral || with_bump.lateral != lateral
                || clear.progress != with_bump.progress) {
                std::cerr << "fixture did not produce a straight bump approach at the requested speed\n";
                return 1;
            }
            std::cout << speed << ',' << start << ',' << clear.speed << ',' << with_bump.speed << '\n';
        }
        return 0;
    }
    std::cout << "lateral,clear_speed,with_bump_speed,clear_distance,with_bump_distance\n";
    for (int lateral : {474, 475, 476}) {
        const auto clear = advance(course, lateral, false, initial_speed);
        const auto with_bump = advance(course, lateral, true, initial_speed);
        std::cout << lateral << ',' << clear.speed << ',' << with_bump.speed << ','
                  << clear.progress << ',' << with_bump.progress << '\n';
        if (with_bump.lateral != lateral || clear.lateral != lateral || clear.speed < initial_speed) {
            std::cerr << "fixture missed the straight approach or minimum speed\n";
            return 1;
        }
    }
}
