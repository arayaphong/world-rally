#pragma once
#include "course_strip.h"
#include "host.h"
#include "image.h"
#include "strip_mesh.h"
#include <array>
#include <cstdint>
#include <optional>
#include <span>
#include <string_view>
#include <vector>

namespace road {

// What scripts/make_3d_models.py wants of a line. The first three make up the shape of the thing.
enum class ModelLine { outline, near_end, far_end, detail, fine };

// And of a triangle: for every style, only to hide what lies behind the lines, or only for solid shapes. The picture on
// "along" goes on along the road from one thing to the next. A shadow lies on the ground, and light does not change it.
// The kinds from "shaded" on are those of the detailed car: light turns them into one of their shades, or into one of the
// color that this car or its driver has. A lamp shines by itself.
enum class ModelFace { body, hull, paint, along, shadow, shaded, car, helmet, shirt, lamp };

// From dark to light.
using Shades = std::array<MeshColor, 9>;

// The shape of one thing around its place, to the right, up and ahead.
struct Model {
    struct Triangles {
        ModelFace kind;
        MeshColor color;
        std::vector<StripPoint> corners; // three for each
        std::vector<TextureSpot> spots;  // one for each corner in the picture of the things, or none
        // Only for the kinds of the detailed car, with one for each corner. The shadow is a part of all shades.
        std::vector<StripPoint> normals{};
        std::vector<float> shadows{};
        Shades shades{};
        bool both_sides{}; // the normals turn towards the viewer
    };
    struct Lines {
        ModelLine kind;
        MeshColor color;
        std::vector<StripPoint> ends; // two for each
    };
    std::vector<Triangles> triangles;
    std::vector<Lines> lines; // in the order of ModelLine
};

// Reads what make_3d_models.py writes, which is a small part of glTF 2.0 in its binary form. Throws on anything else.
Model read_model(std::span<const std::uint8_t> file);

// For wireframe.
struct CarModel {
    Model body; // in the color of each car
    Model parts;
    Model rear_wheel, front_wheel; // around their own middle
};

// For the solid style, from make_3d_car.py.
struct DetailedCar {
    Model body;
    Model left_wheel, right_wheel, fan; // around their own middle
};

// Things of most courses have no models yet.
struct Models {
    std::vector<std::optional<Model>> objects, walls; // by their number
    std::optional<CarModel> car;
    std::optional<DetailedCar> near_car, far_car; // the same car with many and with few corners
    std::optional<wrf::Image> pictures; // on those of the things

    const Model* find(const StripThing& thing) const;
    const Model* find_object(unsigned id) const { return id < objects.size() && objects[id] ? &*objects[id] : nullptr; }
};

Models load_models(const wrf::Host& host, std::string_view level, unsigned object_count);

}  // namespace road
