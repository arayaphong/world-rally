// What the 3D renderer sends to the graphics card of the host: the course once, and then the rows in sight.
#include "3d/course_strip.h"
#include "3d/strip_camera.h"
#include "3d/strip_renderer.h"
#include "fake_host.h"
#include "require.h"
#include <algorithm>
#include <array>
#include <cmath>
#include <png.h>
#include <span>
#include <stdexcept>

using road::CourseStrip, road::section;

namespace {
constexpr int rows = 100;
constexpr char car_picture[] = "assets/DATA/CARS/base/13.png";

road::CourseLook hills()
{
    road::CourseLook course;
    for (int i = 0; i < rows; ++i) course.rows.push_back({.elevation = i * 7 % 50, .surface = {}});
    return course;
}

// Pictures of which all but the outer pixels show.
void add_image(FakeHost& fake, const std::string& path, unsigned width = 6, unsigned height = 4)
{
    std::vector<std::uint8_t> pixels(std::size_t{width} * height);
    for (unsigned y = 1; y < height - 1; ++y)
        for (unsigned x = 1; x < width - 1; ++x) pixels[std::size_t{y} * width + x] = 9;
    png_image image{};
    image.version = PNG_IMAGE_VERSION;
    image.width = width;
    image.height = height;
    image.format = PNG_FORMAT_RGB_COLORMAP;
    image.colormap_entries = 256;
    const std::vector<std::uint8_t> colors(256 * 3);
    png_alloc_size_t size = PNG_IMAGE_PNG_SIZE_MAX(image);
    auto& file = fake.files[path];
    file.resize(size);
    require(png_image_write_to_memory(&image, file.data(), &size, 0, pixels.data(), 0, colors.data()), "a picture");
    file.resize(size);
}

road::WorldView view_at(int progress)
{
    road::WorldView view;
    view.first_row = progress / section;
    view.passed = progress % section;
    view.camera = {.x = 30, .y = 120, .slope = 400};
    view.bend.fill(5);
    return view;
}

std::pair<float, float> reach(std::span<const wrf_world_vertex> vertices)
{
    const auto [low, high] = std::ranges::minmax(vertices, {}, [](const auto& v) { return v.place[2]; });
    return {low.place[2], high.place[2]};
}

constexpr road::Wall wall{0, 0, {{0, -50, -32}, {0, -50, 32}, {0, 0, 32}, {0, 0, -32}}, 2};

void check_pictures()
{
    FakeHost fake;
    add_image(fake, car_picture);
    add_image(fake, "assets/DATA/FONT8X82.png", 8, 8 * 99);
    const auto course = hills();
    const auto renderer = road::make_strip_renderer("wireframe", wrf::Host(fake.base()), course, nullptr);
    require(fake.take_calls() == "load world" && !renderer->fills_target(), "the course goes to the card once");
    require(fake.vertices.size() % 3 == 0 && !fake.lines.empty(), "ground and lines");

    wrf::Frame frame;
    for (const int progress : {0, 1, section, 40 * section + 9, rows * section - 1}) {
        auto view = view_at(progress);
        view.camera.rotation = progress % 4;
        view.camera.tilt = -2 * view.camera.rotation;
        renderer->draw(frame, view);
        require(fake.take_calls() == "draw world", "one picture");
        const auto& picture = fake.world;
        require(std::ranges::all_of(frame.pixels(), [&](auto p) { return p == picture.see_through; }), "a frame to look through");
        require(picture.first_vertex + picture.vertex_count <= fake.vertices.size() && picture.first_line + picture.line_count <= fake.lines.size(), "parts of the model");
        const auto [low, high] = reach(std::span(fake.vertices).subspan(picture.first_vertex, picture.vertex_count));
        require(low <= picture.eye[2] && high >= picture.eye[2] + picture.farthest, "ground from the eye to the end of the view");
        require(high < picture.eye[2] + picture.farthest + 3 * section, "and not much more");

        // The formula of the header agrees with StripCamera.
        const road::StripCamera camera(view);
        const road::StripPoint point{-400, 33, progress + 700.f};
        const float ahead = point.distance - picture.eye[2];
        const auto expected = camera.project(point);
        const auto turn = road::turn_of(view.camera);
        const float right = (point.lateral + 5 - picture.eye[0]) * picture.scale / ahead, down = (picture.eye[1] - point.height) * picture.scale / ahead;
        require(std::abs(picture.center[0] + right * picture.turn[0] + down * picture.turn[1] - turn.column(expected.column(), expected.row())) < .01
                && std::abs(picture.center[1] + down * picture.turn[0] - right * picture.turn[1] - turn.row(expected.column(), expected.row())) < .01, "the same place");
        require(picture.light == 1, "full light");
    }
    renderer->draw(frame, view_at(0), .25f);
    require(fake.world.light == .25f, "a picture that turns black");
}

// ROAD moves the picture up, and turns its left side up when the player steers to the right.
void check_turn()
{
    const auto still = road::turn_of({});
    require(still.column(7, 50) == 7 && still.row(7, 50) == 46, "four rows up");
    road::ViewCamera camera;
    camera.rotation = 3;
    camera.tilt = 9;
    const auto turned = road::turn_of(camera);
    const float left = turned.row(0, 100), right = turned.row(320, 100);
    require(left > right && std::abs((left - right) / 320 - 1.024f * std::sin(9 * 3.14159265f / 256)) < 1e-4f, "9/512 of a full turn");
}

void check_failures()
{
    FakeHost fake;
    add_image(fake, car_picture);
    add_image(fake, "assets/DATA/FONT8X82.png", 8, 8 * 99);
    const auto make = [&](std::string_view style) { road::make_strip_renderer(style, wrf::Host(fake.base()), hills(), nullptr); };
    require(error_of<std::runtime_error>([&] { make("clay"); }) == "the 3d renderer has no style \"clay\"", "an unknown style");
    fake.failing = "load world";
    require(error_of<std::exception>([&] { make("wireframe"); }) != "no error", "a card that refuses the model");
    fake.failing.clear();
    fake.base().struct_size = sizeof(wrf_host_with_menu);
    require(error_of<std::runtime_error>([&] { make("wireframe"); }) == "the host has no graphics card", "a host without one");
}
}  // namespace

