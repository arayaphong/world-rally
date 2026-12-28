#pragma once
#include "image.h"
#include "sprite_assets.h"
#include <array>
#include <cstddef>
#include <cstdint>
#include <span>
#include <vector>

namespace road {

// A picture on the screen, around its center.
struct Placement {
    int x{}, y{}, width{}, height{};
    int clip{}; // Hills or water hide this row and the ones below.
    int depth{};
};

enum class Paint {
    normal,
    second, // the other color of the same car
    flash   // one bright color
};

// ROAD has two ways to choose the pixels of a picture that is drawn smaller.
enum class Scaling { runs, steps };

// A wall as the camera sees it: its corners in the order of road_walls.inc.
struct ScreenWall {
    std::array<Point, 4> corners;
    const Sprite* texture{}; // null for a wall of one color
    std::uint8_t color{};
};

// Draws the world into a frame. What is further away than the pixels that are already there stays hidden.
class Canvas {
public:
    // The frame must live longer than the canvas.
    explicit Canvas(wrf::Frame& frame) : frame_(frame), pixels_(frame.pixels()) { forget_depths(); }

    wrf::MutablePixelView view() { return frame_.view(); }
    // Whatever comes next covers what is there now.
    void forget_depths() { depths_.fill(nothing); }

    void draw(wrf::PixelView picture, const Placement& place, Paint paint = Paint::normal, Scaling scaling = Scaling::runs);
    // The left and right edges of a side wall are upright on the screen. Those of other walls may lean, but their
    // top and bottom edges are level.
    void draw_side_wall(const ScreenWall& wall, int depth, int clip);
    void draw_front_wall(const ScreenWall& wall, int depth, int clip);

private:
    static constexpr std::uint16_t nothing = 0xffff;

    // The place of a pixel in the frame. Finding it in two dimensions for each pixel takes much longer.
    void dot(std::size_t at, std::uint8_t color, int depth)
    {
        if (depth > depths_[at]) return;
        depths_[at] = static_cast<std::uint16_t>(depth);
        pixels_[at] = color;
    }

    wrf::Frame& frame_;
    std::span<std::uint8_t> pixels_;
    std::array<std::uint16_t, std::size_t{width} * height> depths_;
    std::vector<int> columns_, rows_; // of the picture that is being drawn
};

}  // namespace road
