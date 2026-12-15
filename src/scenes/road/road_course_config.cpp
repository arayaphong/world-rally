#include "road_course_config.h"
#include <array>

namespace road {
namespace {
#include "road_walls.inc"

constexpr std::array<Surface, 8> scotland_surfaces{{
    {0.625, TyreSpray::dust, 0},
    {1.0, TyreSpray::dust, 0},
    {1.0, TyreSpray::dust, 0},
    {1.0, TyreSpray::dust, 0},
    {1.0, TyreSpray::dust, 0},
    {1.0, TyreSpray::dust, 0},
    {0.6875, TyreSpray::water, 14},
    {1.0, TyreSpray::water, 0},
}};

constexpr CourseConfig kCourses[] = {
    {
        WRF_COURSE_SCOTLAND,
        "Scotland",
        5,
        "assets/BACK/BLOX00.png",
        640,
        512,
        "assets/BACK/SKY00AP2.png",
        "assets/BACK/SKY00AP1.png",
        100,
        100,
        "assets/OBJS/OBJS00/",
        29,
        "assets/OBJS/OBJS00_contacts.txt",
        "assets/TEXT/TEXT00/",
        20,
        "assets/MAP/LEVEL00.png",
        "assets/MAP/LEVEL00.OBJ",
        "assets/MAP/LEVEL00.MAP",
        "assets/MAP/LEVEL00.POS",
        walls,
        sizeof(walls) / sizeof(walls[0]),
        scotland_surfaces,
    },
};
}  // namespace

const CourseConfig* find_course_config(uint32_t course_id)
{
    for (const auto& config : kCourses) {
        if (config.id == course_id) return &config;
    }
    return nullptr;
}

}  // namespace road
