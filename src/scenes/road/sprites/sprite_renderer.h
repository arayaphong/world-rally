#pragma once
#include "../world_renderer.h"

namespace road {

// Draws the world with the pictures of the DOS game. It has one style, without a name.
std::unique_ptr<WorldRenderer> make_sprite_renderer(std::string_view style, const wrf::Host& host, const CourseLook& course,
                                                    std::shared_ptr<const KeptModels> kept);

}  // namespace road