// Things that stand on the course are part of the model, and those that move come with each picture.
void check_things()
{
    FakeHost fake;
    auto course = hills();
    course.level = "00";
    course.object_count = 1;
    add_image(fake, "assets/OBJS/OBJS00/00.png");
    add_image(fake, car_picture);
    add_image(fake, "assets/DATA/FONT8X82.png", 8, 8 * 99);
    road::make_strip_renderer("wireframe", wrf::Host(fake.base()), course, nullptr);
    const std::size_t bare = fake.lines.size();
    constexpr int far_on = rows * section - 1;
    course.things = {{0, nullptr, 500, -20, 5 * section + 3}, {0, &wall, -500, 0, 7 * section}, {0, nullptr, 500, 0, far_on}};
    const auto renderer = road::make_strip_renderer("wireframe", wrf::Host(fake.base()), course, nullptr);
    // A box has twelve lines and a wall four. Both objects and the wall are in the copies at the start line as needed.
    std::size_t boxes = 0;
    for (int copy = -1; copy <= 1; ++copy)
        for (const int at : {5, rows - 1}) boxes += at + copy * rows >= -CourseStrip::rows_before && at + copy * rows < rows + CourseStrip::rows_after;
    require(fake.lines.size() - bare == boxes * 12 + 2 * 4, "each thing once, and once in each copy");

    wrf::Frame frame;
    auto view = view_at(3 * section);
    view.moving.push_back({0, nullptr, 40, 0, 300});
    view.moving.push_back({7, nullptr, 40, 0, 300}); // has no picture
    view.cars.push_back({.lateral = -60, .depth = 500, .height = 10 << 16});
    view.cars.push_back({.player = true, .depth = section});
    renderer->draw(frame, view);
    require(fake.moving_lines.size() == 3 * 12 && fake.moving_vertices.size() == 3 * 36, "three bodies");
    const auto& object = fake.moving_lines.front().from;
    require(object.place[0] == 40 - 2 && object.place[2] == 3 * section + 300 - section, "at its place on the strip");
    view.moving.clear();
    view.cars.clear();
    renderer->draw(frame, view);
    require(fake.moving_lines.empty(), "gone with the next picture");
    require(!fake.world.backdrop, "lines have no sky");

    const auto lines_of = [&](road::ViewCar car) {
        car.lateral = -60;
        car.depth = 500;
        view.cars = {car};
        renderer->draw(frame, view);
        return fake.moving_lines.size();
    };
    const std::size_t plain = lines_of({});
    require(lines_of({.spray = road::TyreSpray::dust}) > plain && lines_of({.spray = road::TyreSpray::water}) > plain, "what the wheels throw up");
    lines_of({.driver = 2});
    const auto second = fake.moving_lines.front().from;
    lines_of({.driver = 3});
    require(!std::ranges::equal(second.color, fake.moving_lines.front().from.color), "each driver has a color");
    view.cars.clear();
    view.impacts = {{.age = 3, .player = true, .x = 20, .y = 5}, {.age = 15, .lateral = 40, .depth = 400, .front_depth = 390}, {.depth = 60}};
    renderer->draw(frame, view);
    require(fake.moving_lines.size() == 2 * 16, "sparks of the player and of a rival in sight");
    const road::StripCamera camera(view);
    const auto& star = fake.moving_lines.front().from.place;
    const auto shown = camera.project({star[0], star[1], star[2]});
    require(std::abs(shown.column() - 180) < 1 && std::abs(shown.row() - (81 - 24 * .35f)) < 1, "those of the player at their place on the screen");

    // The name of a rival lies over the picture.
    view.impacts.clear();
    view.cars = {{.driver = 1, .lateral = -30, .depth = 128, .height = 0, .named = true}};
    renderer->draw(frame, view);
    require(std::ranges::any_of(frame.pixels(), [&](auto p) { return p != fake.world.see_through; }), "a name");
}

