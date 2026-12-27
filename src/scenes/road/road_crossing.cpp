#include "road_crossing.h"

#include <algorithm>
#include <utility>

namespace road {

bool cross_axis(double from, double to, double low, double high, bool side, Crossing& crossing, Edges edges)
{
    if (from == to) return edges == Edges::inside ? from >= low && from <= high : from > low && from < high;
    double enter = (low - from) / (to - from);
    double leave = (high - from) / (to - from);
    if (enter > leave) std::swap(enter, leave);
    if (enter > crossing.time) {
        crossing.time = enter;
        crossing.boundary = to > from ? low : high;
        crossing.side = side;
    }
    crossing.exit = std::min(crossing.exit, leave);
    return crossing.time <= crossing.exit && crossing.exit > 0;
}

}  // namespace road
