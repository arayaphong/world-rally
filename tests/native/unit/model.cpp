// Models of things in binary glTF: what the reader takes, and that a damaged file stops with an error.
#include "3d/model.h"
#include "fake_host.h"
#include "make_png.h"
#include "require.h"
#include <bit>
#include <random>
#include <stdexcept>
#include <string>

namespace {
void add_word(Bytes& out, std::uint32_t word)
{
    for (int shift = 0; shift < 32; shift += 8) out.push_back(static_cast<std::uint8_t>(word >> shift));
}

const std::string triangle_and_line = R"({"asset": {"version": "2.0"}, "scenes": [{"nodes": [0]}], "nodes": [{"mesh": 0, "name": "a"}],
"buffers": [{"byteLength": 84}],
"bufferViews": [{"buffer": 0, "byteOffset": 0, "byteLength": 36}, {"buffer": 0, "byteOffset": 36, "byteLength": 24}, {"buffer": 0, "byteOffset": 60, "byteLength": 24}],
"accessors": [{"bufferView": 0, "componentType": 5126, "count": 3, "type": "VEC3", "min": [0.5, 1, 2], "max": [1, 2, 3]},
 {"bufferView": 1, "componentType": 5126, "count": 2, "type": "VEC3"}, {"bufferView": 2, "componentType": 5126, "count": 2, "type": "VEC3"}],
"materials": [{"name": "body", "doubleSided": true, "pbrMetallicRoughness": {"baseColorFactor": [1, 0, 0.21764, 1], "metallicFactor": 0}}, {"name": "fine"}, {"name": "outline"}],
"meshes": [{"primitives": [{"attributes": {"POSITION": 0}, "mode": 4, "material": 0}, {"attributes": {"POSITION": 1}, "mode": 1, "material": 1},
 {"attributes": {"POSITION": 2}, "mode": 1, "material": 2}]}]})";

Bytes file_of(std::string text, int numbers = 21)
{
    text.resize((text.size() + 3) / 4 * 4, ' ');
    Bytes out;
    const auto data = static_cast<std::uint32_t>(numbers * 4);
    for (const std::uint32_t word : {0x46546c67u, 2u, static_cast<std::uint32_t>(28 + text.size()) + data, static_cast<std::uint32_t>(text.size()), 0x4e4f534au})
        add_word(out, word);
    out.insert(out.end(), text.begin(), text.end());
    add_word(out, data);
    add_word(out, 0x004e4942);
    for (int i = 0; i < numbers; ++i) add_word(out, std::bit_cast<std::uint32_t>(static_cast<float>(i) + .5f));
    return out;
}

std::string with(const std::string& old, const std::string& changed)
{
    std::string text = triangle_and_line;
    const auto at = text.find(old);
    require(at != std::string::npos, "text to change: " + old);
    return text.replace(at, old.size(), changed);
}

void check_good()
{
    const auto model = road::read_model(file_of(triangle_and_line));
    require(model.triangles.size() == 1 && model.triangles[0].corners.size() == 3 && model.lines.size() == 2, "one triangle and two lines");
    require(model.triangles[0].color == road::MeshColor{255, 0, 128}, "the color as a screen shows it");
    require(model.triangles[0].kind == road::ModelFace::body, "for every style");
    require(road::read_model(file_of(with("\"name\": \"body\"", "\"name\": \"paint\""))).triangles[0].kind == road::ModelFace::paint, "only for solid shapes");
    const auto& corner = model.triangles[0].corners[1];
    require(corner.lateral == 3.5f && corner.height == 4.5f && corner.distance == -5.5f, "the way ahead turns around");
    require(model.lines[0].kind == road::ModelLine::outline && model.lines[0].ends[0].lateral == 15.5f && model.lines[1].kind == road::ModelLine::fine,
            "the shape comes first");
    require(road::read_model(file_of(with("\"name\": \"body\"", "\"name\": \"along\""))).triangles[0].kind == road::ModelFace::along, "a picture that goes on");
    require(road::read_model(file_of(with("\"name\": \"body\"", "\"name\": \"shadow\""))).triangles[0].kind == road::ModelFace::shadow, "a shadow");
    require(model.triangles[0].spots.empty(), "no picture");
    const auto pictured = road::read_model(file_of(with(R"({"POSITION": 0})", R"({"POSITION": 0, "_TEXTURE": 0})")));
    require(pictured.triangles[0].spots.size() == 3 && pictured.triangles[0].spots[1] == road::TextureSpot{3.5f, 4.5f, 5.5f}, "a spot in the picture for each corner, as it is");
}

// The triangle with a normal at each corner and shades, as the detailed car has it. Its shadows are the first numbers of the file.
std::string shaded(const std::string& name, const std::string& extras, const std::string& attributes = R"("NORMAL": 0, "_SHADOW": 3)")
{
    std::string text = with(R"({"POSITION": 0})", "{\"POSITION\": 0, " + attributes + "}");
    const auto change = [&](const std::string& old, const std::string& changed) { text.replace(text.find(old), old.size(), changed); };
    change("\"name\": \"body\"", "\"name\": \"" + name + "\", \"extras\": {" + extras + "}");
    change(R"("type": "VEC3"}],)", R"("type": "VEC3"}, {"bufferView": 0, "componentType": 5126, "count": 3, "type": "SCALAR"}],)");
    return text;
}

const std::string nine = R"("shades": [[0,0,0],[1,1,1],[2,2,2],[3,3,3],[4,4,4],[5,5,5],[6,6,6],[7,7,7],[8,9,255]])";

