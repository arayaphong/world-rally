// Compares the boxes of the 3D renderer with the places where the sprites draw the same things, for world_flight.cpp.
#pragma once
#include "3d/course_strip.h"
#include "3d/strip_camera.h"
#include "3d/strip_parts.h"
#include "3d/strip_style.h"
#include "module_abi.h"
#include "road_edges.h"
#include "sprites/road_projection.h"
#include "sprites/sprite_assets.h"
#include <algorithm>
#include <array>
#include <cmath>
#include <cstring>
#include <format>
#include <functional>
#include <map>
#include <numeric>
#include <optional>
#include <span>
#include <string>
#include <vector>

struct Box { double left{}, right{}, top{}, bottom{}; };

// The lines of the shape of a thing that lie where its picture is: for a box the four around its near end.
using Ring = std::vector<wrf_world_line>;

// The lines of a mesh, or the borders of its triangles if its style has none.
inline Ring lines_of(std::span<const wrf_world_line> lines, std::span<const wrf_world_vertex> triangles)
{
    if (!lines.empty()) return {lines.begin(), lines.end()};
    Ring borders;
    const auto point = [](const wrf_world_vertex& corner) {
        wrf_world_point result;
        std::ranges::copy(corner.place, result.place);
        std::ranges::copy(corner.color, result.color);
        return result;
    };
    for (std::size_t i = 0; i < triangles.size(); i += 3)
        for (std::size_t j = 0; j < 3; ++j) borders.push_back({point(triangles[i + j]), point(triangles[i + (j + 1) % 3]), 0, 0});
    return borders;
}
// The sprites round their middle and their size to whole pixels, and the size changes in steps of four.
struct Errors {
    explicit Errors(std::string named, double near_enough = enough_within) : name(std::move(named)), enough(near_enough) {}

    std::string name;
    double enough;
    static constexpr double allowed_worst = 3;
    std::size_t measured{}, shown{}, near{};
    double sum{}, worst{};
    std::string worst_place;

    void add(double error, const std::string& place)
    {
        ++measured;
        sum += error;
        near += error <= allowed;
        if (error > worst) { worst = error; worst_place = place; }
    }
    void report() const
    {
        std::printf("  %s: %zu in sight, %zu places measured, mean %.2f pixels, %.2f%% within %.0f, worst %.2f %s\n", name.c_str(), shown,
                    measured, measured ? sum / double(measured) : 0, measured ? 100. * double(near) / double(measured) : 100, allowed, worst, worst_place.c_str());
    }
    void check() const
    {
        require(double(near) >= enough * double(measured) && worst <= allowed_worst, name + " stand elsewhere");
    }
};

// A thing with its ring, and where the sprites have it.
struct Expected {
    Ring ring;
    Box box;              // in the world before it moves up
    // The size of a picture changes in steps, but its middle does not. The rear wheels of a car are lower than its
    // picture is high, so only their middle to the side and their lower end count.
    enum { whole, middle, wheels } by{};
    Errors* errors{};
    std::string name;
};

// Draws rings alone, so that nothing hides them. Those that could touch each other take turns.
class RingCheck {
public:
    // Draws these lines and nothing else, and returns the picture from the lowest row on.
    using Draw = std::function<std::vector<std::uint8_t>(const std::vector<wrf_world_line>&)>;

    static void run(std::vector<Expected> things, const Draw& draw, double up)
    {
        while (!things.empty()) {
            std::vector<Expected> now, later;
            for (Expected& thing : things) {
                const bool free = now.size() < 250 && std::ranges::none_of(now, [&](const Expected& other) {
                    const double rim = around(thing.box) + around(other.box);
                    return thing.box.left < other.box.right + rim && thing.box.right > other.box.left - rim &&
                           thing.box.top < other.box.bottom + rim && thing.box.bottom > other.box.top - rim;
                });
                (free ? now : later).push_back(std::move(thing));
            }
            check(now, draw, up);
            things = std::move(later);
        }
    }

private:
    // A ring closer than the depth 64 is larger than its sprite, which ROAD stops enlarging there.
    static double around(const Box& box) { return 4 + .2 * std::max(box.right - box.left, box.bottom - box.top); }

