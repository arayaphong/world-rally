#include "road.h"
#include <algorithm>
#include <cmath>
#include <numbers>

namespace road {
namespace {
constexpr double angle_units = 11520; // of a heading, in a full turn

struct Place {
    int row;
    double fraction; // of the way to the next row
};
Place place_of(double position)
{
    const int row = static_cast<int>(std::floor(position / section));
    return {row, position / section - row};
}
}  // namespace

const Segment& TrackData::segment_at(int index) const
{
    const int count = static_cast<int>(rows.size());
    return rows[static_cast<std::size_t>((index % count + count) % count)];
}

Surface TrackData::surface_by_code(unsigned code) const
{
    const unsigned id = code >> 1;
    if (id < surfaces.size()) return surfaces[id];
    return id == 12 ? void_surface() : surfaces[1];
}

Surface TrackData::surface_at(const Segment& segment, double lateral) const
{
    return surface_by_code(segment.surface[lateral < -400 ? 0 : lateral > 400 ? 2 : 1]);
}

double TrackData::elevation_at(double position) const
{
    const auto [row, fraction] = place_of(position);
    return segment_at(row).elevation * (1 - fraction) + segment_at(row + 1).elevation * fraction;
}

double TrackData::heading_at(double position) const
{
    const auto [row, fraction] = place_of(position);
    const int here = segment_at(row).heading, next = segment_at(row + 1).heading;
    const double turn = std::remainder(static_cast<double>(next - here), angle_units);
    return (here + turn * fraction) * (2 * std::numbers::pi / angle_units);
}

}  // namespace road
