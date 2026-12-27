#include "road_ai.h"
#include "road_controller.h"

#include <algorithm>
#include <array>
#include <cmath>

namespace road {
namespace {

// ROAD.EXE LE 0x5ca50 (grid-rank pace drops across the 7 AI opponents).
constexpr std::array<std::uint32_t, cars - 1> pace_drops{0x2d00, 0x2400, 0x1f00, 0x3000, 0x2600, 0x3100, 0x2100};
constexpr std::uint32_t short_race_drop = 0x8000;
constexpr std::int64_t slowest_pace = 0x30000, largest_correction = 0x20000;

// The distance at which a car of this pace should be by now. It has the same place on the grid in each course.
std::int64_t expected_distance(const RaceSimulation& sim, int index)
{
    const std::int64_t pace = sim.field[index].ai_base_pace;
    return sim.track.length() - 1000 + (cars - 1 - index) * 64 + (pace * sim.race.ticks >> 16) +
           (pace * sim.track.ai.pace_factor >> 16);
}

bool is_in_the_way(const TrackData& track, const Car& car, int index, const MovingObject& object)
{
    if (!object.alive || object.id >= track.object_descriptors.size() ||
        (object.owner_car == index && object.spawn_grace_ticks > 0))
        return false;
    const ObjectKind kind = track.object_descriptors[object.id].kind;
    const bool prop = kind == ObjectKind::drifting_prop;
    const bool mine = kind == ObjectKind::weapon_hazard && (object.is<SlidingHazard>() || object.is<WaveMine>());
    if (!prop && !mine) return false;
    const double ahead = track.way_ahead(std::floor(car.progress), object.distance);
    return ahead >= 8 && ahead <= (prop ? 200 : 140) && std::abs(object.lateral - car.lateral) <= 57;
}

}  // namespace

void init_opponents(RaceSimulation& sim)
{
    const CourseAi& ai = sim.track.ai;
    std::uint32_t pace = ai.lead_pace - (sim.race.lap_limit < ai.full_pace_laps ? short_race_drop : 0);
    std::size_t rival = 0;
    for (int i = 0; i < cars; ++i) {
        Car& car = sim.field[i];
        car.ai_weave = 0;
        car.ai_weave_dir = i % 2 ? -1 : 1;
        car.ai_base_pace = car.ai_live_pace = car.controls.is_human() ? 0 : pace;
        // The car of a driver takes no place in the table. In a demo there are eight rivals.
        if (!car.controls.is_human() && rival < pace_drops.size()) pace -= pace_drops[rival++];
    }
}

void update_opponents_pace(RaceSimulation& sim)
{
    for (int i = 0; i < cars; ++i) {
        Car& car = sim.field[i];
        if (car.controls.is_human()) continue;
        const std::int64_t behind = expected_distance(sim, i) - floor_to_int(car.progress);
        const std::int64_t correction = std::clamp(behind * 1024, -largest_correction, largest_correction);
        car.ai_live_pace = static_cast<std::uint32_t>(std::max(slowest_pace, car.ai_base_pace + correction));
    }
}

std::uint32_t ai_input(const RaceSimulation& sim, int index)
{
    const Car& car = sim.field[index];
    const double look_ahead = car.speed >= 0x78000 ? section : 0;
    const bool jump = sim.track.segment_at(row_of(car.progress + look_ahead)).ai_jump ||
                      std::ranges::any_of(sim.moving_objects, [&](const MovingObject& object) {
                          return is_in_the_way(sim.track, car, index, object);
                      });
    return kAccelerate | (jump ? kJump : 0);
}

}  // namespace road