    static void check(const std::vector<Expected>& things, const Draw& draw, double up)
    {
        std::vector<wrf_world_line> lines;
        for (std::size_t i = 0; i < things.size(); ++i)
            for (wrf_world_line line : things[i].ring) {
                for (auto* end : {&line.from, &line.to}) {
                    end->color[0] = static_cast<std::uint8_t>(i + 1);
                    end->color[1] = 255;
                    end->color[2] = 0;
                }
                line.width = .1f; // one pixel
                line.reach = 0;
                lines.push_back(line);
            }
        const auto pixels = draw(lines);
        std::vector<std::optional<Box>> found(things.size());
        for (int y = 0; y < road::height; ++y)
            for (int x = 0; x < road::width; ++x) {
                const auto* p = &pixels[static_cast<std::size_t>((road::height - 1 - y) * road::width + x) * 4];
                if (p[1] != 255 || p[2] || !p[0] || p[0] > things.size()) continue;
                auto& box = found[p[0] - 1u];
                const double row = y + up;
                if (!box) box = Box{x + .5, x + .5, row + .5, row + .5};
                box->left = std::min(box->left, x + .5);
                box->right = std::max(box->right, x + .5);
                box->top = std::min(box->top, row + .5);
                box->bottom = std::max(box->bottom, row + .5);
            }
        for (std::size_t i = 0; i < things.size(); ++i) {
            const auto& [ring, box, by, errors, name] = things[i];
            constexpr double rim = 3;
            const bool whole_x = box.left > rim && box.right < road::width - rim;
            const bool whole_y = box.top > up + rim && box.bottom < up + road::height - rim;
            const bool in_sight = std::min(box.right, double(road::width)) - std::max(box.left, 0.) > rim &&
                                  std::min(box.bottom, up + road::height) - std::max(box.top, up) > rim;
            if (!(whole_x && whole_y)) {
                // Only its edges show, and a large thing can have all of them outside.
                if (by == Expected::wheels) continue; // they can be below the picture while the car still shows
                if (in_sight && (whole_x || whole_y)) {
                    require(found[i].has_value(), name + " is missing");
                    ++errors->shown;
                }
                continue;
            }
            if (!found[i] && !in_sight) continue; // too small for a pixel
require(found[i].has_value(), std::format("{} is missing from {:.1f},{:.1f} to {:.1f},{:.1f}", name, box.left, box.top, box.right, box.bottom));
            ++errors->shown;
            const Box& at = *found[i];
            // ROAD stops enlarging a picture at the depth 64, so that the ring can reach the border before the sprite does.
            constexpr double close = 16;
            const bool near_border = box.left < close || box.right > road::width - close || box.top < up + close || box.bottom > up + road::height - close;
            if (near_border && (at.left < 1 || at.right > road::width - 1 || at.top < up + 1 || at.bottom > up + road::height - 1)) continue;
            const double error = by == Expected::wheels
                ? std::hypot((at.left + at.right - box.left - box.right) / 2, at.bottom - box.bottom)
                : by == Expected::middle ? std::hypot((at.left + at.right - box.left - box.right) / 2, (at.top + at.bottom - box.top - box.bottom) / 2)
                : std::max({std::abs(at.left - box.left), std::abs(at.right - box.right), std::abs(at.top - box.top), std::abs(at.bottom - box.bottom)});
            errors->add(error, name);
        }
    }
};

// The pictures are measured without their shadows, which are the last part of a model.
inline road::Shapes without_shadows(road::Shapes shapes)
{
    for (auto& model : shapes.models.objects)
        if (model) std::erase_if(model->triangles, [](const auto& part) { return part.kind == road::ModelFace::shadow; });
    return shapes;
}

// All rings that stand on the course, in the order of the way.
class StandingThings {
public:
    // Checks that the mesh for the card has each thing once, and in the order of the way.
    StandingThings(const road::StripStyle& style, const road::CourseStrip& strip, const road::Shapes& shapes, std::span<const wrf_world_line> lines, std::vector<road::ScaledSprite> pictures)
        : pictures_(std::move(pictures))
    {
        const std::ptrdiff_t ground = style.paints() ? 100000 : 200; // lines of the rows before the next thing
        for (const auto& thing : strip.things) things_.push_back({&thing, {}});
        if (style.paints()) std::ranges::reverse(things_); // as StripStyle::course draws them
        std::ranges::stable_sort(things_, {}, [](const Standing& s) { return s.thing->place.distance; });
        const road::Shapes bodies = without_shadows(shapes);
        auto next = lines.begin();
        for (Standing& standing : things_) {
            const auto& thing = *standing.thing;
            const road::Model* model = shapes.models.find(thing);
            modeled_ += model != nullptr;
            // Without the ends that the mesh leaves out between two pieces of a row.
            const auto lines_with = [&](road::Joints joints, const road::Shapes& shapes) {
                road::Mesh mesh;
                style.add_thing(mesh, strip, thing, joints, shapes);
                return lines_of(mesh.lines, mesh.triangles);
            };
            bool found = false;
            for (const road::Joints joints : {road::Joints{}, {true, false}, {false, true}, {true, true}}) {
                const auto own = lines_with(joints, shapes);
                // The ground of the next rows can come first.
                const auto at = std::search(next, next + std::min(std::ptrdiff_t(own.size()) + ground, lines.end() - next), own.begin(), own.end(), same_line);
                if (own.empty() || at == next + std::min(std::ptrdiff_t(own.size()) + ground, lines.end() - next)) continue;
                next = at + std::ptrdiff_t(own.size());
                found = true;
                break;
            }
            require(found, "each thing is drawn once");
            auto all = lines_with({}, bodies);
            std::size_t shape = 4;
            if (style.paints()) shape = all.size();
            else if (model && !model->lines.empty()) {
                shape = 0;
                for (const auto& part : model->lines) if (part.kind < road::ModelLine::detail) shape += part.ends.size() / 2;
            }
            for (std::size_t i = 0; i < shape; ++i)
                if (thing.wall ? !style.paints() || in_wall(strip, thing, all[i]) : (all[i].from.place[2] == thing.place.distance && all[i].to.place[2] == thing.place.distance)) standing.ring.push_back(all[i]);
            require(!standing.ring.empty(), "a thing has a shape");
        }
    }