// The solid style has the ground in the colors of the tiles, the sky of the game behind the world, and no lines.
void check_solid()
{
    FakeHost fake;
    auto course = hills();
    course.level = "00";
    course.object_count = 1;
    course.sky_height = 100;
    for (auto& row : course.rows) row.surface = {0, 1, 0};
    course.things = {{0, nullptr, 500, -20, 5 * section + 3}, {0, &wall, -500, 0, 7 * section}};
    add_image(fake, "assets/OBJS/OBJS00/00.png");
    add_image(fake, car_picture);
    add_image(fake, "assets/DATA/FONT8X82.png", 8, 8 * 99);
    const auto make = [&] { return road::make_strip_renderer("solid", wrf::Host(fake.base()), course, nullptr); };
    require(error_of<std::exception>(make) != "no error", "needs the ground");
    add_image(fake, "assets/BACK/BLOX00.png", 640, 64);
    for (const char* path : {"assets/BACK/SKY00AP1.png", "assets/BACK/SKY00AP2.png"}) add_image(fake, path, 320, 100);
    const auto renderer = make();
    const auto& textures = fake.textures;
    require(textures.ground && textures.ground_width == 640 && textures.ground_height == 32 && textures.ground_count == 2 && textures.ground_shades == 4, "two tiles");
    for (const auto& vertex : fake.vertices) {
        if (vertex.color[3] == WRF_PAINT_PLAIN) continue;
        const auto [across, along, number] = std::to_array(vertex.texture);
        const float lateral = vertex.place[0], row = vertex.place[2] / section;
        require(vertex.color[3] == WRF_PAINT_GROUND && std::abs(across - (lateral + 400) / 800) < 1e-3, "a tile is as wide as the road");
        require(row == std::floor(row) && (along == 0 || along == 1), "and as long as a row");
        require(number == (std::abs(lateral) > 400 ? 0 : number), "the sides have their own");
    }
    require(fake.lines.empty() && fake.vertices.size() % 3 == 0, "surfaces alone");

    wrf::Frame frame;
    auto view = view_at(3 * section);
    view.moving.push_back({0, nullptr, 40, 0, 300});
    view.cars.push_back({.depth = section, .spray = road::TyreSpray::none});
    view.impacts = {{.player = true}};
    renderer->draw(frame, view);
    const auto& picture = fake.world;
    require(picture.backdrop && picture.fade_from > 0 && picture.fade_from < picture.farthest, "a sky to fade into");
    require(picture.backdrop_center[0] == 160 && fake.moving_lines.empty(), "in the middle, and no lines");
    const std::size_t plain = fake.moving_vertices.size();
    for (const auto spray : {road::TyreSpray::dust, road::TyreSpray::water}) {
        view.cars[0].spray = spray;
        renderer->draw(frame, view);
        require(fake.moving_vertices.size() > plain, "what the wheels throw up");
    }
    // Every row has ground from side to side without a gap: its pieces add up to its size.
    const auto row = std::span(fake.vertices).subspan(picture.first_vertex, picture.vertex_count);
    double area = 0;
    for (std::size_t i = 0; i < row.size(); i += 3) {
        const auto &a = row[i].place, &b = row[i + 1].place, &c = row[i + 2].place;
        const bool level = row[i].color[3] == WRF_PAINT_GROUND && std::ranges::all_of(std::array{&a, &b, &c}, [](const auto* p) { return (*p)[2] >= 10 * section && (*p)[2] <= 11 * section; });
        if (level) area += std::abs((b[0] - a[0]) * (c[2] - a[2]) - (c[0] - a[0]) * (b[2] - a[2])) / 2;
    }
    require(std::abs(area / (32000. * section) - 1) < 1e-3, "a whole row of ground");
}

int main()
{
    check_solid();
    check_pictures();
    check_things();
    check_turn();
    check_failures();
}
