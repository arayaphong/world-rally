#pragma once
#include "host.h"
#include "image.h"
#include "strip_mesh.h"
#include <array>
#include <string_view>
#include <vector>

namespace road {

// The colors of the tiles that ROAD lays on the ground. A tile is as wide as the road, and one section long.
struct GroundTile {
    static constexpr int parts = 4; // along the road

    struct Run {
        float from, to; // from the left side of the tile
        MeshColor color;
    };
    std::array<std::vector<Run>, parts> runs; // from the near end on, each from left to right
    MeshColor average{};
};

struct GroundColors {
    wrf::Palette palette{}; // of the whole course. The pictures of the sky have another one that ROAD does not use.
    std::vector<GroundTile> tiles;
};

GroundColors load_ground(const wrf::Host& host, std::string_view level);

}  // namespace road
