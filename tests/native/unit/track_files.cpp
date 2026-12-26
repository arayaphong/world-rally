// The files of a course: what a correct one says, and that a damaged one stops the race.
#include "track_files.h"
#include "fake_host.h"
#include "require.h"
#include <initializer_list>
#include <string>
#include <vector>

using namespace road;

namespace {
using Bytes = std::vector<std::uint8_t>;

Bytes words(std::initializer_list<int> values)
{
    Bytes bytes;
    for (const int value : values) bytes.push_back(std::uint8_t(value)), bytes.push_back(std::uint8_t(value >> 8));
    return bytes;
}
constexpr int end = 0xffff;

template <class Parse>
void require_every_shorter_file_fails(const Bytes& file, Parse parse)
{
    parse(file);
    for (std::size_t size = 0; size < file.size(); ++size)
        error_of<std::exception>([&] { parse(Bytes(file.begin(), file.begin() + std::ptrdiff_t(size))); });
}

void check_object_table()
{
    const auto table = parse_object_table("# comment\n\nH 1 81 5\n1 0 300 8 -60 -39 57 40\n 1 0 7 9\t-1 -2 1 2 \r\n0 3 0 64 -300 0 300 0", 3);
    require(table.size() == 3, "one entry for each picture");
    const auto& object = table[1];
    require(object.sprite_height == 81 && object.sound == 5, "the line with H");
    require(object.boxes.size() == 2 && object.boxes[0].left == -60 && object.boxes[0].top == -39 &&
                object.boxes[0].right == 57 && object.boxes[0].bottom == 40, "a line for each box");
    require(object.kind == ObjectKind::solid && object.param == 7 && object.depth == 9, "the last line counts");
    require(table[0].kind == ObjectKind::deck && table[2].boxes.empty(), "the other objects");
    for (const char* line : {"H", "H 0 0 0", "H 0 5 16", "H 0 5 -1", "H 0 5 1 9", "H 3 5 1", "H -1 5 1", "0 0 0 8 -1 -1 1", "0 0 0 8 -1 -1 1 1 1",
                             "3 0 0 8 -1 -1 1 1", "-1 0 0 8 -1 -1 1 1", "0 10 0 8 -1 -1 1 1", "0 -1 0 8 -1 -1 1 1", "0 0 0 8 1 -1 -1 1",
                             "0 0 0 8 1.5 1 2 1", "0 0 0 x", "words", " ", "0 0 0 99999999999 -1 -1 1 1"})
        error_of<std::runtime_error>([&] { parse_object_table(line, 3); });
}

void check_scenery()
{
    const auto table = parse_object_table("0 0 0 9 -10 -20 10 20\n1 3 0 8 -100 0 100 0\n1 3 0 8 -7 0 7 0\n2 4 0 8 -1 -1 1 1\n3 9 0 40 -5 -6 5 6", 5);
    const std::vector<Wall> walls{
        {0, 0, {{0, -320, -16}, {0, -576, 16}, {0, 320, 16}, {0, 320, -16}}, 2}, // along the road
        {0, 0, {{-280, -30, 0}, {280, -30, 0}, {280, 320, 0}, {-280, 320, 0}}, 0}, // across it
        {0, 0, {{-280, 5, -16}, {280, 5, -16}, {280, 5, 16}, {-280, 5, 16}}, 1}, // flat
        {0, 0, {{-280, -128, 16}, {280, -128, 16}, {280, 128, -16}, {-280, 128, -16}}, 1}, // a slope
    };
    const auto parse = [&](const Bytes& file) { return parse_scenery(file, table, walls); };
    const Bytes file = words({0, 500, -8, 3, 1, 400, 50, 0, 2, 410, 60, 63, 3, 400, 10, 1, 4, 400, 0, 0, end, // sprites
                              0x1000, 450, 40, 20, 0x1001, 400, 0, 9, 0x1002, 400, 0, 0, 0x1003, 400, 0, 0, end, end});
    const auto scenery = parse(file);
    require(scenery.objects.size() == 2 && scenery.props.size() == 2 && scenery.obstacles.size() == 2 && scenery.decks.size() == 2, "two groups");
    const auto& sprites = scenery.objects[0];
    require(sprites.size() == 4 && sprites[0].id == 0 && sprites[0].x == 100 && sprites[0].y == -8 && sprites[0].z == 3, "a picture");
    require(sprites[2].id == 3 && sprites[2].y == 210, "a launch ramp lies lower than its file says");
    require(scenery.props[0].size() == 1 && scenery.props[0][0].x == 10 && scenery.props[0][0].z == 63, "a prop is not drawn in place");
    require(scenery.decks[0].size() == 2 && scenery.decks[0][1].left == -7 && scenery.decks[0][1].height == 50, "each box of a deck");
    const auto is = [](const Obstacle& o, int left, int top, int right, int bottom, int near, int far) {
        return o.left == left && o.top == top && o.right == right && o.bottom == bottom && o.near == near && o.far == far;
    };
    require(scenery.obstacles[0].size() == 2 && is(scenery.obstacles[0][0], 90, -28, 110, 12, -1, 7), "a box around a picture");
    require(is(scenery.obstacles[0][1], -5, 204, 5, 216, -19, 21) && scenery.obstacle_reach == 20, "the longest object");
    const auto& stops = scenery.obstacles[1];
    require(scenery.objects[1].size() == 4 && stops.size() == 2, "only upright walls stop a car");
    require(is(stops[0], 46, 40 - 304, 54, 360, 4, 36) && stops[0].kind == ObjectKind::wall && stops[0].id == 0x1000, "a wall along the road");
    require(is(stops[1], -280, 0, 280, 320, 5, 13), "a wall across the road");

    require_every_shorter_file_fails(file, parse);
    for (const auto& bad : {words({5, 400, 0, 0, end, end}), words({0x0fff, 400, 0, 0, end, end}), words({0x1004, 400, 0, 0, end, end}),
                            words({0, 400, 0, 64, end, end}), words({0, 400, 0, -1, end, end})})
        error_of<std::runtime_error>([&] { parse(bad); });
    require(parse(words({end, end})).objects.size() == 1, "one group without objects");
    Bytes many;
    for (int i = 0; i < 256; ++i) many.insert_range(many.end(), words({0, 400, 0, 0, end}));
    Bytes closed = many;
    closed.insert_range(closed.end(), words({end}));
    require(parse(closed).objects.size() == 256, "as many groups as a course can have");
    many.insert_range(many.end(), words({0, 400, 0, 0, end, end}));
    error_of<std::runtime_error>([&] { parse(many); });
}

void check_rows()
{
    const Bytes file = words({1, -5, 0, 31, 2, -11000, 0x8fff, 0, 300, 1, 2, 3, 40, 0x07ff, 0, 0, 0, 0, 0, 0, 0x7800, end, 9});
    const auto rows = parse_rows(file, 2);
    require(rows.size() == 3 && rows[0].group == 1 && rows[0].elevation == -5 && rows[0].heading == -11000, "rows until the mark");
    require(rows[0].surface == std::array{0u, 31u, 2u}, "left, road and right");
    require(rows[0].recovery_lateral == -1 && rows[0].ai_jump, "a line of -1 and a jump");
    require(rows[1].recovery_lateral == 2047 && !rows[1].ai_jump && rows[2].recovery_lateral == -2048, "the farthest lines");
    require_every_shorter_file_fails(Bytes(file.begin(), file.end() - 2), [](const Bytes& part) { parse_rows(part, 2); });
    error_of<std::runtime_error>([&] { parse_rows(file, 1); });
    error_of<std::runtime_error>([&] { parse_rows(words({0, 0, 0, 32, 0, 0, 0, end}), 1); });
    error_of<std::runtime_error>([&] { parse_rows(words({end}), 1); });
}
}  // namespace

int main()
{
    check_object_table();
    check_scenery();
    check_rows();
    std::puts("Every course file is read or refused");
}
