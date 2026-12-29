#include "strip_renderer.h"
#include "../driver_labels.h"
#include "../road_math.h"
#include "../road_sky.h"
#include "strip_parts.h"
#include "strip_style.h"
#include <algorithm>
#include <cmath>
#include <cstddef>
#include <format>
#include <optional>
#include <stdexcept>
#include <utility>
#include <vector>

namespace road {
namespace {
constexpr std::uint8_t see_through = 255; // no instrument uses this color

constexpr std::pair<std::string_view, const StripStyle& (*)()> styles[] = {
    {"wireframe", wireframe},
    {"solid", solid},
};

wrf_world_model model_of(const Mesh& mesh)
{
    return {mesh.triangles.data(), static_cast<std::uint32_t>(mesh.triangles.size()), mesh.lines.data(),
            static_cast<std::uint32_t>(mesh.lines.size())};
}

Shapes load_shapes(const wrf::Host& host, const CourseLook& course, const StripStyle& style)
{
    return {load_sizes(host, course.level, course.object_count), load_models(host, course.level, course.object_count),
            style.paints() ? load_ground(host, course.level) : Ground{}};
}

// Red, green, blue and 255 for each.
std::vector<std::uint8_t> pixels_of(const wrf::Image& image)
{
    std::vector<std::uint8_t> pixels;
    pixels.reserve(image.pixels.size() * 4);
    for (const std::uint8_t index : image.pixels) {
        const wrf::Color color = image.palette[index];
        pixels.insert(pixels.end(), {color.r, color.g, color.b, 255});
    }
    return pixels;
}

// The sky and the skyline of the DOS game, which move as they did there.
class Backdrop {
public:
    Backdrop(const wrf::Host& host, const CourseLook& course, const wrf::Palette& palette)
        : palette_(palette), sky_(load(host, course, 2)), skyline_(load(host, course, 1)), pixels_(std::size_t{width} * height * 4, 255)
    {
    }

    // 320x200 pixels of four bytes, until the next call.
    const std::uint8_t* draw(const ViewCamera& camera)
    {
        draw_sky(frame_.view(), sky_.view(), skyline_.view(), camera);
        auto* to = pixels_.data();
        for (const std::uint8_t index : frame_.pixels()) {
            const wrf::Color color = palette_[index];
            to[0] = color.r, to[1] = color.g, to[2] = color.b;
            to += 4;
        }
        return pixels_.data();
    }

private:
    static wrf::Image load(const wrf::Host& host, const CourseLook& course, int layer)
    {
        return wrf::load_image(host, std::format("assets/BACK/SKY{}AP{}.png", course.level, layer), width, course.sky_height);
    }

    wrf::Palette palette_;
    wrf::Image sky_, skyline_;
    wrf::Frame frame_;
    std::vector<std::uint8_t> pixels_;
};

class StripRenderer final : public WorldRenderer {
public:
    StripRenderer(const wrf::Host& host, const StripStyle& style, const CourseLook& course)
        : host_(host), style_(style), shapes_(load_shapes(host, course, style)),
          small_font_(wrf::load_small_font(host)), mesh_(style.course(CourseStrip(course), shapes_))
    {
        if (style.paints()) backdrop_.emplace(host, course, shapes_.ground.palette);
        const Ground& ground = shapes_.ground;
        const auto& pictures = shapes_.models.pictures;
        const auto things = style.paints() && pictures ? pixels_of(*pictures) : std::vector<std::uint8_t>{};
        host_.load_world(model_of(mesh_), {
            .ground = ground.tiles ? ground.pixels.data() : nullptr,
            .ground_width = Ground::tile_width,
            .ground_height = Ground::tile_height,
            .ground_count = ground.tiles,
            .ground_shades = Ground::shades,
            .shades_from = Ground::shades_from,
            .shade_length = Ground::shade_length,
            .things = things.empty() ? nullptr : things.data(),
            .things_width = pictures ? static_cast<std::uint32_t>(pictures->width) : 0,
            .things_height = pictures ? static_cast<std::uint32_t>(pictures->height) : 0,
        });
        shapes_.ground.pixels = {};
        shapes_.models.pictures.reset();
        // The graphics card has its own copy.
        mesh_.triangles = {};
        mesh_.lines = {};
    }

    void draw(wrf::Frame& target, const WorldView& view, float light) override;
    bool fills_target() const override { return false; }

private:
    void add_moving(const WorldView& view, const StripCamera& camera);
    void add_impact(const WorldView& view, const StripCamera& camera, const ViewImpact& impact);
    void add_name(wrf::Frame& target, const WorldView& view, const StripCamera& camera, const PictureTurn& turn, const ViewCar& car);
    template <class Add>
    void add_body(const WorldView& view, const StripCamera& camera, int depth, int bend_depth, StripPoint place, Add add);