    std::size_t count() const { return things_.size(); }
    std::size_t modeled() const { return modeled_; }
    const std::vector<road::ScaledSprite>& pictures() const { return pictures_; }

    std::vector<Expected> in(const road::WorldView& view, Errors& objects, Errors& walls) const
    {
        const road::Projection sprites(view);
        const road::StripCamera camera(view);
        std::vector<Expected> all;
        // What the card has in sight must be what the sprites show, once each.
        std::vector<const Standing*> left;
        const auto distance = [](const Standing& s) { return s.thing->place.distance; };
        for (auto at = std::ranges::lower_bound(things_, camera.distance_of(1), {}, distance);
             at != things_.end() && camera.depth_of(distance(*at)) < road::view_distance; ++at) left.push_back(&*at);
        require(left.size() == view.scenery.size(), "as many things in sight as in the sprites");
        for (const road::ViewThing& thing : view.scenery) {
            const auto same = std::ranges::find_if(left, [&](const Standing* s) {
                return s && s->thing->id == thing.id && s->thing->wall == thing.wall && s->thing->place.lateral == float(thing.lateral) &&
                       camera.depth_of(s->thing->place.distance) == float(thing.depth) &&
                       std::abs(s->thing->place.height - (view.elevation_at(thing.depth) - thing.drop)) < .01;
            });
            require(same != left.end(), "the same thing");
            const Ring& ring = (*same)->ring;
            *same = nullptr;
            const std::string name = (thing.wall ? "wall " : "object ") + std::to_string(thing.id) + " at the depth " + std::to_string(thing.depth) +
                                     " after " + std::to_string(view.first_row * road::section + view.passed);
            if (thing.wall) {
                Box box{1e9, -1e9, 1e9, -1e9};
                bool outside = false;
                for (const road::Vertex& corner : thing.wall->v) {
                    // ROAD keeps no road that is nearer, and the card none that is further away.
                    if (thing.depth + corner.z < road::section || thing.depth + corner.z > road::StripCamera::farthest) { outside = true; break; }
                    const auto p = sprites.beside_road(thing.lateral + corner.x, thing.drop + corner.y, thing.depth + corner.z);
                    box = {std::min(box.left, p.x + 0.), std::max(box.right, p.x + 0.), std::min(box.top, p.y + 0.), std::max(box.bottom, p.y + 0.)};
                }
                if (!outside) all.push_back({ring, box, Expected::whole, &walls, name});
            } else if (thing.depth >= road::nearest_object) {
                all.push_back({ring, box_of(sprites, thing), Expected::middle, &objects, name});
            }
        }
        return all;
    }

    // Where the sprites put the part of a picture that is not see-through.
    Box box_of(const road::Projection& sprites, const road::ViewThing& thing) const
    {
        const auto& picture = pictures_[thing.id];
        const auto size = picture.size_at(thing.depth);
        const auto center = sprites.beside_road(thing.lateral, thing.drop + 5, thing.depth);
        return opaque_part(picture.view(), center.x - size.width / 2, center.y - size.height / 2, size.width, size.height);
    }

    static Box opaque_part(wrf::PixelView picture, int x, int y, int width, int height)
    {
        const int columns = wrf::width_of(picture), rows = wrf::height_of(picture);
        int left = columns, right = 0, top = rows, bottom = 0;
        for (int row = 0; row < rows; ++row)
            for (int column = 0; column < columns; ++column)
                if (picture[row, column]) {
                    left = std::min(left, column), right = std::max(right, column + 1);
                    top = std::min(top, row), bottom = std::max(bottom, row + 1);
                }
        return {x + left * double(width) / columns, x + right * double(width) / columns,
                y + top * double(height) / rows, y + bottom * double(height) / rows};
    }

private:
    static bool same_line(const wrf_world_line& a, const wrf_world_line& b) { return !std::memcmp(&a, &b, sizeof a); }

    // What stands out from a wall would make its outline larger.
    static bool in_wall(const road::CourseStrip& strip, const road::StripThing& thing, const wrf_world_line& line)
    {
        const auto corners = road::wall_corners(strip, thing);
        const auto flat = [&](auto part, int axis) {
            return std::ranges::all_of(corners, [&](const auto& corner) { return corner.*part == corners[0].*part; }) &&
                   (std::abs(line.from.place[axis] - corners[0].*part) > .01 || std::abs(line.to.place[axis] - corners[0].*part) > .01);
        };
        return !flat(&road::StripPoint::lateral, 0) && !flat(&road::StripPoint::distance, 2);
    }

    struct Standing { const road::StripThing* thing; Ring ring; };
    std::size_t modeled_{};
    std::vector<Standing> things_;
    std::vector<road::ScaledSprite> pictures_;
};
