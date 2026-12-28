#include "ground.h"
#include <cstddef>
#include <format>
#include <span>
#include <stdexcept>

namespace road {

Ground load_ground(const wrf::Host& host, std::string_view level)
{
    const auto picture = wrf::load_image(host, std::format("assets/BACK/BLOX{}.png", level));
    if (picture.width != Ground::tile_width || picture.height % Ground::tile_height)
        throw std::runtime_error(std::format("the ground of the course {} has the wrong size", level));
    Ground ground{picture.palette, static_cast<unsigned>(picture.height / Ground::tile_height), {}};
    constexpr std::size_t size = Ground::tile_width * Ground::tile_height;
    ground.pixels.reserve(picture.pixels.size() * Ground::shades * 4);
    for (std::size_t tile = 0; tile < picture.pixels.size(); tile += size)
        for (int shade = 0; shade < Ground::shades; ++shade)
            for (const std::uint8_t index : std::span(picture.pixels).subspan(tile, size)) {
                const wrf::Color color = picture.palette[static_cast<std::uint8_t>(index + shade)];
                ground.pixels.insert(ground.pixels.end(), {color.r, color.g, color.b, 255});
            }
    return ground;
}

}  // namespace road
