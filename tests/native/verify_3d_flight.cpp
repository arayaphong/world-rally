// The straight course of the 3D renderers against the DOS picture: verify_3d_flight GAME_ROOT OUTPUT_DIR [COURSE]
// The camera flies one lap over the middle of the road and one from edge to edge, and then the player drives one. In each
// moment the edges of the road, computed as a graphics card will do it, must lie where the sprites draw them. The
// things beside the road must be the same ones as in the view. No course number means Scotland.
#include "unit/require.h"
#include "3d/course_strip.h"
#include "3d/strip_camera.h"
#include "road.h"
#include "road_controller.h"
#include "road_course_config.h"
#include "road_render.h"
#include "road_sim_physics.h"
#include "silent_host.h"
#include "sprites/road_ground.h"
#include "track_files.h"
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <limits>
#include <set>
#include <stdexcept>
#include <string>
#include <tuple>
#include <vector>

namespace {
constexpr double allowed = 2; // pixels of the 320x200 picture
// ROAD rounds to whole pixels several times, so that its edges are not smooth lines. A few spots lie further away.
constexpr double enough_within = .97, allowed_mean = 2.5; // of all spots, and in the worst picture

// ROAD rounds the width of the road down to whole pixels, at the end of a piece of road and again in each row, and takes
// the depth of the row from it. In a bend this moves
// the row: at a depth of 2,500 the road is 20 pixels wide, and one pixel of width moves a sharp bend by seven. The edge
// jumps to and fro from row to row there. The exact road lies between, so this much is not its error: the way that the
// road goes to the side between the depths that can end up with the same width.
double rounding_of(const road::WorldView& view, double depth)
{
    constexpr int one_pixel_wide = 51200;
    const auto side = [&](int at) { return view.bend_at(std::min(at, road::view_distance - 1)) * 64. / at; };
    const int pixels = static_cast<int>(one_pixel_wide / depth);
    const int smallest = one_pixel_wide / (pixels + 2), largest = one_pixel_wide / pixels;
    double most = 0;
    for (int at = smallest; at <= largest; ++at) most = std::max(most, std::abs(side(at) - side(largest)));
    return most;
}

std::int32_t read_file(void* root, const char* path, std::uint64_t offset, std::uint8_t* out, std::uint32_t capacity,
                       std::uint32_t* got)
{
    *got = 0;
    std::ifstream input(*static_cast<std::string*>(root) + "/" + path, std::ios::binary);
    if (!input) return -2;
    input.seekg(static_cast<std::streamoff>(offset));
    input.read(reinterpret_cast<char*>(out), capacity);
    *got = static_cast<std::uint32_t>(input.gcount());
    return 0;
}

road::RaceSimulation race_on(const wrf::Host& host, const road::CourseConfig& course)
{
    road::RaceSimulation sim;
    sim.track = road::load_track(host, course);
    sim.player = road::cars - 1;
    sim.player_controls().assign(road::ControllerKind::human);
    for (int i = 0; i < road::cars; ++i) {
        auto& car = sim.field[i];
        car.id = i;
        car.steering_limit = road::car_tuning(car.id).turn / 65536.;
        car.progress = sim.track.length() - 1000 + (7 - i) * 64;
        car.lateral = i % 2 ? -128 : 128;
    }
    sim.race.player_rank = road::cars;
    sim.init_car_heights();
    sim.init_moving_objects();
    sim.init_weapons();
    sim.init_opponents();
    sim.camera.advance(sim.track, sim.field[sim.player]);
    return sim;
}

struct Spot { double x{}, y{}, depth{}; };
struct Line { Spot a, b; };

double distance_to(const Spot& spot, const std::vector<Line>& lines)
{
    double best = std::numeric_limits<double>::infinity();
    for (const auto& [a, b] : lines) {
        const double dx = b.x - a.x, dy = b.y - a.y, size = dx * dx + dy * dy;
        const double part = size ? std::clamp(((spot.x - a.x) * dx + (spot.y - a.y) * dy) / size, 0., 1.) : 0;
        best = std::min(best, std::hypot(spot.x - a.x - part * dx, spot.y - a.y - part * dy));
    }
    return best;
}

bool on_screen(const Spot& spot) { return spot.x >= 0 && spot.x <= road::width && spot.y >= 0 && spot.y < road::height - 1; }

// The two edges of the road as visible lines, from the left one on.
using Edges = std::array<std::vector<Line>, 2>;

// What the graphics card will draw: the straight course through the camera, hidden by nearer hills.
Edges edges_of(const road::CourseStrip& strip, const road::WorldView& view)
{
    const road::StripCamera camera(view);
    Edges edges;
    double horizon = road::height;
    for (int row = view.first_row; row <= view.first_row + road::view_distance / road::section; ++row) {
        double farthest_y = horizon;
        for (int side = 0; side < 2; ++side) {
            const float lateral = (side ? 1 : -1) * road::CourseStrip::road_half_width;
            const auto point = [&](int at) {
                return camera.project({lateral, strip.elevation_at_row(at), static_cast<float>(at * road::section)});
            };
            auto near = point(row), far = point(row + 1);
            if (!road::cut_to_depths(near, far, road::StripCamera::nearest, road::StripCamera::farthest)) continue;
            Spot a{near.column(), near.row(), near.depth}, b{far.column(), far.row(), far.depth};
            farthest_y = std::min(farthest_y, b.y);
            if (b.y >= horizon || b.y >= a.y) continue; // behind a hill, or its far side
            if (a.y > horizon) a = {std::lerp(b.x, a.x, (horizon - b.y) / (a.y - b.y)), horizon, b.depth};
            edges[side].push_back({a, b});
        }
        horizon = std::min(horizon, farthest_y);
    }
    return edges;
}

// What the sprites draw, from the pixels where the edge is in the picture. The ground gets a color for each side.
struct SpriteGround {
    wrf::Frame frame;
    Edges edges;
    std::array<std::vector<Spot>, 2> spots;

