#pragma once
#include "road.h"
#include <array>
#include <cstdint>
#include <span>
#include <string_view>

namespace road {

// What the game knows of a course besides its files. The level is a pair of digits in their names.
struct CourseConfig {
    std::uint32_t id{};
    std::string_view level;
    const char* name{};
    unsigned music_track{};
    unsigned object_count{};
    unsigned texture_count{}; // of the walls
    int sky_height{};
    std::span<const Wall> walls;
    std::array<Surface, 8> surfaces{};
    CourseAi ai;
};

// Null if there is no such course.
const CourseConfig* find_course_config(std::uint32_t course_id);

}  // namespace road
