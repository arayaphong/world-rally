#include "model.h"
#include "json_reader.h"
#include <algorithm>
#include <array>
#include <bit>
#include <climits>
#include <cmath>
#include <cstddef>
#include <format>
#include <stdexcept>
#include <string>
#include <utility>

namespace road {
namespace {
constexpr unsigned most_walls = 100; // a course has 94

constexpr std::array<std::string_view, 4> face_names{"body", "hull", "paint", "along"}; // as in ModelFace
constexpr std::array<std::string_view, 5> line_names{"outline", "near end", "far end", "detail", "fine"}; // as in ModelLine

struct View { std::size_t start{}, size{}; };
struct Accessor { std::size_t view{}, count{}; };
struct Material { std::string_view name; MeshColor color{}; };
struct Primitive { std::size_t position{}, material{}; std::optional<std::size_t> texture; int mode{}; };

std::size_t size_in(wrf::JsonReader& json) { return static_cast<std::size_t>(json.integer(0, INT_MAX)); }

std::uint32_t word_at(std::span<const std::uint8_t> file, std::size_t at)
{
    if (at > file.size() || file.size() - at < 4) throw std::runtime_error("a model ends too early");
    return file[at] | file[at + 1] << 8 | file[at + 2] << 16 | std::uint32_t{file[at + 3]} << 24;
}

template <class T>
const T& at(const std::vector<T>& list, std::size_t index)
{
    if (index >= list.size()) throw std::runtime_error("a model names a part that it does not have");
    return list[index];
}

std::string_view text_of(std::span<const std::uint8_t> bytes) { return {reinterpret_cast<const char*>(bytes.data()), bytes.size()}; }

class ModelReader {
public:
    explicit ModelReader(std::span<const std::uint8_t> file)
    {
        constexpr std::uint32_t gltf = 0x46546c67, json_chunk = 0x4e4f534a, binary_chunk = 0x004e4942;
        if (word_at(file, 0) != gltf || word_at(file, 4) != 2 || word_at(file, 8) != file.size()) throw std::runtime_error("not a model in glTF 2.0");
        const std::uint32_t head = word_at(file, 12);
        if (word_at(file, 16) != json_chunk || head > file.size() - 20) throw std::runtime_error("a model without its description");
        const std::uint32_t size = word_at(file, 20 + std::size_t{head});
        if (word_at(file, 24 + std::size_t{head}) != binary_chunk || size > file.size() - 28 - head) throw std::runtime_error("a model without its points");
        data_ = file.subspan(28 + std::size_t{head}, size);
        read_description(text_of(file.subspan(20, head)));
    }

    Model model() const
    {
        Model model;
        for (const Primitive& part : primitives_) {
            const Material& material = at(materials_, part.material);
            auto points = points_of(part.position);
            constexpr int lines = 1, triangles = 4;
            if (points.size() % (part.mode == lines ? 2 : 3)) throw std::runtime_error("a model with half a line or triangle");
            if (part.mode == triangles) {
                const auto kind = std::ranges::find(face_names, material.name);
                if (kind == face_names.end()) throw std::runtime_error(std::format("a model with unknown triangles \"{}\"", material.name));
                model.triangles.push_back({static_cast<ModelFace>(kind - face_names.begin()), material.color, std::move(points), spots_of(part)});
                continue;
            }
            const auto kind = std::ranges::find(line_names, material.name);
            if (part.mode != lines || kind == line_names.end()) throw std::runtime_error(std::format("a model with unknown lines \"{}\"", material.name));
            model.lines.push_back({static_cast<ModelLine>(kind - line_names.begin()), material.color, std::move(points)});
        }
        std::ranges::stable_sort(model.lines, {}, &Model::Lines::kind);
        return model;
    }

private:
    void read_description(std::string_view text)
    {
        wrf::JsonReader json(text);
        json.object([&](std::string_view key) {
            if (key == "bufferViews") json.array([&] { read_view(json); });
            else if (key == "accessors") json.array([&] { read_accessor(json); });
            else if (key == "materials") json.array([&] { read_material(json); });
            else if (key == "meshes") json.array([&] { read_mesh(json); });
            else json.skip();
        });
        json.finish();
    }

    void read_view(wrf::JsonReader& json)
    {
        View view;
        json.object([&](std::string_view key) {
            if (key == "byteOffset") view.start = size_in(json);
            else if (key == "byteLength") view.size = size_in(json);
            else if (key == "buffer") json.integer(0, 0);
            else json.fail("a part of a view that this game does not read");
        });
        views_.push_back(view);
    }

    void read_accessor(wrf::JsonReader& json)
    {
        Accessor accessor;
        json.object([&](std::string_view key) {
            constexpr int floats = 5126;
            if (key == "bufferView") accessor.view = size_in(json);
            else if (key == "count") accessor.count = size_in(json);
            else if (key == "componentType") json.integer(floats, floats);
            else if (key == "type") {
                if (json.string() != "VEC3") json.fail("points need three numbers");
            } else if (key == "min" || key == "max") json.skip();
            else json.fail("a part of an accessor that this game does not read");
        });
        accessors_.push_back(accessor);
    }

