#pragma once
#include "road_units.h"
#include "road_walls.h"
#include <algorithm>
#include <array>
#include <cstddef>
#include <cstdint>
#include <vector>

namespace wrf {
struct Setup;
}

namespace road {
struct RaceSimulation;

// Everything that the camera sees in one moment, for any way of drawing it. It says what is there and in which state,
// in the units of the road, but neither the picture that shows it nor its place on the screen.
//
// A depth is the way ahead along the road. The player's car is at the depth of one section. Lateral places count from
// the middle of the road to the right, and the camera's x from there to the left.

struct ViewCamera {
    int x{}, y{};  // y is the height, counted like the elevation of the road
    int slope{};   // it looks down by this much, with 16 bits after the point
    // The columns of the two pictures behind the road, with 17 bits after the point.
    std::int64_t front_scroll{}, back_scroll{};
    int rotation{}; // how far the player lets the picture turn: 0 for not at all, up to 3
    int tilt{};     // how far it turns now, to the right, in parts of 512 of a full turn
    bool operator==(const ViewCamera&) const = default;
};

struct ViewRow {
    int elevation{};
    std::array<unsigned, 3> surface{}; // left of the road, the road and right of it
    bool operator==(const ViewRow&) const = default;
};

// A thing beside the road or on it.
struct ViewThing {
    unsigned id{};      // of the object, or of the wall in the table of the course
    const Wall* wall{}; // null for an object
    int lateral{}, drop{}, depth{}; // the drop is how far below the road it stands. Above, it is negative.
    bool operator==(const ViewThing&) const = default;
};

struct ViewCar {
    int driver{};
    bool player{};
    int lateral{}, depth{};
    std::int32_t height{}; // with 16 bits after the point, counted like the elevation of the road
    double steering{};     // from -1 to 1
    int rise{};            // of the road in the row where the car is
    int water{};           // the depth of the water that it stands in
    int wheel_phase{};     // 0 or 1, for the turn of the wheels
    bool second_color{}, flashes{}, named{};
    TyreSpray spray{TyreSpray::none};
    bool operator==(const ViewCar&) const = default;
};

// Sparks between two cars.
struct ViewImpact {
    int age{};    // in ticks
    bool player{}; // one of the cars is the player's
    int x{}, y{};  // from the camera when the cars last touched: to the right, and down to the road
    int lateral{}, depth{};
    std::int32_t height{}; // like that of a car
    int front_depth{};     // of the nearer car, or of the sparks if they are nearer
    bool operator==(const ViewImpact&) const = default;
};

struct WorldView {
    ViewCamera camera;
    int ticks{};        // of the race, for things that repeat
    int engine_phase{}; // 0 or 1, for the shake of the engines
    bool plain_ground{}; // the player wants no pictures on the ground

    int first_row{}; // of the course, under the player's car
    int passed{}; // how much of the row under the player's car lies behind it
    std::array<ViewRow, view_distance / section + 3> rows{}; // from the one before that row on
    // How far the road has bent to the side at each depth.
    std::array<std::int16_t, view_distance + 2 * section> bend{};

    std::vector<ViewThing> scenery; // from far to near
    std::vector<ViewThing> moving;
    std::vector<ViewCar> cars;
    std::vector<ViewImpact> impacts;

    bool operator==(const WorldView&) const = default;

    // Row 0 is the one under the player's car.
    const ViewRow& row(int index) const { return rows[static_cast<std::size_t>(index + 1)]; }
    int bend_at(int depth) const { return bend[std::clamp(depth, 0, static_cast<int>(bend.size()) - 1)]; }
    double elevation_at(int depth) const;
};

WorldView view_of(const RaceSimulation& sim);

// How far the player lets the picture turn, see ViewCamera.
int rotation_mode(const wrf::Setup& setup);
int tilt_of(int rotation, double steering);

}  // namespace road