void check_shaded()
{
    const auto model = road::read_model(file_of(shaded("shaded", nine)));
    const auto& part = model.triangles[0];
    require(part.kind == road::ModelFace::shaded && part.shades[8] == road::MeshColor{8, 9, 255} && part.both_sides, "shades of its own");
    require(part.normals.size() == 3 && part.normals[1].lateral == 3.5f && part.normals[1].distance == -5.5f, "normals turn around like points");
    require(part.shadows == std::vector{.5f, 1.5f, 2.5f}, "a shadow for each corner");
    require(road::read_model(file_of(shaded("car", ""))).triangles[0].kind == road::ModelFace::car, "the color of a car needs no shades");

    const std::string eight = nine.substr(0, nine.rfind(",[")) + "]", ten = nine.substr(0, nine.size() - 1) + ",[1,1,1]]";
    for (const auto& file : {shaded("shaded", ""), shaded("lamp", ""), shaded("shaded", eight), shaded("shaded", ten), shaded("shaded", nine, R"("NORMAL": 0)"),
                             shaded("shaded", nine, R"("_SHADOW": 3)"), shaded("shaded", nine, R"("NORMAL": 1, "_SHADOW": 3)"),
                             shaded("shaded", nine, R"("NORMAL": 3, "_SHADOW": 3)"), shaded("shaded", nine, R"("NORMAL": 0, "_SHADOW": 0)")})
        require(error_of<std::runtime_error>([&] { road::read_model(file_of(file)); }) != "no error", "refuses half of the light: " + file);
}

void check_bad()
{
    const auto refuses = [](const Bytes& file, const std::string& what) {
        require(error_of<std::runtime_error>([&] { road::read_model(file); }) != "no error", "refuses " + what);
    };
    refuses({}, "nothing");
    refuses(file_of("{}", 0).size() > 8 ? Bytes(8, 'x') : Bytes{}, "something else");
    refuses(file_of(triangle_and_line, 20), "a point outside the data");
    for (const auto& [old, changed] : {std::pair{"\"count\": 3", "\"count\": 2"}, {"\"count\": 3", "\"count\": 2000000000"}, {"5126", "5123"}, {"VEC3", "VEC2"},
                                       {"\"mode\": 4", "\"mode\": 5"}, {"\"POSITION\": 0", "\"POSITION\": 9"}, {"\"POSITION\": 0", "\"NORMAL\": 0"},
                                       {R"({"POSITION": 0})", R"({"POSITION": 0, "_TEXTURE": 1})"}, {R"({"POSITION": 0})", R"({"POSITION": 0, "_TEXTURE": 9})"},
                                       {"\"name\": \"fine\"", "\"name\": \"thick\""}, {"\"name\": \"body\"", "\"name\": \"skin\""}, {"\"material\": 2", "\"material\": 3"}, {"\"byteOffset\": 60", "\"byteOffset\": 90"},
                                       {"\"byteLength\": 36}", "\"byteLength\": 36, \"byteStride\": 16}"}})
        refuses(file_of(with(old, changed)), changed);

    // Any damage ends in a model or in an error.
    const Bytes good = file_of(triangle_and_line);
    for (std::size_t size = 0; size < good.size(); size += 7) refuses(Bytes(good.begin(), good.begin() + static_cast<std::ptrdiff_t>(size)), "a short file");
    std::mt19937 random(5);
    for (int round = 0; round < 3000; ++round) {
        Bytes file = good;
        for (int i = 0; i < 3; ++i) file[random() % file.size()] = static_cast<std::uint8_t>(random());
        error_of<std::runtime_error>([&] { road::read_model(file); });
    }
}

void check_files()
{
    FakeHost fake;
    fake.files["assets/MODELS/00/object-01.glb"] = fake.files["assets/MODELS/00/wall-02.glb"] = file_of(triangle_and_line);
    const wrf::Host host(fake.base());
    const auto models = road::load_models(host, "00", 3);
    constexpr road::Wall wall{};
    require(models.find({1, nullptr, {}}) && !models.find({0, nullptr, {}}) && !models.find({9, nullptr, {}}) && models.find({2, &wall, {}}) && !models.find({1, &wall, {}}),
            "models by the number of their thing");
    require(!models.pictures, "no picture without models that have one");
    fake.files["assets/MODELS/00/wall-02.glb"] = file_of(with(R"({"POSITION": 0})", R"({"POSITION": 0, "_TEXTURE": 0})"));
    require(error_of<std::exception>([&] { road::load_models(host, "00", 3); }) != "no error", "needs the picture then");
    fake.files["assets/MODELS/00/textures.png"] = make_png(PNG_COLOR_TYPE_PALETTE, 8, 32, 16);
    const auto pictured = road::load_models(host, "00", 3);
    require(pictured.pictures && pictured.pictures->width == 32 && pictured.pictures->height == 16, "the picture of the things");
    for (const std::string part : {"body", "left", "right", "fan"}) {
        require(!road::load_models(host, "00", 0).near_car, "no car without all of its parts");
        fake.files["assets/MODELS/car/near-" + part + ".glb"] = file_of(shaded("shaded", nine));
    }
    require(road::load_models(host, "00", 0).near_car && !road::load_models(host, "00", 0).far_car, "a car for near ones only");
    fake.files["assets/MODELS/00/object-02.glb"] = {1, 2, 3};
    require(error_of<std::runtime_error>([&] { road::load_models(host, "00", 3); }) == "assets/MODELS/00/object-02.glb: a model ends too early", "the name of a damaged file");
}
}  // namespace

int main()
{
    check_good();
    check_shaded();
    check_bad();
    check_files();
}