    wrf::Host host_;
    const StripStyle& style_;
    Shapes shapes_;
    wrf::Strip small_font_;
    std::optional<Backdrop> backdrop_;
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
    const auto straighten = [&](auto& vertex) {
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
    // ROAD keeps the player in front. Only a nearer rival whose projected body overlaps the player's can cover it.
    const auto player = std::find_if(view.cars.begin(), view.cars.end(), [](const ViewCar& car) { return car.player; });
    const PictureTurn turn = turn_of(view.camera);
    const auto box_of = [&](const ViewCar& car) {
        std::array<float, 4> box{};
        bool first = true;
        const StripPoint middle{static_cast<float>(car.lateral), static_cast<float>(from_fixed(car.height)) + car_rise,
                                camera.distance_of(car.depth)};
        for (const StripPoint& corner : box_at(middle, shapes_.sizes.car_at(car.depth), 0, 0)) {
            const ClipPoint point = camera.project(corner);
            const float x = turn.column(point.column(), point.row()), y = turn.row(point.column(), point.row());
            if (first) {
                box = {x, y, x, y};
                first = false;
            } else {
                box[0] = std::min(box[0], x); box[1] = std::min(box[1], y);
                box[2] = std::max(box[2], x); box[3] = std::max(box[3], y);
            }
        }
        return box;
    };
    const auto overlaps = [](const std::array<float, 4>& a, const std::array<float, 4>& b) {
        return a[0] < b[2] && b[0] < a[2] && a[1] < b[3] && b[1] < a[3];
    };
    const std::array<float, 4> player_box = player != view.cars.end() ? box_of(*player) : std::array<float, 4>{};
    for (const ViewCar& car : view.cars) {
        if (!car.player && player != view.cars.end() && car.depth > 0 && car.depth < player->depth && overlaps(box_of(car), player_box)) continue;
        // ROAD bends the road to a car 16 units further on, but not to the player's car.
        add_body(view, camera, car.depth, car.player ? section : car.depth + 16,
                 {static_cast<float>(car.lateral), static_cast<float>(from_fixed(car.height)), 0},
                 [&](const StripPoint& place) { style_.add_car(moving_, car, place, shapes_, view.ticks); });
    }
    for (const ViewImpact& impact : view.impacts) add_impact(view, camera, impact);
}

void StripRenderer::add_impact(const WorldView& view, const StripCamera& camera, const ViewImpact& impact)
{
    constexpr int picture_size = 24;
    const auto add = [&](float size) { return [&, size](const StripPoint& place) { style_.add_impact(moving_, impact, place, size); }; };
    if (impact.player) {
        // ROAD puts these flat on the screen, before everything else, where the road does not bend them.
        constexpr int depth = 40;
        constexpr float scale = float(depth) / section, row = 64 + picture_size / 2;
        const LensNumbers lens = camera.lens();
        const float down = (row + static_cast<float>(impact.y) - lens.center_y) * scale;
        const float right = static_cast<float>(impact.x) * scale - static_cast<float>(view.bend_at(section));
        return add_body(view, camera, depth, section, {lens.eye.lateral + right, lens.eye.height - down, 0}, add(picture_size * scale));
    }
    if (impact.depth <= section) return;
    const float size = std::clamp(picture_size * 96.f / static_cast<float>(impact.depth - 8), 8.f, float(picture_size)); // in pixels
    const int before = std::max(section, impact.front_depth - 4);
    add_body(view, camera, before, impact.depth + 16, {static_cast<float>(impact.lateral), static_cast<float>(from_fixed(impact.height)) + car_rise, 0},
             add(size * static_cast<float>(before) / section));
}

// The name of a rival over its driver, with an arrow.
void StripRenderer::add_name(wrf::Frame& target, const WorldView& view, const StripCamera& camera, const PictureTurn& turn, const ViewCar& car)
{
    constexpr float over_driver = 101; // the height of the text above that of the car
    const StripPoint head{static_cast<float>(car.lateral + view.bend_at(car.depth + 16) - view.bend_at(car.depth)),
                          static_cast<float>(from_fixed(car.height)) + over_driver, 0};
    const ClipPoint spot = camera.project(head, static_cast<float>(car.depth));
    const int left = floor_to_int(turn.column(spot.column(), spot.row())) - 20, top = floor_to_int(turn.row(spot.column(), spot.row()));
    if (left < 0 || left > 280 || top < 0 || top > 183) return;
    wrf::draw_text(target.view(), small_font_, left, top, driver_labels[static_cast<std::size_t>(car.driver)]);
    wrf::draw_text(target.view(), small_font_, left + 12, top + 8, driver_arrow);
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
    for (const ViewCar& car : view.cars)
        if (car.named) add_name(target, view, camera, turn, car);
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
        .backdrop = backdrop_ ? backdrop_->draw(view.camera) : nullptr,
        .backdrop_center = {lens.center_x, lens.center_y},
        .fade_from = StripCamera::farthest * .75f,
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
