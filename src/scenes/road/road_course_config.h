#pragma once
#include "road.h"
#include <cstddef>
#include <cstdint>

namespace road {

struct CourseConfig {
    uint32_t id{};
    const char* name{};
    uint32_t music_track{};
    const char* ground_png{};
    unsigned ground_w{};
    unsigned ground_h{};
    const char* sky_png{};
    const char* skyline_png{};
    unsigned sky_h{};
    unsigned skyline_h{};
    const char* objects_prefix{};
    unsigned object_count{};
    const char* object_contacts_path{};
    const char* textures_prefix{};
    unsigned texture_count{};
    const char* minimap_png{};
    const char* obj_path{};
    const char* map_path{};
    const char* pos_path{};
    const Wall* walls{};
    size_t wall_count{};
    std::array<Surface, 8> surfaces{};
    CourseAi ai;
};

const CourseConfig* find_course_config(uint32_t course_id);

}  // namespace road
