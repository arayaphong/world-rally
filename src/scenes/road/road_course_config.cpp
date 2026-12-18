#include "road_course_config.h"
#include <array>
#include <iterator>

namespace road {
namespace {
#include "road_walls.inc"

constexpr std::array<Surface, 8> surfaces_00{{
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 2, 0, 0, 0},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0, 0xc000, 0x4000},
    {0.6875, TyreSpray::water, 14, 1, 0, 0, 0, 0x88000, 0xd000},
    {1, TyreSpray::water, 0, 1, 0, 0, 0, 0x20000, 0x10000},
}};

constexpr std::array<Surface, 8> surfaces_01{{
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {1.125, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1.125, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1.125, TyreSpray::dust, 0, 1, 0, 0, 0},
    {0.75, TyreSpray::dust, 0, 5, 0, 0, 0},
    {0.75, TyreSpray::dust, 0, 5, 0, 0, 0},
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {1.125, TyreSpray::dust, 0, 1, 0, 0, 0},
}};

constexpr std::array<Surface, 8> surfaces_02{{
    {0.625, TyreSpray::dust, 0, 3, 0, 210, 0, 0x88000, 0x4000},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {0.625, TyreSpray::dust, 0, 3, 0, 210, 0, 0x88000, 0x4000},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
}};

constexpr std::array<Surface, 8> surfaces_03{{
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
}};

constexpr std::array<Surface, 8> surfaces_10{{
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
}};

constexpr std::array<Surface, 8> surfaces_11{{
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {0.625, TyreSpray::dust, 0, 3, 0, 210, 0, 0x88000, 0x4000},
}};

constexpr std::array<Surface, 8> surfaces_12{{
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 2, 0, 0, 0},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0, 0xc000, 0x4000},
    {0.6875, TyreSpray::water, 14, 1, 0, 0, 0, 0x88000, 0xd000},
    {1, TyreSpray::water, 0, 1, 0, 0, 0, 0x20000, 0x10000},
}};

constexpr std::array<Surface, 8> surfaces_13{{
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {1, TyreSpray::dust, 0, 2, 0, 0, 4},
    {1, TyreSpray::dust, 0, 2, 0, 0, 4},
    {1, TyreSpray::dust, 0, 2, 0, 0, 3},
    {0.625, TyreSpray::dust, 0, 3, 0, 210, 0, 0x88000, 0x4000},
    {0.6875, TyreSpray::water, 14, 0, 0, 0, 7, 0x88000, 0x10000},
    {0.6875, TyreSpray::water, 14, 0, 0, 0, 6, 0x88000, 0x10000},
}};

constexpr std::array<Surface, 8> surfaces_20{{
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {0.625, TyreSpray::dust, 0, 3, 0, 210, 0, 0x88000, 0x4000},
}};

constexpr std::array<Surface, 8> surfaces_21{{
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 5, 0, 0, 0},
    {1, TyreSpray::dust, 0, 5, 0, 0, 0},
    {0.6875, TyreSpray::water, 14, 1, 0, 0, 0, 0x88000, 0xd000},
    {1, TyreSpray::dust, 0, 0, 0, 0, 0},
}};

constexpr std::array<Surface, 8> surfaces_22{{
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {1, TyreSpray::dust, 0, 2, 0, 0, 4},
    {1, TyreSpray::dust, 0, 2, 0, 0, 4},
    {1, TyreSpray::dust, 0, 2, 0, 0, 3},
    {0.625, TyreSpray::dust, 0, 3, 0, 210, 0, 0x88000, 0x4000},
    {0.6875, TyreSpray::water, 14, 0, 0, 0, 7, 0x88000, 0x10000},
    {0.6875, TyreSpray::water, 14, 0, 0, 0, 6, 0x88000, 0x10000},
}};

constexpr std::array<Surface, 8> surfaces_23{{
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
}};

constexpr std::array<Surface, 8> surfaces_30{{
    {0.625, TyreSpray::dust, 0, 3, 0, 210, 0, 0x88000, 0x4000},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {0.625, TyreSpray::dust, 0, 3, 0, 210, 0, 0x88000, 0x4000},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
}};

constexpr std::array<Surface, 8> surfaces_31{{
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 5, 0, 0, 0},
    {1, TyreSpray::dust, 0, 5, 0, 0, 0},
    {0.6875, TyreSpray::water, 14, 1, 0, 0, 0, 0x88000, 0xd000},
    {1, TyreSpray::dust, 0, 0, 0, 0, 0},
}};

constexpr std::array<Surface, 8> surfaces_32{{
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
}};

constexpr std::array<Surface, 8> surfaces_33{{
    {1, TyreSpray::dust, 0, 1, 0, 0, 0},
    {1, TyreSpray::dust, 0, 2, 0, 0, 0},
    {1, TyreSpray::dust, 0, 2, 0, 0, 0},
    {1, TyreSpray::dust, 0, 2, 0, 0, 0},
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
    {0.625, TyreSpray::dust, 0, 3, 0, 0, 0, 0x88000, 0x4000},
}};

constexpr CourseConfig kCourses[] = {
#define WRF_COURSE(symbol, code, objects, textures, music, bg, name, label, caption, laps, sky_h, \
                   full_pace_laps, pace, factor, tactics, delay) \
    {WRF_COURSE_##symbol, name, music, \
     "assets/BACK/BLOX" #code ".png", 640, 512, \
     "assets/BACK/SKY" #code "AP2.png", "assets/BACK/SKY" #code "AP1.png", sky_h, sky_h, \
     "assets/OBJS/OBJS" #code "/", objects, "assets/OBJS/OBJS" #code "_contacts.txt", \
     "assets/TEXT/TEXT" #code "/", textures, "assets/MAP/LEVEL" #code ".png", \
     "assets/MAP/LEVEL" #code ".OBJ", "assets/MAP/LEVEL" #code ".MAP", "assets/MAP/LEVEL" #code ".POS", \
     walls_##code, std::size(walls_##code), surfaces_##code, \
     {full_pace_laps, pace, factor, tactics, delay}},
#include "courses.def"
#undef WRF_COURSE
};

constexpr bool valid_course_order()
{
    for (size_t i = 0; i < std::size(kCourses); ++i) {
        if (kCourses[i].id != i + 1) return false;
    }
    return std::size(kCourses) == WRF_COURSE_COUNT;
}
static_assert(valid_course_order(), "courses.def must match the ABI course IDs");
}  // namespace

const CourseConfig* find_course_config(uint32_t course_id)
{
    if (!course_id || course_id > std::size(kCourses)) return nullptr;
    return &kCourses[course_id - 1];
}

}  // namespace road
