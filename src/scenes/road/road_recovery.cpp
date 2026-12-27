#include "road_recovery.h"
#include "road_controller.h"
#include "road_height.h"

#include <algorithm>

namespace road {
namespace {

constexpr int wait_ticks = 80, blink_ticks = 8;

void start_recovery(const TrackData& track, Car& car)
{
    // To the next row with a road in the middle.
    int rows = 1;
    const int row = row_of(car.progress);
    while (rows <= static_cast<int>(track.rows.size()) &&
           track.surface_by_code(track.segment_at(row + rows).surface[1]).type != 0)
        ++rows;
    car.recovery = {.delay = wait_ticks, .distance = rows * section * fixed_one};
    car.items.clear_effects();
    car.turn_drag = 0;
    car.turn_ticks = 0;
    car.turn_force = 0;
    car.lateral_adjustment = 0;
    car.lateral_target = 0;
    car.lateral_timer = 0;
    car.steering_fp = 0;
}

// A car that fell out of the world comes up again from where it was.
void raise(CarHeight& height)
{
    if (!has_any_flag(height.last_flags, HeightFlag::return_offset)) {
        height.lift = 0;
        height.drop = height.over_void ? void_depth * fixed_one : 0;
    }
    height.drop = std::max(0, height.drop - 2 * fixed_one);
    height.flags = (height.flags & ~HeightFlag::airborne_mask) | HeightFlag::contact;
    height.arc = 0;
}

void move_to_road(const TrackData& track, Car& car)
{
    CarRecovery& way = car.recovery;
    if (++way.cycle >= blink_ticks) {
        way.cycle = 0;
        way.blink = !way.blink;
    }
    const std::int32_t step = std::min(way.distance >> 5, 4 * fixed_one);
    car.progress += from_fixed(step);
    way.distance -= step;

    const double target = track.segment_at(row_of(car.progress + from_fixed(way.distance))).recovery_lateral;
    if (car.lateral >= target - 2 && car.lateral <= target + 2 && way.distance < fixed_one) {
        car.height.flags &= ~(HeightFlag::recover | HeightFlag::return_offset);
        way.blink = false;
    } else {
        car.lateral += (target - car.lateral) / 30;
    }
}

}  // namespace

std::uint32_t step_water(Car& car, unsigned depth, std::uint32_t buttons)
{
    const std::uint32_t target = depth << 16;
    if (target == 0) {
        car.water_depth -= std::min(car.water_depth, car.recovering() ? 0x10000u : car.speed >> 2);
    } else if (car.water_depth != target) {
        buttons &= ~kJump;
        if (!car.airborne()) car.water_depth = std::min(target, car.water_depth + std::max(car.speed >> 4, 0x4000u));
    }
    return buttons;
}

void step_recovery(RaceSimulation& sim, Car& car)
{
    const bool fell = has_any_flag(car.height.flags, HeightFlag::return_offset);
    if (!has_any_flag(car.height.last_flags, HeightFlag::recover)) {
        start_recovery(sim.track, car);
        // The end of a fall has already told it.
        if (car.controls.is_human() && !fell)
            sim.report({.kind = RaceEventKind::recovery_start, .distance = car.progress, .lateral = car.lateral});
    }
    if (fell) raise(car.height);
    car.steer = 0;
    car.speed = 0;
    if (--car.recovery.delay < 0 && !car.airborne()) move_to_road(sim.track, car);
}

}  // namespace road
