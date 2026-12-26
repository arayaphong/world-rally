#include "road_canvas.h"
#include <algorithm>

namespace road {
namespace {
constexpr int fixed = 65536;

// A number that changes evenly along a line of the screen.
struct Edge {
    int start{};
    std::int64_t step{};

    Edge(int from, int to, int length) : start(from), step(std::int64_t{to - from} * fixed / length) {}
    int at(int distance) const { return start + static_cast<int>(step * distance >> 16); }
};

// ROAD +0x34a9c copies and skips pixels in turns. Cars and the objects beside the road use this.
void sample_in_runs(std::vector<int>& samples, int source, int target)
{
    samples.clear();
    samples.reserve(target);
    if (source == target || target == source / 2) {
        const int stride = source == target ? 1 : 2;
        for (int i = 0; i < target; ++i) samples.push_back(i * stride);
        return;
    }
    // Below half the size it skips a run and copies one pixel, above it copies a run and skips one.
    const bool copies_runs = target >= source / 2;
    std::int64_t spacing = (std::int64_t{source} << 16) / target - fixed;
    if (copies_runs) spacing = (std::int64_t{1} << 32) / spacing;
    std::int64_t fraction = spacing / 2;
    int position = 0;
    while (static_cast<int>(samples.size()) < target) {
        const int run = static_cast<int>(fraction >> 16);
        fraction = (fraction & 0xffff) + spacing;
        if (!run && !position) continue;
        if (copies_runs) {
            const int count = std::min(run, target - static_cast<int>(samples.size()));
            for (int i = 0; i < count; ++i) samples.push_back(std::min(position + i, source - 1));
        } else {
            samples.push_back(std::min(position + run, source - 1));
        }
        position += run + 1;
    }
}

// The drivers have a scaler of their own (+0x48098, +0x47314).
void sample_in_steps(std::vector<int>& samples, int source, int target)
{
    samples.resize(target);
    const int step = (source << 16) / target;
    for (int i = 0; i < target; ++i) samples[i] = ((step & 0xffff) / 2 + i * step) >> 16;
}
}  // namespace

void Canvas::draw(wrf::PixelView picture, const Placement& place, Paint paint, Scaling scaling)
{
    const int left = place.x - place.width / 2, top = place.y - place.height / 2;
    const int x0 = std::max(0, left), x1 = std::min(width, left + place.width);
    const int y0 = std::max(0, top), y1 = std::min(place.clip, top + place.height);
    if (x0 >= x1 || y0 >= y1) return;
    const int picture_width = wrf::width_of(picture);
    const auto sample = scaling == Scaling::runs ? sample_in_runs : sample_in_steps;
    sample(columns_, picture_width, place.width);
    sample(rows_, wrf::height_of(picture), place.height);

    const std::span source(picture.data_handle(), picture.size());
    const auto draw_as = [&](auto color_of) {
        for (int y = y0; y < y1; ++y) {
            const int row = rows_[y - top] * picture_width;
            for (int x = x0; x < x1; ++x) {
                const int at = row + columns_[x - left];
                if (source[at]) dot(y * width + x, static_cast<std::uint8_t>(color_of(at)), place.depth);
            }
        }
    };
    switch (paint) {
    case Paint::normal: return draw_as([&](int at) { return source[at]; });
    // +0x43990 subtracts 0x20202020 from four pixels at once, so a dark pixel borrows from the next one.
    case Paint::second: return draw_as([&](int at) { return source[at] - 32 - (at % 4 != 0 && source[at - 1] < 32); });
    case Paint::flash: return draw_as([](int) { return 127; });
    }
}

// The texture of a side wall fills whole columns from the bottom to the top (+0x26d48). ROAD turns these
// textures by 90 degrees when it loads them (+0x28ea3), the files here have them upright.
void Canvas::draw_side_wall(const ScreenWall& wall, int depth, int clip)
{
    const auto& [top_left, top_right, bottom_right, bottom_left] = wall.corners;
    const int left = top_left.x, columns = top_right.x - left;
    if (columns <= 0) return;
    const Edge top_edge(top_left.y, top_right.y, columns), bottom_edge(bottom_left.y, bottom_right.y, columns);
    const Sprite* texture = wall.texture;
    const int column_step = texture ? (texture->width << 16) / columns : 0;
    for (int x = std::max(0, left); x < std::min(width, left + columns); ++x) {
        const int top = top_edge.at(x - left), bottom = bottom_edge.at(x - left);
        const int first = std::min(bottom, clip), last = std::max(-1, top);
        if (first <= last) continue;
        if (texture) {
            const auto column = std::span(texture->pixels).subspan((x - left) * column_step >> 16);
            const int row_step = (texture->height << 16) / (bottom - top);
            for (int y = first; y > last; --y) {
                const int row = texture->height - 1 - ((bottom - y) * row_step >> 16);
                dot(y * width + x, column[row * texture->width], depth);
            }
        } else {
            for (int y = first; y > last; --y) dot(y * width + x, wall.color, depth);
        }
    }
}

void Canvas::draw_front_wall(const ScreenWall& wall, int depth, int clip)
{
    const auto& [top_left, top_right, bottom_right, bottom_left] = wall.corners;
    const int top = top_left.y, rows = bottom_left.y - top;
    if (rows <= 0) return;
    const Edge left_edge(top_left.x, bottom_left.x, rows), right_edge(top_right.x, bottom_right.x, rows);
    const Sprite* texture = wall.texture;
    const int row_step = texture ? (texture->height << 16) / rows : 0;
    for (int y = std::max(0, top); y < std::min(clip, top + rows); ++y) {
        const int left = left_edge.at(y - top), right = right_edge.at(y - top);
        const int first = std::max(0, left), last = std::min(width, right);
        if (first >= last) continue;
        if (texture) {
            const auto row = wrf::row_of(texture->view(), (y - top) * row_step >> 16, 0, texture->width);
            const int column_step = (texture->width << 16) / (right - left);
            for (int x = first; x < last; ++x) dot(y * width + x, row[(x - left) * column_step >> 16], depth);
        } else {
            for (int x = first; x < last; ++x) dot(y * width + x, wall.color, depth);
        }
    }
}

}  // namespace road
