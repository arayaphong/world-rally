// What the 3D renderer sends to the graphics card of the host: the course once, and then the rows in sight.
#include "3d/course_strip.h"
#include "3d/strip_camera.h"
#include "3d/strip_renderer.h"
#include "fake_host.h"
#include "require.h"
#include <algorithm>
#include <cmath>
#include <span>
#include <stdexcept>

using road::CourseStrip, road::section;

namespace {
constexpr int rows = 100;

road::CourseLook hills()
{
    road::CourseLook course;
    for (int i = 0; i < rows; ++i) course.rows.push_back({.elevation = i * 7 % 50, .surface = {}});
    return course;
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

void check_pictures()
{
    FakeHost fake;
    const auto course = hills();
    const auto renderer = road::make_strip_renderer("wireframe", wrf::Host(fake.base()), course, nullptr);
    require(fake.take_calls() == "load world" && !renderer->fills_target(), "the course goes to the card once");
    require(fake.vertices.size() % 3 == 0 && !fake.lines.empty(), "ground and lines");

    wrf::Frame frame;
    for (const int progress : {0, 1, section, 40 * section + 9, rows * section - 1}) {
        const auto view = view_at(progress);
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
        require(std::abs(picture.center[0] + (point.lateral + 5 - picture.eye[0]) * picture.scale / ahead - expected.column()) < .01
                && std::abs(picture.center[1] + (picture.eye[1] - point.height) * picture.scale / ahead - expected.row()) < .01, "the same place");
    }
}

void check_failures()
{
    FakeHost fake;
    const auto make = [&](std::string_view style) { road::make_strip_renderer(style, wrf::Host(fake.base()), hills(), nullptr); };
    require(error_of<std::runtime_error>([&] { make("clay"); }) == "the 3d renderer has no style \"clay\"", "an unknown style");
    fake.failing = "load world";
    require(error_of<std::exception>([&] { make("wireframe"); }) != "no error", "a card that refuses the model");
    fake.failing.clear();
    fake.base().struct_size = sizeof(wrf_host_with_menu);
    require(error_of<std::runtime_error>([&] { make("wireframe"); }) == "the host has no graphics card", "a host without one");
}
}  // namespace

int main()
{
    check_pictures();
    check_failures();
}
