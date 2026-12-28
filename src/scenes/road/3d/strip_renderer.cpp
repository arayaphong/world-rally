#include "strip_renderer.h"
#include "../road_math.h"
#include "strip_style.h"
#include <cmath>
#include <format>
#include <stdexcept>
#include <utility>

namespace road {
namespace {
constexpr std::uint8_t see_through = 255; // no instrument uses this color

constexpr std::pair<std::string_view, const StripStyle& (*)()> styles[] = {
    {"wireframe", wireframe},
};

wrf_world_model model_of(const Mesh& mesh)
{
    return {mesh.triangles.data(), static_cast<std::uint32_t>(mesh.triangles.size()), mesh.lines.data(),
            static_cast<std::uint32_t>(mesh.lines.size())};
}

class StripRenderer final : public WorldRenderer {
public:
    StripRenderer(const wrf::Host& host, const StripStyle& style, const CourseLook& course)
        : host_(host), style_(style), shapes_{load_sizes(host, course.level, course.object_count), load_models(host, course.level, course.object_count)},
          mesh_(style.course(CourseStrip(course), shapes_))
    {
        host_.load_world(model_of(mesh_));
        // The graphics card has its own copy.
        mesh_.triangles = {};
        mesh_.lines = {};
    }

    void draw(wrf::Frame& target, const WorldView& view, float light) override;
    bool fills_target() const override { return false; }

private:
    void add_moving(const WorldView& view, const StripCamera& camera);
    template <class Add>
    void add_body(const WorldView& view, const StripCamera& camera, int depth, int bend_depth, StripPoint place, Add add);

    wrf::Host host_;
    const StripStyle& style_;
    Shapes shapes_;
    StripMesh mesh_;
    Mesh moving_; // for one picture
};

// The graphics card bends each corner by its own depth. The pictures of ROAD do not bend, so this body goes to the
// side as a whole.
template <class Add>
void StripRenderer::add_body(const WorldView& view, const StripCamera& camera, int depth, int bend_depth, StripPoint place, Add add)
{
    const std::size_t first_vertex = moving_.triangles.size(), first_line = moving_.lines.size();
    place.distance = camera.distance_of(static_cast<float>(depth));
    add(place);
    const auto straighten = [&](wrf_world_vertex& vertex) {
        const int own = view.bend_at(floor_to_int(camera.depth_of(vertex.place[2])));
        vertex.place[0] += static_cast<float>(view.bend_at(bend_depth) - own);
    };
    for (std::size_t i = first_vertex; i < moving_.triangles.size(); ++i) straighten(moving_.triangles[i]);
    for (std::size_t i = first_line; i < moving_.lines.size(); ++i) {
        straighten(moving_.lines[i].from);
        straighten(moving_.lines[i].to);
    }
}

void StripRenderer::add_moving(const WorldView& view, const StripCamera& camera)
{
    moving_.clear();
    for (const ViewThing& object : view.moving)
        add_body(view, camera, object.depth, object.depth,
                 {static_cast<float>(object.lateral), static_cast<float>(view.elevation_at(object.depth) - object.drop), 0},
                 [&](const StripPoint& place) { style_.add_object(moving_, object, place, shapes_); });
    for (const ViewCar& car : view.cars)
        // ROAD bends the road to a car 16 units further on, but not to the player's car.
        add_body(view, camera, car.depth, car.player ? section : car.depth + 16,
                 {static_cast<float>(car.lateral), static_cast<float>(from_fixed(car.height)), 0},
                 [&](const StripPoint& place) { style_.add_car(moving_, car, place, shapes_); });
}

void StripRenderer::draw(wrf::Frame& target, const WorldView& view, float light)
{
    target.clear(see_through);
    const StripCamera camera(view);
    add_moving(view, camera);
    // From the row behind the player's car to the end of the view.
    const auto first = static_cast<std::size_t>(view.first_row), last = first + CourseStrip::rows_before + view_distance / section + 1;
    const LensNumbers lens = camera.lens();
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
        .moving = model_of(moving_),
        .background = {red, green, blue, 255},
        .see_through = see_through,
    });
}
}  // namespace

std::unique_ptr<WorldRenderer> make_strip_renderer(std::string_view style, const wrf::Host& host, const CourseLook& course,
                                                   std::shared_ptr<const KeptModels>)
{
    for (const auto& [name, make] : styles)
        if (name == style) return std::make_unique<StripRenderer>(host, make(), course);
    throw std::runtime_error(std::format("the 3d renderer has no style \"{}\"", style));
}

}  // namespace road
