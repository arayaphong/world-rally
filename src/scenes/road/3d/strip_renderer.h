#pragma once
#include "../world_renderer.h"

namespace road {

// Draws the course as a solid world with the graphics card of the host, in one of several styles.
std::unique_ptr<WorldRenderer> make_strip_renderer(std::string_view style, const wrf::Host& host, const CourseLook& course,
                                                   std::shared_ptr<const KeptModels> kept);

}  // namespace road
