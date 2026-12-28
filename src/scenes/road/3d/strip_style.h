#pragma once
#include "ground.h"
#include "model.h"
#include "strip_camera.h"
#include "strip_mesh.h"
#include "thing_sizes.h"

namespace road {

// What the 3D renderer knows about the shapes of things from the files of the game.
struct Shapes {
    ThingSizes sizes;
    Models models;
    Ground ground; // only for a style that paints
};

// Whether another piece goes on right where this one ends, so that no line should part them.
struct Joints {
    bool near{}, far{};
};

// A way of drawing the strip: it decides on the shapes and their colors. The renderer does the rest.
class StripStyle {
public:
    virtual ~StripStyle() = default;
    // The course with everything that stands on it, once.
    StripMesh course(const CourseStrip& strip, const Shapes& shapes) const;
    // Whether it shows the colors of the ground, and the sky of the game behind the world.
    virtual bool paints() const { return false; }
    // Whether the pixels of its pictures keep their edges near the player.
    virtual bool sharp() const { return false; }
    // One of these things, as the course has it. If the style has lines, those of its shape come first.
    virtual void add_thing(Mesh& mesh, const CourseStrip& strip, const StripThing& thing, Joints joints, const Shapes& shapes) const = 0;
    // One body of a picture, at a place on the strip.
    // The ticks are those of the race, for things that repeat.
    virtual void add_car(Mesh& mesh, const ViewCar& car, const StripPoint& place, const Shapes& shapes, int ticks) const = 0;
    virtual void add_object(Mesh& mesh, const ViewThing& object, const StripPoint& place, const Shapes& shapes) const = 0;
    // Sparks of this size around their place.
    virtual void add_impact(Mesh& mesh, const ViewImpact& impact, const StripPoint& place, float size) const = 0;

private:
    virtual MeshColor background() const = 0;
    // From this row to the next one.
    virtual void add_ground(Mesh& mesh, const CourseStrip& strip, int row, const Shapes& shapes) const = 0;
};

const StripStyle& wireframe(); // glowing lines
const StripStyle& solid();     // shapes in the colors of the pictures, with light
const StripStyle& solid_sharp();

}  // namespace road
