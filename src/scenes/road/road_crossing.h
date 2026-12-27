#pragma once
#include <limits>

namespace road {

// The path of something in one tick against a box: when it enters the box and when it leaves, as parts of the tick.
// The time is before 0 when it starts inside the box.
struct Crossing {
    double time = -std::numeric_limits<double>::infinity();
    double exit = 1;
    double boundary{}; // the edge where it enters
    bool side{};       // That edge is to the left or the right.
};
enum class Edges { outside, inside };

// Take in one axis of the path. It is false when the path misses the box.
bool cross_axis(double from, double to, double low, double high, bool side, Crossing& crossing,
                Edges edges = Edges::outside);

}  // namespace road
