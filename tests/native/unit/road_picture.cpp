// The ground, the sky, the things on the road and the turned picture of a race, without the files of the game.
// scripts/verify_scenes_match.py compares the pictures of whole races.
#include "require.h"
#include "road_canvas.h"
#include "road_ground.h"
#include "road_sky.h"
#include "road_view.h"
#include <algorithm>
#include <cmath>
#include <numbers>
#include <random>

namespace {
std::mt19937 random_numbers(1996);
int random_number(int low, int high) { return std::uniform_int_distribution(low, high)(random_numbers); }

road::Sprite random_picture(int width, int height, int lowest)
{
    road::Sprite picture{width, height, std::vector<std::uint8_t>(std::size_t(width) * height)};
    for (auto& pixel : picture.pixels) pixel = std::uint8_t(random_number(lowest, 200));
    return picture;
}

void check_sky()
{
    const auto sky = random_picture(320, 100, 1);
    auto skyline = random_picture(320, 100, 1);
    for (auto& pixel : skyline.pixels) pixel *= random_number(0, 1);
    const auto color = [](wrf::PixelView picture, int x, int y) {
        return picture[std::clamp(y, 0, 99), (x % 320 + 320) % 320];
    };
    for (int i = 0; i < 50; ++i) {
        road::Camera camera;
        camera.front_scroll = std::int64_t{random_number(-400, 5)} << 17;
        camera.back_scroll = std::int64_t{random_number(-400, 5)} << 17;
        camera.y = random_number(-3000, 3000);
        const int skyline_x = std::min(0, int(camera.front_scroll >> 17)), sky_x = int(camera.back_scroll >> 17);
        wrf::Frame frame;
        road::draw_sky(frame.view(), sky.view(), skyline.view(), camera);
        for (int y = 0; y < 200; ++y)
            for (int x = 0; x < 320; ++x) {
                const auto near = color(skyline.view(), x - skyline_x, y - camera.y * 64 / 2368);
                const auto far = color(sky.view(), x - sky_x, y - camera.y * 64 / 2048);
                require(frame[y, x] == (near ? near : far), "each place shows the skyline or the sky behind it");
            }
    }
}

void check_turning()
{
    std::array<std::int16_t, 512> sine;
    for (int i = 0; i < 512; ++i) sine[i] = std::int16_t(std::lround(256 * std::sin(i * std::numbers::pi / 256)));
    for (int mode = 0; mode <= 3; ++mode)
        for (double steering = -6; steering <= 6; steering += 0.5) {
            // The outermost rows are not part of a picture that turns further. A read outside the world stops the test.
            wrf::Frame world, shown;
            world.clear(7);
            if (mode >= 2) {
                std::ranges::fill(world.pixels().first(320), 1);
                std::ranges::fill(world.pixels().last(320), 1);
            }
            shown.clear(9);
            road::draw_turned(shown, world, sine, mode, steering);
            const int rows = mode ? 192 : 194;
            require(std::ranges::count(shown.pixels(), 7) == rows * 320 &&
                    std::ranges::count(shown.pixels().first(320), 0) == 320 &&
                    std::ranges::count(shown.pixels(), 0) == (200 - rows) * 320, "a turned picture has no holes");
        }

    wrf::Frame world, shown;
    for (int y = 0; y < 200; ++y)
        for (int x = 0; x < 320; ++x) world[y, x] = std::uint8_t(y);
    wrf::Frame level = world;
    road::draw_turned(shown, level, sine, 0, 5);
    require(shown[1, 0] == 5 && shown[194, 319] == 198 && level == world, "without turning the picture only moves up");
    road::draw_turned(shown, world, sine, 3, 5);
    require(shown[100, 310] > shown[100, 10], "a turn to the right lowers the left side");
    require(road::rotation_mode({.rotation = 200}) == 3, "a damaged setting turns as far as the highest one");
}

void check_ground()
{
    road::TrackData track;
    track.rows.assign(100, {.group = 0, .elevation = 0, .surface = {0, 1, 2}, .heading = 0});
    const road::Sprite tiles{640, 96, [] {
        std::vector<std::uint8_t> pixels(640 * 96);
        for (std::size_t i = 0; i < pixels.size(); ++i) pixels[i] = std::uint8_t(50 * (1 + i / (640 * 32)));
        return pixels;
    }()};
    road::Camera camera;
    camera.y = 99;
    const road::RoadGeometry flat(track, 0, camera);
    wrf::Frame textured, plain;
    road::draw_ground(textured.view(), flat, tiles.view(), true);
    road::draw_ground(plain.view(), flat, tiles.view(), false);
    require(textured == plain, "tiles of one color look the same without their pictures");
    require(plain[198, 160] == 103 && plain[110, 0] < 60 && plain[110, 160] >= 100 && plain[110, 319] >= 150,
            "the road lies between the two sides");
    require(!plain[100, 160] && !flat.rows()[100].segment, "nothing above the horizon");
    for (int depth = 0; depth < road::view_distance; ++depth) require(!flat.center(depth), "a straight road does not bend");
    require(flat.clip_y(0) == 199 && flat.clip_y(2000) > flat.clip_y(2500), "a flat road hides nothing in front of it");

    for (int i = 10; i < 20; ++i) track.rows[i].elevation = 60;
    const road::RoadGeometry hill(track, 0, camera);
    require(hill.clip_y(1500) < flat.clip_y(1500), "a hill reaches higher on the screen");
    for (int i = 0; i < 100; ++i) track.rows[i].heading = -8 * i;
    const road::RoadGeometry bent(track, 0, camera);
    require(bent.center(2500) > bent.center(1000) && bent.center(1000) > 0, "a road that turns moves further aside");
}

void check_canvas()
{
    const auto picture = random_picture(40, 30, 0);
    const auto view = picture.view();
    const road::Placement place{.x = 25, .y = 15, .width = 40, .height = 30, .clip = 20, .depth = 100};
    for (const auto paint : {road::Paint::normal, road::Paint::second, road::Paint::flash})
        for (const auto scaling : {road::Scaling::runs, road::Scaling::steps}) {
            wrf::Frame frame;
            road::Canvas(frame).draw(view, place, paint, scaling);
            for (int y = 0; y < 200; ++y)
                for (int x = 0; x < 320; ++x) {
                    const int column = x - 5;
                    int color = y < 20 && column >= 0 && column < 40 ? view[y, column] : 0;
                    const int before = color && (y * 40 + column) % 4 ? view[y, column - 1] : 255;
                    if (color && paint == road::Paint::flash) color = 127;
                    if (color && paint == road::Paint::second) color = std::uint8_t(color - 32 - (before < 32));
                    require(frame[y, x] == color, "a picture in its own size, above the clip row");
                }
        }

    // Every size and every place, also outside the screen. The assertions of the library watch the pixels.
    for (int i = 0; i < 2000; ++i) {
        wrf::Frame frame;
        const road::Placement any{random_number(-60, 380), random_number(-60, 260), random_number(1, 40), random_number(1, 30),
                                  random_number(-5, 200), random_number(1, 2623)};
        const road::Sprite solid{40, 30, std::vector<std::uint8_t>(1200, 5)};
        road::Canvas(frame).draw(solid.view(), any, road::Paint::normal, road::Scaling(i % 2));
        const int left = any.x - any.width / 2, top = any.y - any.height / 2;
        const int columns = std::max(0, std::min(320, left + any.width) - std::max(0, left));
        const int rows = std::max(0, std::min(any.clip, top + any.height) - std::max(0, top));
        require(std::ranges::count(frame.pixels(), 5) == columns * rows, "a scaled picture fills its place");
    }

    wrf::Frame frame;
    road::Canvas canvas(frame);
    const road::ScreenWall wall{.corners = {{{10, 20}, {110, 20}, {110, 80}, {10, 80}}}, .texture = nullptr, .color = 9};
    canvas.draw_front_wall(wall, 300, 200);
    require(std::ranges::count(frame.pixels(), 9) == 100 * 60 && frame[20, 10] == 9 && frame[79, 109] == 9, "a front wall");
    auto side = wall;
    side.color = 8;
    canvas.draw_side_wall(side, 301, 200);
    require(std::ranges::count(frame.pixels(), 9) == 100 * 60, "a wall further away stays hidden");
    canvas.draw_side_wall(side, 300, 50);
    require(frame[21, 10] == 8 && frame[50, 109] == 8 && frame[51, 109] == 9, "the last one at the same depth covers the others");
    canvas.forget_depths();
    const road::Sprite tile{2, 2, {1, 2, 3, 4}};
    side.texture = &tile;
    canvas.draw_side_wall(side, 2000, 200);
    require(frame[30, 20] == 1 && frame[30, 100] == 2 && frame[75, 20] == 3 && frame[75, 100] == 4, "a side wall keeps its texture upright");
    canvas.draw_front_wall({side.corners, &tile, 0}, 1999, 200);
    require(frame[30, 20] == 1 && frame[30, 100] == 2 && frame[75, 20] == 3 && frame[75, 100] == 4, "so does a front wall");
}
}  // namespace

int main()
{
    check_canvas();
    check_sky();
    check_turning();
    check_ground();
}
