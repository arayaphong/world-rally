#include "road_controller.h"
#include "road_ai.h"

#include <algorithm>
#include <cstdlib>

namespace road {

FireRequests sample_fire_requests(const RaceSimulation& sim)
{
    // Decide for the entire grid before cooldowns or newly fired weapons change it.
    FireRequests fire{};
    for (int i = 0; i < cars; ++i) {
        const auto& controls = sim.field[i].controls;
        fire[i] = controls.is_human() ? (controls.buttons() & kFire) != 0 : ai_wants_fire(sim, i);
    }
    return fire;
}

DriverCommand sample_driver_command(const RaceSimulation& sim, int index)
{
    // Sample movement after weapon dispatch so AI sees mines dropped this tick.
    const Car& car = sim.field[index];
    const bool human = car.controls.is_human();
    uint32_t flags = human ? car.controls.buttons() : ai_input(sim, index);
    int32_t amount = WRF_STEERING_FULL;
    if (const int32_t wheel = human ? car.controls.steering() : 0; wheel && !(flags & (kLeft | kRight))) {
        flags |= wheel < 0 ? kLeft : kRight;
        amount = std::min(std::abs(wheel), int32_t(WRF_STEERING_FULL));
    }
    if (human && car.items.reverse_ticks > 0) {
        const uint32_t swapped = ((flags & kLeft) ? kRight : 0u) | ((flags & kRight) ? kLeft : 0u);
        flags = (flags & ~(kLeft | kRight)) | swapped;
    }
    if (sim.weapons.quake_owner >= 0 && index != sim.weapons.quake_owner)
        flags |= kJump;
    return {flags, human, amount};
}

double sample_lateral_step(RaceSimulation& sim, int index, uint32_t speed_limit)
{
    const double step = ai_steering_step(sim, index, speed_limit);
    return sim.field[index].items.reverse_ticks > 0 ? -step : step;
}

}  // namespace road
