#pragma once
#include "host.h"
#include "road.h"
#include <cstdint>

namespace road {

// Tells how strongly the pad shakes when the player hits something or lands.
class RoadRumble {
public:
    // In percent, for the events of the last tick. 0 leaves the pad as it is.
    unsigned strength(const RaceSimulation& sim);

private:
    bool jumping_{}; // from the takeoff until the last bounce
};

// Play the sounds of what has just happened, and log it for the tests.
void report_events(const wrf::Host& host, const RaceSimulation& sim);

// The sounds that go on until they change: the engine and the skidding tyres.
class DrivingSounds {
public:
    void start(const wrf::Host& host, const RaceSimulation& sim);
    // The cars stand still while the race is paused, and after it.
    void update(const wrf::Host& host, const RaceSimulation& sim, bool paused);

private:
    struct Engine {
        unsigned speed{}; // km/h
        bool throttle{};
        bool operator==(const Engine&) const = default;
    };
    static Engine engine_of(const RaceSimulation& sim, bool driving);

    Engine engine_;
    std::uint32_t skid_{}; // 0 while the tyres grip
};

}  // namespace road
