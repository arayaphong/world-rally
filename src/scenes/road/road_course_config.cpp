#include "road_course_config.h"
#include <cstddef>

namespace road {
namespace {
#include "road_walls.inc"

// ROAD keeps eight surfaces for each course. The rows of the road choose one of them for each side.
constexpr Surface plain{};
constexpr Surface grip{.speed_factor = 1.125};
constexpr Surface drifting{.turn_drag_divisor = 0x4000};
constexpr Surface shoulder{.speed_factor = 0.625, .id = 3, .turn_delay_factor = 0x88000, .turn_drag_divisor = 0x4000};
constexpr Surface bumpy_shoulder = [] {
    Surface surface = shoulder;
    surface.edge_timer = 210;
    return surface;
}();
constexpr Surface surface_0{.id = 0}, surface_2{.id = 2}, surface_5{.id = 5};
constexpr Surface slow_5{.speed_factor = 0.75, .id = 5};
constexpr Surface wet{.spray = TyreSpray::water, .turn_delay_factor = 0x20000, .turn_drag_divisor = 0x10000};
constexpr Surface water{.speed_factor = 0.6875, .spray = TyreSpray::water, .water_depth = 14,
                        .turn_delay_factor = 0x88000, .turn_drag_divisor = 0xd000};

// Two tiles take turns, and each names the other.
constexpr Surface flowing(std::uint16_t next) { return {.id = 2, .anim_next = next}; }
constexpr Surface deep_water(std::uint16_t next)
{
    return {.speed_factor = 0.6875, .spray = TyreSpray::water, .water_depth = 14, .id = 0, .anim_next = next,
            .turn_delay_factor = 0x88000, .turn_drag_divisor = 0x10000};
}

using Surfaces = std::array<Surface, 8>;
constexpr Surfaces surfaces_00{shoulder, plain, plain, surface_2, plain, drifting, water, wet};
constexpr Surfaces surfaces_01{shoulder, grip, grip, grip, slow_5, slow_5, shoulder, grip};
constexpr Surfaces surfaces_02{bumpy_shoulder, plain, bumpy_shoulder, plain, shoulder, shoulder, shoulder, shoulder};
constexpr Surfaces surfaces_03{plain, plain, plain, plain, plain, shoulder, shoulder, shoulder};
constexpr Surfaces surfaces_10{plain, plain, plain, plain, plain, plain, plain, plain};
constexpr Surfaces surfaces_11{shoulder, shoulder, plain, plain, plain, plain, plain, bumpy_shoulder};
constexpr Surfaces surfaces_12 = surfaces_00;
constexpr Surfaces surfaces_13{shoulder, shoulder, flowing(4), flowing(4), flowing(3), bumpy_shoulder, deep_water(7), deep_water(6)};
constexpr Surfaces surfaces_20 = surfaces_11;
constexpr Surfaces surfaces_21{shoulder, shoulder, shoulder, plain, surface_5, surface_5, water, surface_0};
constexpr Surfaces surfaces_22 = surfaces_13;
constexpr Surfaces surfaces_23{shoulder, shoulder, shoulder, shoulder, shoulder, shoulder, plain, plain};
constexpr Surfaces surfaces_30 = surfaces_02;
constexpr Surfaces surfaces_31 = surfaces_21;
constexpr Surfaces surfaces_32 = surfaces_03;
constexpr Surfaces surfaces_33{plain, surface_2, surface_2, surface_2, shoulder, shoulder, shoulder, shoulder};

constexpr std::array<CourseConfig, WRF_COURSE_COUNT> courses{{
#define WRF_COURSE(symbol, code, objects, textures, music, bg, name, label, caption, laps, sky_h, \
                   full_pace_laps, pace, factor, tactics, delay) \
    {WRF_COURSE_##symbol, #code, name, music, objects, textures, sky_h, walls_##code, surfaces_##code, \
     {full_pace_laps, pace, factor, tactics, delay}},
#include "courses.def"
#undef WRF_COURSE
}};

static_assert([] {
    for (std::size_t i = 0; i < courses.size(); ++i)
        if (courses[i].id != i + 1) return false;
    return true;
}(), "courses.def must have the order of the course ids");
}  // namespace

const CourseConfig* find_course_config(std::uint32_t course_id)
{
    return course_id >= 1 && course_id <= courses.size() ? &courses[course_id - 1] : nullptr;
}

}  // namespace road
