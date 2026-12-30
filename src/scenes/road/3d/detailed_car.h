#pragma once
#include "../world_view.h"
#include "car_shape.h"
#include "model.h"
#include "strip_mesh.h"

namespace road {

// Cars up to this depth have so many pixels that their round shapes and small parts show.
inline constexpr int near_car_depth = 4 * section;

// The detailed car of the solid style, in this color. The ticks are those of the race, and turn the fans of its turbos.
void add_detailed_car(Mesh& mesh, const DetailedCar& model, const ViewCar& car, const CarShape& shape, const StripPoint& middle, MeshColor color, int ticks);

// Nine shades of any color: darker below it, and nearer to white above it.
Shades shades_of(MeshColor color);

}  // namespace road
