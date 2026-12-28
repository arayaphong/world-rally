#include "course_strip.h"
#include "../road_math.h"
#include <stdexcept>

namespace road {

CourseStrip::CourseStrip(const CourseLook& course) : row_count(static_cast<int>(course.rows.size()))
{
    if (!row_count) throw std::runtime_error("the course has no rows");
    // One more height ends the last row.
    for (int row = -rows_before; row <= row_count + rows_after; ++row) {
        const ViewRow& original = course.rows[static_cast<std::size_t>(wrap(row, row_count))];
        elevation.push_back(static_cast<float>(original.elevation));
        if (row < row_count + rows_after) surface.push_back(original.surface);
    }

    const int length = row_count * section;
    const auto add = [&](const CourseThing& thing, int distance) {
        const int row = wrap(floor_to_int(distance / double(section)), row_count);
        const int next = wrap(row + 1, row_count);
        const int way = wrap(distance, section);
        const double ground = (course.rows[static_cast<std::size_t>(row)].elevation * (section - way) +
                               course.rows[static_cast<std::size_t>(next)].elevation * way) / double(section);
        things.push_back({thing.id, thing.wall,
                          {static_cast<float>(thing.lateral), static_cast<float>(ground - thing.drop), static_cast<float>(distance)}});
    };
    // A course shorter than the view repeats more than once.
    for (const CourseThing& thing : course.things)
        for (int distance = thing.distance - (thing.distance + rows_before * section) / length * length;
             distance < length + rows_after * section; distance += length)
            if (distance >= -rows_before * section) add(thing, distance);
}

}  // namespace road
