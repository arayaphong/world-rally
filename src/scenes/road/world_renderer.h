#pragma once
#include "host.h"
#include "image.h"
#include "world_view.h"
#include <memory>
#include <string_view>
#include <vector>

namespace road {

// What a renderer keeps in memory for the next race. Each one has its own type.
struct KeptModels {
    virtual ~KeptModels() = default;
};

// One way of drawing the world. It loads what it needs when a race starts, and learns nothing about the race but
// the view of each moment. The scene draws the instruments over its picture.
class WorldRenderer {
public:
    virtual ~WorldRenderer() = default;
    // Fill the whole target. A renderer that uses the graphics card leaves it see-through, see wrf_host_with_world.
    // The light is 1, or less while the picture turns black. Only the colors outside of the target need it, because
    // the scene darkens the palette.
    virtual void draw(wrf::Frame& target, const WorldView& view, float light = 1) = 0;
    // Whether the target holds the whole picture. Otherwise the same target can stand for different pictures.
    virtual bool fills_target() const { return true; }
    virtual std::shared_ptr<const KeptModels> kept() const { return nullptr; }
};

// A thing that stands on the course, see ViewThing. Its distance counts from the start line.
struct CourseThing {
    unsigned id{};
    const Wall* wall{}; // null for an object
    int lateral{}, drop{}, distance{};
};

// What a renderer has to know about a course to load its things.
struct CourseLook {
    std::string_view level; // a pair of digits in the names of its files
    unsigned object_count{}, texture_count{};
    int sky_height{};
    bool spray{}; // the player wants to see dust and water
    std::vector<ViewRow> rows;       // the whole course, for a renderer that lays it out once
    std::vector<CourseThing> things; // from the start line on
};

inline constexpr std::string_view default_world_renderer = "sprite";

// Make a renderer from its name, which may go on with one of its styles, as in "3d/wireframe". Kept is what the
// renderer of an earlier race has kept, or null. Throws if there is no such renderer or style, or a file is damaged.
std::unique_ptr<WorldRenderer> make_world_renderer(std::string_view choice, const wrf::Host& host, const CourseLook& course,
                                                   std::shared_ptr<const KeptModels> kept);

}  // namespace road
