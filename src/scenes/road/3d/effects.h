#pragma once
#include "../world_view.h"
#include "strip_mesh.h"

namespace road {

// Dust or water that the rear wheels throw up. The place is that of the car, whose height is 23 units above its tyres.
void add_spray(Mesh& mesh, const ViewCar& car, const StripPoint& place, int ticks);
// Sparks around their place, about as large as this.
void add_sparks(Mesh& mesh, const ViewImpact& impact, const StripPoint& place, float size);
// The same as solid shapes.
void add_solid_spray(Mesh& mesh, const ViewCar& car, const StripPoint& place, int ticks);
void add_solid_sparks(Mesh& mesh, const ViewImpact& impact, const StripPoint& place, float size);

}  // namespace road