    void read_material(wrf::JsonReader& json)
    {
        Material material;
        json.object([&](std::string_view key) {
            if (key == "name") material.name = json.string();
            else if (key == "pbrMetallicRoughness") json.object([&](std::string_view part) {
                if (part != "baseColorFactor") return json.skip();
                std::size_t channel = 0;
                json.array([&] {
                    // glTF counts light, and a screen shows about its root.
                    const double shade = std::pow(std::clamp(json.number(), 0., 1.), 1 / 2.2);
                    if (channel < material.color.size()) material.color[channel++] = static_cast<std::uint8_t>(std::lround(shade * 255));
                });
            });
            else json.skip();
        });
        materials_.push_back(material);
    }

    void read_mesh(wrf::JsonReader& json)
    {
        json.object([&](std::string_view key) {
            if (key != "primitives") return json.skip();
            json.array([&] {
                Primitive part;
                json.object([&](std::string_view name) {
                    if (name == "mode") part.mode = json.integer(0, 6);
                    else if (name == "material") part.material = size_in(json);
                    else if (name == "attributes") json.object([&](std::string_view attribute) {
                        if (attribute == "POSITION") part.position = size_in(json);
                        else if (attribute == "_TEXTURE") part.texture = size_in(json);
                        else json.fail("a model with more than points and pictures");
                    });
                    else json.fail("a part of a mesh that this game does not read");
                });
                primitives_.push_back(part);
            });
        });
    }

    std::vector<TextureSpot> spots_of(const Primitive& part) const
    {
        std::vector<TextureSpot> spots;
        if (!part.texture) return spots;
        for (const auto& [across, down, back] : points_of(*part.texture)) spots.push_back({across, down, -back});
        if (spots.size() != at(accessors_, part.position).count) throw std::runtime_error("a model with a picture on some of its points");
        return spots;
    }

    std::vector<StripPoint> points_of(std::size_t index) const
    {
        constexpr std::size_t point_size = 12;
        const Accessor& accessor = at(accessors_, index);
        const View& view = at(views_, accessor.view);
        if (view.start > data_.size() || view.size > data_.size() - view.start || accessor.count > view.size / point_size)
            throw std::runtime_error("a model with points outside its data");
        std::vector<StripPoint> points;
        points.reserve(accessor.count);
        for (std::size_t i = 0; i < accessor.count; ++i) {
            const auto axis = [&](std::size_t number) {
                const float value = std::bit_cast<float>(word_at(data_, view.start + i * point_size + number * 4));
                if (!std::isfinite(value)) throw std::runtime_error("a model with a point nowhere");
                return value;
            };
            points.push_back({axis(0), axis(1), -axis(2)}); // glTF counts the way ahead backwards
        }
        return points;
    }

    std::span<const std::uint8_t> data_;
    std::vector<View> views_;
    std::vector<Accessor> accessors_;
    std::vector<Material> materials_;
    std::vector<Primitive> primitives_;
};

std::optional<Model> load_model(const wrf::Host& host, const std::string& name)
{
    const auto path = "assets/MODELS/" + name + ".glb";
    const auto file = host.try_read(path);
    if (!file && file.error().missing()) return std::nullopt;
    if (!file) throw wrf::HostError(file.error().status, "cannot read " + path);
    try {
        return read_model(*file);
    } catch (const std::runtime_error& error) {
        throw std::runtime_error(path + ": " + error.what());
    }
}

std::vector<std::optional<Model>> load_kind(const wrf::Host& host, std::string_view level, std::string_view kind, unsigned count)
{
    std::vector<std::optional<Model>> models;
    models.reserve(count);
    for (unsigned number = 0; number < count; ++number) models.push_back(load_model(host, std::format("{}/{}-{:02}", level, kind, number)));
    return models;
}

std::optional<CarModel> load_car(const wrf::Host& host)
{
    auto body = load_model(host, "car/body"), parts = load_model(host, "car/parts");
    auto rear = load_model(host, "car/rear-wheel"), front = load_model(host, "car/front-wheel");
    auto driver = load_model(host, "car/driver");
    if (!body || !parts || !driver || !rear || !front) return std::nullopt;
    return CarModel{std::move(*body), std::move(*parts), std::move(*driver), std::move(*rear), std::move(*front)};
}
}  // namespace

Model read_model(std::span<const std::uint8_t> file) { return ModelReader(file).model(); }

const Model* Models::find(const StripThing& thing) const
{
    if (!thing.wall) return find_object(thing.id);
    return thing.id < walls.size() && walls[thing.id] ? &*walls[thing.id] : nullptr;
}

Models load_models(const wrf::Host& host, std::string_view level, unsigned object_count)
{
    Models models{load_kind(host, level, "object", object_count), load_kind(host, level, "wall", most_walls), load_car(host), {}};
    const auto pictured = [](const std::optional<Model>& model) {
        return model && std::ranges::any_of(model->triangles, [](const Model::Triangles& part) { return !part.spots.empty(); });
    };
    if (std::ranges::any_of(models.objects, pictured) || std::ranges::any_of(models.walls, pictured))
        models.pictures = wrf::load_image(host, std::format("assets/MODELS/{}/textures.png", level));
    return models;
}

}  // namespace road
