#include "thing_sizes.h"
#include "image.h"
#include <algorithm>
#include <format>

namespace road {
namespace {
constexpr int straight_ahead = 13; // the pose of a car on level ground

ThingSize size_of(const wrf::Image& picture)
{
    int left = picture.width, right = 0, top = picture.height, bottom = 0;
    for (int y = 0; y < picture.height; ++y)
        for (int x = 0; x < picture.width; ++x)
            if (picture.view()[y, x]) {
                left = std::min(left, x);
                right = std::max(right, x + 1);
                top = std::min(top, y);
                bottom = y + 1;
            }
    if (right <= left) return {};
    const auto x = static_cast<float>(picture.width) / 2, y = static_cast<float>(picture.height) / 2;
    return {static_cast<float>(left) - x, static_cast<float>(right) - x, static_cast<float>(top) - y, static_cast<float>(bottom) - y};
}
}  // namespace

ThingSizes load_sizes(const wrf::Host& host, std::string_view level, unsigned object_count)
{
    ThingSizes sizes;
    sizes.objects.reserve(object_count);
    for (unsigned id = 0; id < object_count; ++id)
        sizes.objects.push_back(size_of(wrf::load_image(host, std::format("assets/OBJS/OBJS{}/{:02}.png", level, id))));
    sizes.car = size_of(wrf::load_image(host, std::format("assets/DATA/CARS/base/{:02}.png", straight_ahead)));
    return sizes;
}

}  // namespace road
