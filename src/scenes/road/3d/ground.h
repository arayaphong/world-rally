#pragma once
#include "host.h"
#include "image.h"
#include <cstdint>
#include <string_view>
#include <vector>

namespace road {

// The tiles that ROAD lays on the ground. One is as wide as the road and one section long, and its first row is the
// nearest to the player.
struct Ground {
    static constexpr int tile_width = 640, tile_height = 32;
    // ROAD darkens the ground near the player: it adds up to 3 to each index, one less for each 160 units of the way.
    static constexpr int shades = 4;
    static constexpr float shade_length = 160, shades_from = 64 + shade_length / 2; // the middle of the darkest part

    wrf::Palette palette{}; // of the whole course. The pictures of the sky have another one that ROAD does not use.
    unsigned tiles{};
    std::vector<std::uint8_t> pixels; // red, green, blue and 255, one tile after the other, each in all shades from the far one on
};

Ground load_ground(const wrf::Host& host, std::string_view level);

}  // namespace road
