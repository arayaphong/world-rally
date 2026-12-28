#pragma once
#include "course_strip.h"
#include "host.h"
#include "image.h"
#include "strip_mesh.h"
#include <cstdint>
#include <optional>
#include <span>
#include <string_view>
#include <vector>

namespace road {

// What scripts/make_3d_models.py wants of a line. The first three make up the shape of the thing.
enum class ModelLine { outline, near_end, far_end, detail, fine };

// And of a triangle: for every style, only to hide what lies behind the lines, or only for solid shapes. The picture on
// the last kind goes on along the road from one thing to the next.
enum class ModelFace { body, hull, paint, along };

// The shape of one thing around its place, to the right, up and ahead.
struct Model {
    struct Triangles {
        ModelFace kind;
        MeshColor color;
        std::vector<StripPoint> corners; // three for each
        std::vector<TextureSpot> spots;  // one for each corner in the picture of the things, or none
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

struct CarModel {
    Model body; // in the color of each car
    Model parts;
    Model driver; // in the colors of each driver, for solid shapes
    Model rear_wheel, front_wheel; // around their own middle
};

// Things of most courses have no models yet.
struct Models {
    std::vector<std::optional<Model>> objects, walls; // by their number
    std::optional<CarModel> car;
    std::optional<wrf::Image> pictures; // on those of the things

    const Model* find(const StripThing& thing) const;
    const Model* find_object(unsigned id) const { return id < objects.size() && objects[id] ? &*objects[id] : nullptr; }
};

Models load_models(const wrf::Host& host, std::string_view level, unsigned object_count);

}  // namespace road
