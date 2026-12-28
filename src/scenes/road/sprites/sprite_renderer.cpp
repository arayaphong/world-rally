#include "sprite_renderer.h"
#include "../road_math.h"
#include "road_canvas.h"
#include "road_ground.h"
#include "road_sky.h"
#include "road_view.h"
#include "sprite_assets.h"
#include <algorithm>
#include <cmath>
#include <stdexcept>
#include <string_view>
#include <utility>

namespace road {
namespace {
#include "road_spray_offsets.inc"

// Things nearer than these are beside or behind the camera.
constexpr int nearest_object = 54, nearest_car = 48;

// The middle of a car in its picture, and the seat of the driver from there (+0x5283c and +0x528a8).
struct CarAnchor { int x, y, driver_x, driver_y; };
constexpr std::array<CarAnchor, CommonSprites::poses> anchors{{
    {3, 2, -5, 0}, {6, 1, -5, 0}, {7, 0, -4, 1}, {5, 0, -3, 1}, {0, 0, 0, 1},
    {-4, 0, 2, 1}, {-7, 0, 3, 1}, {-5, 1, 5, 0}, {-3, 2, 4, 0},
    {3, 2, -3, -2}, {6, 1, -6, 0}, {7, 0, -6, 0}, {5, 0, -3, 0}, {0, 0, 0, 0},
    {-4, 0, 3, 0}, {-7, 0, 5, 0}, {-5, 1, 5, 0}, {-3, 2, 2, -2},
    {4, 2, -2, -2}, {7, 1, -6, 0}, {6, 0, -6, 0}, {5, 0, -4, 0}, {0, 0, 0, 0},
    {-4, 0, 3, 0}, {-6, 0, 6, 0}, {-6, 1, 5, 0}, {-4, 2, 2, -2},
}};

// The small font holds the names of the drivers as five characters each.
constexpr std::array<std::string_view, cars> driver_labels{
    "ABCDE", "UVWXY", "Z_&@#", "~\1\2\3\4", "^{}*=", "PQRST", "FGHIJ", "KLMNO"};

// Turns places on the course into places on the screen.
class Projection {
public:
    explicit Projection(const WorldView& view) : view_(view), camera_(view.camera), road_(view) {}

    const RoadGeometry& road() const { return road_; }
    int clip_y(int depth) const { return road_.clip_y(depth); }

    // A point beside the road, with its height below the road.
    Point beside_road(int lateral, int drop, int depth) const
    {
        const int road = floor_to_int(-view_.elevation_at(depth));
        const std::int64_t y = (drop + camera_.y + road) * 64 + (std::int64_t{depth - section} * camera_.slope >> 10);
        return {160 + (lateral + camera_.x + view_.bend_at(depth)) * 64 / depth, 100 + static_cast<int>(y / depth)};
    }

    // The column of something on the road, and the row of a car whose height is measured down from the camera.
    int car_x(int lateral, int depth) const { return lateral + camera_.x + view_.bend_at(depth + 16); }
    static int column(int x, int depth) { return 160 + x * 64 / depth; }
    int car_row(int drop, int depth) const
    {
        const int tilt = static_cast<int>(std::int64_t{depth - section} * (camera_.slope + 0xe00) >> 10);
        return 99 + (drop * 64 + tilt) / depth;
    }
    int car_drop(std::int32_t height) const { return camera_.y - (height >> 16) - 27; }

private:
    const WorldView& view_;
    const ViewCamera& camera_;
    RoadGeometry road_;
};

// How a car stands: three slopes of nine directions each, seen from the camera.
struct CarPose {
    int slope{};     // 0, 9 or 18
    int direction{}; // from 0 to 8, where 4 looks straight ahead
    int steered{};   // the same before the place on the road turns it

    int picture() const { return slope + direction; }
};

CarPose pose_of(const ViewCar& car, int car_x, int camera_slope)
{
    const int tilt = car.rise * 1024 - camera_slope;
    // +0x51988 compares the steering with its limit, and +0x52260 turns the car by the angle to the camera.
    const int steering = static_cast<int>(std::abs(car.steering) * 65536);
    const int amount = steering >= 0x3552 ? 3 : steering >= 0xaaa ? 2 : steering >= 0x2aa ? 1 : 0;
    const int turn = 4 + (car.steering < 0 ? -amount : amount);
    return {.slope = tilt <= -0xa000 ? 0 : tilt >= 0xa000 ? 18 : 9,
            .direction = std::clamp(turn - car_x / (160 * car.depth / 48 / 5), 0, 8),
            .steered = turn};
}

class WorldPainter {
public:
    WorldPainter(wrf::Frame& target, const WorldView& view, const CourseSprites& sprites)
        : view_(view), sprites_(sprites), common_(*sprites.kept->common), projection_(view), canvas_(target)
    {}

