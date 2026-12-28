// The files of a course: what a correct one says, and that a damaged one stops the race.
#include "track_files.h"
#include "fake_host.h"
#include "require.h"
#include <array>
#include <format>
#include <string>
#include <utility>
#include <vector>

using namespace road;

namespace {
// One row and one object as in LEVELnn.json. A test changes a part of them.
const std::string plain_row = R"({"group": 0, "height": 0, "surface": [0, 0, 0], "heading": 0, "rival_line": 0, "rival_jump": false, "minimap": [0, 0]})";
std::string object(const std::string& kind, int id, int x, int y, int z)
{
    return std::format(R"({{"{}": {}, "at": [{}, {}, {}]}})", kind, id, x, y, z);
}
std::string course(const std::string& rows, const std::string& groups)
{
    return R"({"version": 1, "rows": [)" + rows + R"(], "groups": [)" + groups + "]}\n";
}
std::string changed(std::string text, const std::string& from, const std::string& to)
{
    require(text.contains(from), "the test changes a part that is there");
    return text.replace(text.find(from), from.size(), to);
}
std::string joined(const std::vector<std::string>& parts)
{
    std::string all;
    for (const auto& part : parts) all += (all.empty() ? "" : ", ") + part;
    return all;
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
    const auto parse = [&](const std::string& groups) { return parse_course(course(plain_row, groups), table, walls).scenery; };
    const auto scenery = parse("[" + joined({object("object", 0, 100, -8, 3), object("object", 1, 0, 50, 0), object("object", 2, 10, 60, 63),
                                             object("object", 3, 0, 10, 1), object("object", 4, 0, 0, 0)}) + "], [" +
                               joined({object("wall", 0, 50, 40, 20), object("wall", 1, 0, 0, 9), object("wall", 2, 0, 0, 0),
                                       object("wall", 3, 0, 0, 0)}) + "]");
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

    for (const auto& bad : {object("object", 5, 0, 0, 0), object("object", -1, 0, 0, 0), object("wall", 4, 0, 0, 0), object("wall", -1, 0, 0, 0),
                            object("object", 0, 0, 0, 64), object("object", 0, 0, 0, -1), object("object", 0, 40000, 0, 0), object("tree", 0, 0, 0, 0),
                            std::string(R"({"object": 0})"), std::string(R"({"at": [0, 0, 0]})"), std::string(R"({"object": 0, "at": [0, 0]})"),
                            std::string(R"({"object": 0, "wall": 0, "at": [0, 0, 0]})"), std::string(R"({"object": 0, "at": [0, 0, 0], "at": [0, 0, 0]})")})
        require(error_of<std::runtime_error>([&] { parse("[" + bad + "]"); }).starts_with("line 1: "), "refuses " + bad);
    require(parse("[]").objects.size() == 1, "one group without objects");
    std::vector<std::string> many(256, "[" + object("object", 0, 0, 0, 0) + "]");
    require(parse(joined(many)).objects.size() == 256, "as many groups as a course can have");
    many.push_back("[]");
    require(error_of<std::runtime_error>([&] { parse(joined(many)); }) != "no error", "too many groups");
}

void check_rows()
{
    const std::string rows = R"({"group": 1, "height": -5, "surface": [0, 31, 2], "heading": -11000, "rival_line": -1, "rival_jump": true, "minimap": [53, 255]},
 {"minimap": [1, 2], "rival_jump": false, "rival_line": 2047, "heading": 40, "surface": [1, 2, 3], "height": 300, "group": 0},
 )" + changed(plain_row, "\"rival_line\": 0", "\"rival_line\": -2048");
    const auto parse = [](const std::string& text) { return parse_course(text, {}, {}).rows; };
    const std::string file = course(rows, "[], []");
    const auto read = parse(file);
    require(read.size() == 3 && read[0].group == 1 && read[0].elevation == -5 && read[0].heading == -11000, "every row");
    require(read[0].surface == std::array{0u, 31u, 2u} && read[0].minimap == std::array{53, 255}, "left, road and right, and a point");
    require(read[0].recovery_lateral == -1 && read[0].ai_jump, "a line of -1 and a jump");
    require(read[1].recovery_lateral == 2047 && !read[1].ai_jump && read[1].elevation == 300 && read[2].recovery_lateral == -2048,
            "the farthest lines, and names in another order");

    for (std::size_t size = 0; size + 1 < file.size(); ++size) // without the last line break it is still complete
        require(error_of<std::runtime_error>([&] { parse(file.substr(0, size)); }) != "no error", "a shorter file");
    const std::string one = course(plain_row, "[]");
    parse(one);
    for (const auto& [from, to] : std::vector<std::pair<std::string, std::string>>{
             {"\"group\": 0", "\"group\": 1"}, {"\"group\": 0, ", ""}, {"\"group\"", "\"grid\""}, {"\"heading\"", "\"height\""}, {"[0, 0, 0]", "[0, 32, 0]"},
             {"[0, 0, 0]", "[0, 0]"}, {"[0, 0, 0]", "[0, 0, 0, 0]"}, {"\"height\": 0", "\"height\": 32768"}, {"\"height\": 0", "\"height\": -32769"},
             {"\"rival_line\": 0", "\"rival_line\": 2048"}, {"\"rival_line\": 0", "\"rival_line\": -2049"}, {"false", "0"}, {"[0, 0]", "[0, 256]"},
             {"\"version\": 1", "\"version\": 2"}, {"\"version\": 1, ", ""}, {plain_row, ""}, {"\n", "x"}})
        require(error_of<std::runtime_error>([&] { parse(changed(one, from, to)); }) != "no error", "refuses " + to + " for " + from);
    require(error_of<std::runtime_error>([&] { parse(changed(file, "\"heading\": 40", "\"heading\": 4e1")); }) == "line 2: '}' should be here",
            "the error names the line");
}
}  // namespace

int main()
{
    check_object_table();
    check_scenery();
    check_rows();
    std::puts("Every course file is read or refused");
}
