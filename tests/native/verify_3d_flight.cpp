// The straight course of the 3D renderers against the DOS picture: verify_3d_flight GAME_ROOT OUTPUT_DIR [COURSE]
// The camera flies one lap over the middle of the road and one from edge to edge, and then the player drives one. In each
// moment the edges of the road, computed as a graphics card will do it, must lie where the sprites draw them. The
// things beside the road must be the same ones as in the view. No course number means Scotland.
#include "road_edges.h"
#include "road_render.h"
#include "silent_host.h"
#include <cstdlib>
#include <set>
#include <stdexcept>
#include <tuple>

namespace {
void compare(const road::CourseStrip& strip, const road::WorldView& view, int moment, Result& result)
{
    const Edges drawn = edges_of(strip, view);
    const auto breaks = breaks_of(drawn);
    const SpriteGround sprites(view, breaks);
    for (int side = 0; side < 2; ++side) {
        const double foot = foot_of(drawn[side]);
        for (const Spot& spot : sprites.spots[side])
            if (spot.y > foot) ++result.below_hills;
            else if (on_screen(spot)) result.add(distance_to(spot, drawn[side]), rounding_of(view, spot.depth), moment);
        // The other way around, in each row of pixels.
        for (const auto& [a, b] : drawn[side])
            for (double y = std::ceil(b.y); y < a.y; ++y) {
                if (near_break(y, breaks) || y < drawn[side].back().b.y + 2) continue;
                const Spot spot{std::lerp(b.x, a.x, (y - b.y) / (a.y - b.y)), y, std::lerp(b.depth, a.depth, (y - b.y) / (a.y - b.y))};
                if (on_screen(spot)) result.add(distance_to(spot, sprites.edges[side]), rounding_of(view, spot.depth), moment);
            }
    }
    result.end_moment();
}

void require_same_things(const road::CourseStrip& strip, const road::WorldView& view)
{
    using Key = std::tuple<unsigned, const road::Wall*, int, int, int>;
    std::multiset<Key> seen, expected;
    const road::StripCamera camera(view);
    for (const auto& thing : strip.things) {
        const float depth = camera.depth_of(thing.place.distance);
        // The view leaves out what lies behind the row before the camera.
        if (depth <= 0 || depth >= road::view_distance) continue;
        seen.insert({thing.id, thing.wall, int(thing.place.lateral), int(depth), int(std::lround(thing.place.height * 64))});
    }
    for (const auto& thing : view.scenery)
        expected.insert({thing.id, thing.wall, thing.lateral, thing.depth, int(std::lround((view.elevation_at(thing.depth) - thing.drop) * 64))});
    require(seen == expected, "the things beside the road at row " + std::to_string(view.first_row));
}

// The picture of the sprites with the computed edges over it in red.
void save(const std::string& path, road::RoadRenderer& renderer, const road::RaceSimulation& sim, const road::CourseStrip& strip)
{
    const auto view = road::view_of(sim);
    renderer.draw(sim);
    std::vector<std::uint8_t> rgb;
    for (const auto color : std::as_const(renderer.frame).pixels()) {
        const auto& c = renderer.palette()[color];
        rgb.insert(rgb.end(), {c.r, c.g, c.b});
    }
    for (const auto& side : edges_of(strip, view))
        for (const auto& [a, b] : side)
            for (int i = 0, steps = std::min(4000, 1 + int(2 * std::hypot(a.x - b.x, a.y - b.y))); i <= steps; ++i) {
                const Spot spot{std::lerp(a.x, b.x, double(i) / steps), std::lerp(a.y, b.y, double(i) / steps)};
                if (spot.x < 0 || spot.x >= road::width || spot.y < 0 || spot.y >= road::height) continue;
                const auto at = static_cast<std::size_t>(int(spot.y) * road::width + int(spot.x)) * 3;
                rgb[at] = 255; rgb[at + 1] = 0; rgb[at + 2] = 0;
            }
    std::ofstream out(path, std::ios::binary);
    out << "P6\n" << road::width << ' ' << road::height << "\n255\n";
    out.write(reinterpret_cast<const char*>(rgb.data()), static_cast<std::streamsize>(rgb.size()));
    require(out.good(), "cannot write " + path);
}

void check_course(const wrf::Host& host, std::uint32_t id, const std::string& out)
{
    const auto& course = *road::find_course_config(id);
    const auto track = road::load_track(host, course);
    auto renderer = road::load_renderer(host, course, track);
    const road::CourseStrip strip(road::look_of(course, track));
    const int often = track.length() / 7 / 6;
    std::array<Result, 3> results;
    go_around(host, course, [&](Motion motion, int step, const road::RaceSimulation& sim, const road::WorldView& view) {
        compare(strip, view, step, results[motion]);
        require_same_things(strip, view);
        if (step % often == 0)
            save(out + "/" + motions[motion] + "-" + std::to_string(id) + "-" + std::to_string(step) + ".ppm", renderer, sim, strip);
    });
    report(id, results);
}
}  // namespace

int main(int argc, char** argv)
{
    if (argc != 3 && argc != 4) return 2;
    try {
        std::string root = argv[1];
        const wrf_host_v2 services = silent_host(&root, read_file);
        check_course(wrf::Host(services), argc == 4 ? static_cast<std::uint32_t>(std::atoi(argv[3])) : 1u, argv[2]);
    } catch (const std::exception& error) {
        std::fprintf(stderr, "FAIL: %s\n", error.what());
        return 1;
    }
}