    void draw()
    {
        draw_sky(canvas_.view(), sprites_.sky.view(), sprites_.skyline.view(), view_.camera);
        draw_scenery(true);
        draw_ground(canvas_.view(), projection_.road(), sprites_.ground.view(), !view_.plain_ground);
        canvas_.forget_depths();
        draw_scenery(false);
        for (const ViewThing& object : view_.moving) draw_moving_object(object);
        for (const ViewCar& car : view_.cars) draw_car(car);
        for (const ViewImpact& impact : view_.impacts) draw_impact(impact);
    }

private:
    void draw_scenery(bool below_ground);
    void draw_wall(const ViewThing& thing, int clip);
    void draw_picture(const ViewThing& thing, int clip);
    void draw_moving_object(const ViewThing& object);
    void draw_car(const ViewCar& car);
    void draw_label(const ViewCar& car, int x, int y);
    void draw_spray(const ViewCar& car, const CarPose& pose, int car_x, int bottom);
    void draw_impact(const ViewImpact& impact);

    const WorldView& view_;
    const CourseSprites& sprites_;
    const CommonSprites& common_;
    Projection projection_;
    Canvas canvas_;
};

// What lies below the ground is drawn first, and hills do not hide it.
void WorldPainter::draw_scenery(bool below_ground)
{
    for (const ViewThing& thing : view_.scenery) {
        if ((below_ground ? thing.drop < 0 : thing.drop > 0) || thing.depth < nearest_object) continue;
        const int clip = below_ground ? height - 1 : projection_.clip_y(thing.depth);
        if (thing.wall) draw_wall(thing, clip);
        else draw_picture(thing, clip);
    }
}

void WorldPainter::draw_wall(const ViewThing& thing, int clip)
{
    const Wall& wall = *thing.wall;
    const int depth = thing.depth;
    ScreenWall shown{.corners = {}, .texture = wall.texture >= 0 ? &sprites_.textures[wall.texture] : nullptr,
                     .color = static_cast<std::uint8_t>(wall.color)};
    for (std::size_t i = 0; i < shown.corners.size(); ++i) {
        const Vertex& corner = wall.v[i];
        if (depth + corner.z <= 0) return;
        shown.corners[i] = projection_.beside_road(thing.lateral + corner.x, thing.drop + corner.y, depth + corner.z);
    }
    if (clip <= 0) return;
    if (wall.mode == 2) canvas_.draw_side_wall(shown, depth, clip);
    else canvas_.draw_front_wall(shown, depth, clip);
}

void WorldPainter::draw_picture(const ViewThing& thing, int clip)
{
    const ScaledSprite& picture = sprites_.objects[thing.id];
    const Point center = projection_.beside_road(thing.lateral, thing.drop + 5, thing.depth);
    const Size size = picture.size_at(thing.depth);
    canvas_.draw(picture.view(), {center.x, center.y, size.width, size.height, clip, thing.depth});
}

void WorldPainter::draw_moving_object(const ViewThing& object)
{
    if (object.id < sprites_.objects.size() && object.depth >= nearest_object)
        draw_picture(object, projection_.clip_y(object.depth));
}

void WorldPainter::draw_car(const ViewCar& car)
{
    const int depth = car.depth;
    if (depth < nearest_car) return;

    const int car_x = car.player ? car.lateral + view_.camera.x : projection_.car_x(car.lateral, depth);
    const CarPose pose = pose_of(car, car_x, view_.camera.slope);
    // Only the height of the anchor belongs to the steering without the angle to the camera (+0x5215b, +0x52307).
    const CarAnchor& anchor = anchors[pose.picture()];
    const CarAnchor& upright = anchors[pose.slope + pose.steered];
    const int body_x = car_x + anchor.x;
    int drop = projection_.car_drop(car.height) + upright.y;
    if (!car.second_color && pose.slope == 0) drop += 4;

    const int size_depth = depth - 8;
    const auto scaled = [size_depth](int size) { return std::clamp(size * 64 / size_depth, 1, size); };
    const auto& bodies = depth <= 100   ? common_.body_with_engine[2 * car.wheel_phase + view_.engine_phase]
                         : depth <= 300 ? common_.body_with_tyres[car.wheel_phase]
                                        : common_.body;
    const Sprite& body = bodies[pose.picture()];
    const Sprite& driver = common_.driver[car.driver][pose.picture()];

    const int dry_y = projection_.car_row(drop, depth) + std::min(4, (256 * 65536 / size_depth + 32768) >> 16);
    const int sunk = car.water * 64 / depth;
    const int body_height = scaled(body.height);
    int clip = projection_.clip_y(size_depth);
    if (sunk) clip = std::min(clip, dry_y + (body_height + 1) / 2); // the water reaches to where the tyres would stand
    const Paint driver_paint = car.flashes ? Paint::flash : Paint::normal;
    const Paint body_paint = !car.flashes && car.second_color ? Paint::second : driver_paint;
    canvas_.draw(body.view(), {Projection::column(body_x, depth), dry_y + sunk, scaled(body.width), body_height, clip, depth},
                 body_paint);

    const int head_x = Projection::column(body_x + anchor.driver_x, depth);
    const int head_y = projection_.car_row(drop + upright.driver_y, depth) + std::max(-24, -24 * 64 / size_depth);
    if (car.named) draw_label(car, head_x, head_y);
    canvas_.draw(driver.view(), {head_x, head_y + sunk, scaled(driver.width), scaled(driver.height), clip, depth},
                 driver_paint, Scaling::steps);

    if (car.spray != TyreSpray::none) draw_spray(car, pose, car_x, dry_y);
}

// The name of a rival and an arrow over its driver.
void WorldPainter::draw_label(const ViewCar& car, int x, int y)
{
    const int left = x - 20, top = y - 3200 / car.depth;
    if (left < 0 || left > 280 || top < 0 || top > 183) return;
    wrf::draw_text(canvas_.view(), common_.small_font, left, top, driver_labels[car.driver]);
    wrf::draw_text(canvas_.view(), common_.small_font, left + 12, top + 8, "<>");
}

void WorldPainter::draw_spray(const ViewCar& car, const CarPose& pose, int car_x, int bottom)
{
    const int depth = car.depth;
    const auto kind = static_cast<std::size_t>(car.spray);
    const int phase = view_.ticks / 5 & 1; // of the two pictures that take turns
    const auto picture = sprites_.kept->spray->frames[kind][2 * pose.direction + phase];
    const int picture_width = wrf::width_of(picture), picture_height = wrf::height_of(picture);
    const Point& offset = spray_offsets[kind][pose.picture()][phase];
    const auto scaled = [depth](int size) { return std::max(1, size * 64 / std::max(depth, section)); };
    const Placement place{Projection::column(car_x + offset.x + picture_width / 2 - 88, depth),
                          bottom + (offset.y + picture_height / 2 - 10) * 64 / depth,
                          scaled(picture_width), scaled(picture_height),
                          car.player ? height : projection_.clip_y(depth - 8), depth};
    if (!car.player || place.y - place.height / 2 < 185) canvas_.draw(picture, place);
}

// Sparks between two cars. Those of the player lie flat on the screen, before everything else.
void WorldPainter::draw_impact(const ViewImpact& impact)
{
    const auto picture = common_.impact[impact.age / 4];
    if (impact.player) // 64 is the row of a car on level ground, less half of its height
        return wrf::draw(canvas_.view(), picture, (width - impact_size) / 2 + impact.x, 64 + impact.y);

    const int depth = impact.depth;
    if (depth < nearest_car || depth >= view_distance) return;
    const int size_depth = depth - 8;
    const int size = std::clamp(impact_size * 96 / size_depth, 8, impact_size);
    canvas_.draw(picture, {Projection::column(projection_.car_x(impact.lateral, depth), depth),
                           projection_.car_row(projection_.car_drop(impact.height), depth), size, size,
                           projection_.clip_y(size_depth), std::max(1, impact.front_depth - 2)});
}

class SpriteRenderer final : public WorldRenderer {
public:
    explicit SpriteRenderer(CourseSprites sprites) : sprites_(std::move(sprites)) {}

    void draw(wrf::Frame& target, const WorldView& view, float) override
    {
        wrf::Frame world;
        WorldPainter(world, view, sprites_).draw();
        draw_turned(target, world, sprites_.kept->common->view_sine, view.camera.rotation, view.camera.tilt);
    }
    std::shared_ptr<const KeptModels> kept() const override { return sprites_.kept; }

private:
    CourseSprites sprites_;
};
}  // namespace

std::unique_ptr<WorldRenderer> make_sprite_renderer(std::string_view style, const wrf::Host& host, const CourseLook& course,
                                                    std::shared_ptr<const KeptModels> kept)
{
    if (!style.empty()) throw std::runtime_error("the sprite renderer has no styles");
    return std::make_unique<SpriteRenderer>(load_sprites(host, course, std::dynamic_pointer_cast<const KeptSprites>(std::move(kept))));
}

}  // namespace road
