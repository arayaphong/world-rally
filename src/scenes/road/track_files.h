#pragma once
#include "host.h"
#include "road.h"
#include <cstddef>
#include <cstdint>
#include <span>
#include <string_view>
#include <vector>

namespace road {

struct CourseConfig;

// The files of a course. All functions here throw if a file is damaged.
TrackData load_track(const wrf::Host& host, const CourseConfig& config);

// How the car meets each object, from assets/OBJS/OBJSnn_contacts.txt. A line is one of
//     H id sprite_height sound
//     id kind param depth left top right bottom
// The second kind adds one box to the object. Lines that start with # are comments.
std::vector<ObjectDescriptor> parse_object_table(std::string_view text, std::size_t object_count);

// What stands beside the road, from LEVELnn.OBJ. A row of the road names the group that stands there.
struct Scenery {
    // One element for each group.
    std::vector<std::vector<Object>> objects;     // drawn in place
    std::vector<std::vector<Object>> props;       // move when a car hits them
    std::vector<std::vector<Obstacle>> obstacles; // stop a car
    std::vector<std::vector<DeckPoint>> decks;    // carry a car
    int obstacle_reach{}; // the farthest that an obstacle extends along the road
};
Scenery parse_scenery(std::span<const std::uint8_t> file, std::span<const ObjectDescriptor> table, std::span<const Wall> walls);

// The rows of the road, from LEVELnn.MAP.
std::vector<Segment> parse_rows(std::span<const std::uint8_t> file, std::size_t group_count);

}  // namespace road