    // The breaks are rows where the road goes behind a hill.
    SpriteGround(road::WorldView view, const std::vector<double>& breaks)
    {
        constexpr int tile_width = 64, tile_height = 32;
        for (auto& row : view.rows) row.surface = {0, 1, 2};
        std::vector<std::uint8_t> tiles(3 * tile_width * tile_height);
        for (std::size_t i = 0; i < tiles.size(); ++i) tiles[i] = static_cast<std::uint8_t>(16 * (1 + i / (tile_width * tile_height)));
        const road::RoadGeometry geometry(view);
        frame.clear(0);
        road::draw_ground(frame.view(), geometry, wrf::PixelView(tiles.data(), 3 * tile_height, tile_width), false);
        const auto pixels = frame.pixels();
        const road::GroundRow* last = nullptr;
        for (int y = 0; const road::GroundRow& row : geometry.rows()) {
            if (row.road) {
                const auto kind = [&](int x) { return pixels[static_cast<std::size_t>(y * road::width + x)] / 16; };
                for (int side = 0; side < 2; ++side) {
                    const int x = row.left + side * row.width;
                    if (x > 0 && x < road::width) require(kind(x - 1) == 1 + side && kind(x) == 2 + side, "the picture has the edge there");
                    spots[side].push_back({double(x), double(y), double(row.depth)});
                    if (last && std::ranges::none_of(breaks, [y](double at) { return std::abs(y - .5 - at) < 1.5; }))
                        edges[side].push_back({{double(last->left + side * last->width), double(y - 1)}, {double(x), double(y)}});
                    else
                        edges[side].push_back({{double(x), double(y)}, {double(x), double(y)}});
                }
            }
            last = row.road ? &row : nullptr;
            ++y;
        }
    }
};

struct Result {
    double worst{}, sum{}, worst_excess{}, worst_mean{};
    double moment_sum{};
    std::size_t moment_spots{};
    std::size_t spots{}, near{}, wrong{}, below_hills{};
    int worst_moment{};
    void add(double error, double rounding, int moment)
    {
        worst = std::max(worst, error);
        if (error - rounding > worst_excess) { worst_excess = error - rounding; worst_moment = moment; }
        sum += error;
        moment_sum += error;
        ++spots;
        ++moment_spots;
        near += error <= allowed;
        wrong += error > allowed + rounding;
    }
    void end_moment()
    {
        if (moment_spots) worst_mean = std::max(worst_mean, moment_sum / double(moment_spots));
        moment_sum = 0;
        moment_spots = 0;
    }
};

void compare(const road::CourseStrip& strip, const road::WorldView& view, int moment, Result& result)
{
    const Edges drawn = edges_of(strip, view);
    std::vector<double> breaks;
    for (const auto& lines : drawn)
        for (std::size_t i = 1; i < lines.size(); ++i)
            if (lines[i].a.y != lines[i - 1].b.y || lines[i].a.x != lines[i - 1].b.x) breaks.push_back(lines[i].a.y);
    const SpriteGround sprites(view, breaks);
    for (int side = 0; side < 2; ++side) {
        // On the top of a steep hill the ground ends above the lower edge of the picture, because ROAD draws none that
        // is nearer than 64. It then shows a far piece of road below the hill.
        const double foot = drawn[side].empty() ? road::height : drawn[side].front().a.y;
        for (const Spot& spot : sprites.spots[side])
            if (spot.y > foot) ++result.below_hills;
            else if (on_screen(spot)) result.add(distance_to(spot, drawn[side]), rounding_of(view, spot.depth), moment);
        // The other way around, in each row of pixels. ROAD does not draw the highest row of a hill, which can hold a
        // long piece of flat road, and rounds the row below it.
        for (const auto& [a, b] : drawn[side])
            for (double y = std::ceil(b.y); y < a.y; ++y) {
                if (std::ranges::any_of(breaks, [y](double at) { return std::abs(y - at) < 2; }) || y < drawn[side].back().b.y + 2) continue;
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
    auto sim = race_on(host, course);
    sim.track.setup.rotation = 0; // the picture turns after the road is drawn
    auto renderer = road::load_renderer(host, course, sim.track);
    const road::CourseStrip strip(road::look_of(course, sim.track));
    const int length = sim.track.length();
    const auto name = [&](const char* kind, int number) { return out + "/" + kind + "-" + std::to_string(id) + "-" + std::to_string(number) + ".ppm"; };

    // Seven units in each step meet every place in a row. First the camera flies over the middle, then it swings from
    // edge to edge with a turned wheel. No car can do that, because walls stand on the road.
    Result flight, swing, drive;
    auto& player = sim.field[sim.player];
    sim.camera.fly_in = 0;
    for (Result* result : {&flight, &swing})
        for (int way = 0, step = 0; way < length + 4 * road::section; way += 7, ++step) {
            for (auto& car : sim.field) car.progress = length / 2; // out of sight
            player.progress = length - 2 * road::section + way;
            const double turn = result == &swing ? way / 300. : 0;
            player.lateral = 390 * std::sin(turn);
            player.steer = player.steering_limit * std::cos(turn) * (result == &swing);
            sim.init_car_heights();
            sim.camera.advance(sim.track, player);
            const auto view = road::view_of(sim);
            compare(strip, view, step, *result);
            require_same_things(strip, view);
            if (step % (length / 7 / 6) == 0) save(name(result == &swing ? "swing" : "flight", step), renderer, sim, strip);
        }

    // A lap of a real race, with its jumps and the way down to the grid.
    sim = race_on(host, course);
    sim.track.setup.rotation = 0;
    const auto& car = sim.field[sim.player];
    int moments = 0;
    while (car.progress < 2 * length + 1000 && moments < 9000) {
        const double off = sim.track.segment_at(road::row_of(car.progress) + 4).recovery_lateral - car.lateral;
        std::uint32_t buttons = road::kAccelerate;
        if (off > 12) buttons |= road::kRight;
        if (off < -12) buttons |= road::kLeft;
        if (moments % 350 > 344) buttons |= road::kJump;
        sim.player_controls().set_buttons(buttons);
        sim.step();
        sim.events.clear();
        const auto view = road::view_of(sim);
        compare(strip, view, moments, drive);
        require_same_things(strip, view);
        if (++moments % 400 == 0) save(name("drive", moments), renderer, sim, strip);
    }
    for (const auto& [kind, r] : {std::pair{"flight", &flight}, std::pair{"swing", &swing}, std::pair{"drive", &drive}})
        std::printf("Course %u %s: %zu spots, mean %.2f pixels, %.2f%% within %.0f, worst %.2f, worst without the rounding of ROAD "
                    "%.2f at %d, %.3f%% over 2 even so, worst mean of a picture %.2f, %zu spots below hills\n", id, kind, r->spots, r->sum / double(r->spots), 100. * double(r->near) / double(r->spots),
                    allowed, r->worst, r->worst_excess, r->worst_moment, 100. * double(r->wrong) / double(r->spots), r->worst_mean, r->below_hills);
    std::fflush(stdout);
    require(car.progress > 2 * length, "the race goes on into the next lap");
    for (const Result* result : {&flight, &swing, &drive}) {
        require(double(result->near) >= enough_within * double(result->spots), "the edges of the road lie elsewhere");
        require(result->worst_mean <= allowed_mean, "the edges of the road lie elsewhere in one picture");
    }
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
