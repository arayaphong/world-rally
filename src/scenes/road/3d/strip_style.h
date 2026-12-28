#pragma once
#include "strip_camera.h"
#include "strip_mesh.h"
#include "thing_sizes.h"

namespace road {

// A way of drawing the strip: it decides on the shapes and their colors. The renderer does the rest.
class StripStyle {
public:
    virtual ~StripStyle() = default;
    // The course with everything that stands on it, once.
    virtual StripMesh course(const CourseStrip& strip, const ThingSizes& sizes) const = 0;
    // One body of a picture, at a place on the strip.
    virtual void add_car(Mesh& mesh, const ViewCar& car, const StripPoint& place, const ThingSizes& sizes) const = 0;
    virtual void add_object(Mesh& mesh, const ViewThing& object, const StripPoint& place, const ThingSizes& sizes) const = 0;
};

const StripStyle& wireframe();

}  // namespace road
