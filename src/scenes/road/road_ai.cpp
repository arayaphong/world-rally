#include "road_ai.h"
#include "road_sim_physics.h"
#include <algorithm>
#include <cmath>

namespace road {

uint32_t ai_input(const RaceSimulation& sim, int index)
{
    (void)sim;
    (void)index;
    return kAccelerate;
}

double ai_lateral_step(const RaceSimulation& sim, int index)
{
    const Car& car = sim.field[index];
    // Opponents track their grid lanes and move aside for a nearby car.
    double lane = index % 2 ? -128 : 128;
    const Car& lead = sim.field[(index + cars - 1) % cars];
    if (lead.progress > car.progress && lead.progress - car.progress < 100 &&
        std::abs(lead.lateral - lane) < 80)
        lane += lane > 0 ? 118 : -118;
    return std::clamp(lane - car.lateral, -1.6, 1.6);
}

}  // namespace road
