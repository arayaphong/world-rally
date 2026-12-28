#include "strip_renderer.h"
#include "strip_camera.h"
#include "strip_mesh.h"
#include <format>
#include <stdexcept>
#include <utility>

namespace road {
namespace {
constexpr std::uint8_t see_through = 255; // no instrument uses this color

struct Style {
    std::string_view name;
    StripMesh (*mesh)(const CourseStrip&);
};
constexpr Style styles[] = {
    {"wireframe", wireframe_of},
};

class StripRenderer final : public WorldRenderer {
public:
    StripRenderer(const wrf::Host& host, StripMesh mesh) : host_(host), mesh_(std::move(mesh))
    {
        host_.load_world({mesh_.triangles.data(), static_cast<std::uint32_t>(mesh_.triangles.size()), mesh_.lines.data(),
                          static_cast<std::uint32_t>(mesh_.lines.size())});
        // The graphics card has its own copy.
        mesh_.triangles = {};
        mesh_.lines = {};
    }

    void draw(wrf::Frame& target, const WorldView& view, float light) override
    {
        target.clear(see_through);
        // From the row behind the player's car to the end of the view.
        const auto first = static_cast<std::size_t>(view.first_row), last = first + CourseStrip::rows_before + view_distance / section + 1;
        const LensNumbers lens = StripCamera(view).lens();
        const PictureTurn turn = turn_of(view.camera);
        const auto& [red, green, blue] = mesh_.background;
        host_.draw_world({
            .eye = {lens.eye.lateral, lens.eye.height, lens.eye.distance},
            .center = {turn.column(lens.center_x, lens.center_y), turn.row(lens.center_x, lens.center_y)},
            .scale = lens.scale,
            .turn = {turn.cosine, turn.sine},
            .light = light,
            .farthest = StripCamera::farthest,
            .bends = view.bend.data(),
            .bend_count = static_cast<std::uint32_t>(view.bend.size()),
            .first_vertex = mesh_.first_vertex[first],
            .vertex_count = mesh_.first_vertex[last] - mesh_.first_vertex[first],
            .first_line = mesh_.first_line[first],
            .line_count = mesh_.first_line[last] - mesh_.first_line[first],
            .background = {red, green, blue, 255},
            .see_through = see_through,
        });
    }
    bool fills_target() const override { return false; }

private:
    wrf::Host host_;
    StripMesh mesh_;
};
}  // namespace

std::unique_ptr<WorldRenderer> make_strip_renderer(std::string_view style, const wrf::Host& host, const CourseLook& course,
                                                   std::shared_ptr<const KeptModels>)
{
    for (const auto& [name, mesh] : styles)
        if (name == style) return std::make_unique<StripRenderer>(host, mesh(CourseStrip(course)));
    throw std::runtime_error(std::format("the 3d renderer has no style \"{}\"", style));
}

}  // namespace road
