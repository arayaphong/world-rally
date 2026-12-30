#include "world_renderer.h"
#include "3d/strip_renderer.h"
#include "sprites/sprite_renderer.h"
#include <format>
#include <stdexcept>
#include <utility>

namespace road {
namespace {
struct Choice {
    std::string_view name;
    std::unique_ptr<WorldRenderer> (*make)(std::string_view style, const wrf::Host&, const CourseLook&,
                                           std::shared_ptr<const KeptModels>);
};
constexpr Choice choices[] = {
    {"sprite", make_sprite_renderer},
    {"3d", make_strip_renderer},
};
}  // namespace

std::unique_ptr<WorldRenderer> make_world_renderer(std::string_view choice, const wrf::Host& host, const CourseLook& course,
                                                   std::shared_ptr<const KeptModels> kept)
{
    const auto slash = choice.find('/');
    const std::string_view style = slash == choice.npos ? "" : choice.substr(slash + 1);
    for (const auto& [name, make] : choices)
        if (name == choice.substr(0, slash)) return make(style, host, course, std::move(kept));
    throw std::runtime_error(std::format("there is no renderer \"{}\"", choice));
}

}  // namespace road
