#include "road_collision.h"

#include <algorithm>

namespace road {
namespace {

// The picture of an impact goes on while the same cars stay together. A new one takes a free place, or the oldest.
CarImpact& place_for(std::array<CarImpact, RaceSimulation::kMaxCarImpacts>& impacts)
{
    const auto free = std::ranges::find(impacts, false, &CarImpact::active);
    return free != impacts.end() ? *free : *std::ranges::min_element(impacts, {}, &CarImpact::start_tick);
}

void place_on_screen(RaceSimulation& sim, CarImpact& impact, const Car& a, const Car& b)
{
    constexpr int car_row = 87; // the bottom of a car on level ground
    const double elevation = (sim.track.elevation_at(a.progress) + sim.track.elevation_at(b.progress)) / 2;
    impact.x = (width - CarImpact::size) / 2 + sim.camera.x + floor_to_int(impact.lateral);
    impact.y = car_row + sim.camera.y - floor_to_int(elevation) - car_height / 2;
    impact.visible = true;
}

}  // namespace

void record_car_impacts(RaceSimulation& sim, const CollidingPairList& pairs, const Speeds& speeds_before)
{
    for (const auto& [a, b] : pairs.view()) {
        const auto known = std::ranges::find_if(sim.car_impacts, [&](const CarImpact& impact) {
            return impact.active && impact.car_a == a && impact.car_b == b;
        });
        const bool started = known == sim.car_impacts.end();
        CarImpact& impact = started ? place_for(sim.car_impacts) : *known;
        if (started) impact = {.start_tick = sim.race.ticks, .car_a = a, .car_b = b, .active = true};

        const Car& car_a = sim.field[a];
        const Car& car_b = sim.field[b];
        impact.progress = car_a.progress + sim.track.shortest_way(car_a.progress, car_b.progress) / 2;
        impact.lateral = (car_a.lateral + car_b.lateral) / 2;
        impact.height_fp = static_cast<std::int32_t>(
            (std::int64_t{car_a.effective_height()} + car_b.effective_height()) / 2);

        // The player sees an impact only when their own car was moving.
        const bool moving = a == sim.player || b == sim.player ? speeds_before[sim.player] > 0
                                                               : speeds_before[a] > 0 || speeds_before[b] > 0;
        if (moving) place_on_screen(sim, impact, car_a, car_b);
        if (started)
            sim.report({.kind = RaceEventKind::car_impact, .x = impact.x, .y = impact.y,
                        .distance = impact.progress, .lateral = impact.lateral,
                        .attacker = a, .victim = b, .flag = impact.visible});
    }
}

}  // namespace road
