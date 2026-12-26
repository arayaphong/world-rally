#include "road_world.h"
#include "road_canvas.h"
#include "road_ground.h"
#include "road_sky.h"
#include <algorithm>
#include <cmath>
#include <ranges>
#include <string_view>

namespace road {
namespace {
#include "road_spray_offsets.inc"

// Things nearer than these are beside or behind the camera.
constexpr int nearest_object = 54, nearest_car = 48;

// The middle of a car in its picture, and the seat of the driver from there (+0x5283c and +0x528a8).
struct CarAnchor { int x, y, driver_x, driver_y; };
constexpr std::array<CarAnchor, CommonAssets::poses> anchors{{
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
    explicit Projection(const RaceSimulation& sim)
        : track_(sim.track), camera_(sim.camera), origin_(static_cast<int>(sim.field[sim.player].progress)),
          road_(track_, origin_, camera_)
    {}

    int origin() const { return origin_; }
    const RoadGeometry& road() const { return road_; }
    int clip_y(int depth) const { return road_.clip_y(depth); }

    // How far ahead a distance from the start line is. The course is a circle.
    int depth_of(double distance) const
    {
        return static_cast<int>(std::remainder(distance - origin_, static_cast<double>(track_.length()))) + section;
    }

    // A point beside the road, with its height below the road.
    Point beside_road(int lateral, int drop, int depth) const
    {
        const int road = static_cast<int>(std::floor(-track_.elevation_at(origin_ + depth - section)));
        const std::int64_t y = (drop + camera_.y + road) * 64 + (std::int64_t{depth - section} * camera_.slope >> 10);
        return {160 + (lateral + camera_.x + road_.center(depth)) * 64 / depth, 100 + static_cast<int>(y / depth)};
    }

    // The column of something on the road, and the row of a car whose height is measured down from the camera.
    int car_x(int lateral, int depth) const { return lateral + camera_.x + road_.center(depth + 16); }
    static int column(int x, int depth) { return 160 + x * 64 / depth; }
    int car_row(int drop, int depth) const
    {
        const int tilt = static_cast<int>(std::int64_t{depth - section} * (camera_.slope + 0xe00) >> 10);
        return 99 + (drop * 64 + tilt) / depth;
    }
    int car_drop(std::int32_t height) const { return camera_.y - (height >> 16) - 27; }

private:
    const TrackData& track_;
    const Camera& camera_;
    int origin_;
    RoadGeometry road_;
};

// How a car stands: three slopes of nine directions each, seen from the camera.
struct CarPose {
    int slope{};     // 0, 9 or 18
    int direction{}; // from 0 to 8, where 4 looks straight ahead
    int steered{};   // the same before the place on the road turns it

    int picture() const { return slope + direction; }
};

CarPose pose_of(const RaceSimulation& sim, const Car& car, int car_x, int depth)
{
    const int row = static_cast<int>(car.progress) / section;
    const int rise = sim.track.segment_at(row + 1).elevation - sim.track.segment_at(row).elevation;
    const int tilt = rise * 1024 - sim.camera.slope;
    // +0x51988 compares the steering with its limit, and +0x52260 turns the car by the angle to the camera.
    const double ratio = car.steer / car.steering_limit;
    const int steering = static_cast<int>(std::abs(ratio) * 65536);
    const int amount = steering >= 0x3552 ? 3 : steering >= 0xaaa ? 2 : steering >= 0x2aa ? 1 : 0;
    const int turn = 4 + (ratio < 0 ? -amount : amount);
    return {.slope = tilt <= -0xa000 ? 0 : tilt >= 0xa000 ? 18 : 9,
            .direction = std::clamp(turn - car_x / (160 * depth / 48 / 5), 0, 8),
            .steered = turn};
}

class WorldPainter {
public:
    WorldPainter(wrf::Frame& target, const RaceSimulation& sim, const CourseAssets& assets)
        : sim_(sim), assets_(assets), common_(*assets.shared.common), projection_(sim), canvas_(target)
    {}

    void draw()
    {
        draw_sky(canvas_.view(), assets_.sky.view(), assets_.skyline.view(), sim_.camera);
        draw_scenery(true);
        draw_ground(canvas_.view(), projection_.road(), assets_.ground.view(), sim_.track.setup.road_mapping != 0);
        canvas_.forget_depths();
        draw_scenery(false);
        for (const MovingObject& object : sim_.moving_objects) draw_moving_object(object);
        for (int i = 0; i < cars; ++i) draw_car(i);
        for (const CarImpact& impact : sim_.car_impacts) draw_impact(impact);
    }

private:
    void draw_scenery(bool below_ground);
    void draw_object(const Object& object, int depth, int clip);
    void draw_wall(const Object& object, int depth, int clip);
    void draw_picture(const ScaledSprite& picture, int lateral, int drop, int depth, int clip);
    void draw_moving_object(const MovingObject& object);
    void draw_car(int index);
    void draw_label(const Car& car, int x, int y, int depth);
    void draw_spray(const Car& car, const CarPose& pose, int car_x, int bottom, int depth, bool player);
    void draw_impact(const CarImpact& impact);

    const RaceSimulation& sim_;
    const CourseAssets& assets_;
    const CommonAssets& common_;
    Projection projection_;
    Canvas canvas_;
};

// What lies below the ground is drawn first, and hills do not hide it.
void WorldPainter::draw_scenery(bool below_ground)
{
    const int passed = projection_.origin() % section;
    int row = projection_.origin() / section, start = section - passed;
    if (passed < 10) { // the row just behind may still reach into view
        --row;
        start -= section;
    }
    // From far to near. Among objects at the same depth the first one of a row stays in front.
    for (int i = (view_distance - start - 1) / section; i >= 0; --i) {
        for (const Object& object : sim_.track.groups[sim_.track.segment_at(row + i).group] | std::views::reverse) {
            if (below_ground ? object.y < 0 : object.y > 0) continue;
            const int depth = start + i * section + object.z;
            if (depth < nearest_object || depth >= view_distance) continue;
            draw_object(object, depth, below_ground ? height - 1 : projection_.clip_y(depth));
        }
    }
}

void WorldPainter::draw_object(const Object& object, int depth, int clip)
{
    if (object.id >= first_wall_id) draw_wall(object, depth, clip);
    else draw_picture(assets_.objects[object.id], object.x, object.y, depth, clip);
}

void WorldPainter::draw_wall(const Object& object, int depth, int clip)
{
    const Wall& wall = sim_.track.walls[object.id - first_wall_id];
    ScreenWall shown{.corners = {}, .texture = wall.texture >= 0 ? &assets_.textures[wall.texture] : nullptr,
                     .color = static_cast<std::uint8_t>(wall.color)};
    for (std::size_t i = 0; i < shown.corners.size(); ++i) {
        const Vertex& corner = wall.v[i];
        if (depth + corner.z <= 0) return;
        shown.corners[i] = projection_.beside_road(object.x + corner.x, object.y + corner.y, depth + corner.z);
    }
    if (clip <= 0) return;
    if (wall.mode == 2) canvas_.draw_side_wall(shown, depth, clip);
    else canvas_.draw_front_wall(shown, depth, clip);
}

void WorldPainter::draw_picture(const ScaledSprite& picture, int lateral, int drop, int depth, int clip)
{
    const Point center = projection_.beside_road(lateral, drop + 5, depth);
    const Size size = picture.size_at(depth);
    canvas_.draw(picture.view(), {center.x, center.y, size.width, size.height, clip, depth});
}

void WorldPainter::draw_moving_object(const MovingObject& object)
{
    if (!object.alive || object.height >= 0x3000 || object.id >= assets_.objects.size()) return;
    const int depth = projection_.depth_of(object.distance);
    if (depth < nearest_object || depth >= view_distance) return;
    draw_picture(assets_.objects[object.id], object.lateral, object.height, depth, projection_.clip_y(depth));
}

void WorldPainter::draw_car(int index)
{
    const Car& car = sim_.field[index];
    const int progress = static_cast<int>(car.progress);
    const int depth = projection_.depth_of(progress);
    if (car.recovery_blink || depth < nearest_car || depth >= view_distance) return;

    const bool player = index == sim_.player;
    const int lateral = static_cast<int>(car.lateral);
    const int car_x = player ? lateral + sim_.camera.x : projection_.car_x(lateral, depth);
    const CarPose pose = pose_of(sim_, car, car_x, depth);
    // Only the height of the anchor belongs to the steering without the angle to the camera (+0x5215b, +0x52307).
    const CarAnchor& anchor = anchors[pose.picture()];
    const CarAnchor& upright = anchors[pose.slope + pose.steered];
    const int body_x = car_x + anchor.x;
    int drop = projection_.car_drop(car.effective_height()) + upright.y;
    if (!car.alternate_color && pose.slope == 0) drop += 4;

    const int size_depth = depth - 8;
    const auto scaled = [size_depth](int size) { return std::clamp(size * 64 / size_depth, 1, size); };
    const int wheel_turn = (progress - (sim_.track.length() - 1000 + (7 - index) * 64)) / 8 & 1;
    const auto& bodies = depth <= 100   ? common_.body_with_engine[2 * wheel_turn + engine_phase(sim_)]
                         : depth <= 300 ? common_.body_with_tyres[wheel_turn]
                                        : common_.body;
    const Sprite& body = bodies[pose.picture()];
    const Sprite& driver = common_.driver[car.id][pose.picture()];

    const int dry_y = projection_.car_row(drop, depth) + std::min(4, (256 * 65536 / size_depth + 32768) >> 16);
    const int sunk = car.grounded ? static_cast<int>(car.water_depth >> 16) * 64 / depth : 0;
    const int body_height = scaled(body.height);
    int clip = projection_.clip_y(size_depth);
    if (sunk) clip = std::min(clip, dry_y + (body_height + 1) / 2); // the water reaches to where the tyres would stand
    const bool flashes = car.items.protection_ticks > 0 && sim_.race.ticks % 2 == 0;
    const Paint driver_paint = flashes ? Paint::flash : Paint::normal;
    const Paint body_paint = !flashes && car.alternate_color ? Paint::second : driver_paint;
    canvas_.draw(body.view(), {Projection::column(body_x, depth), dry_y + sunk, scaled(body.width), body_height, clip, depth},
                 body_paint);

    const int head_x = Projection::column(body_x + anchor.driver_x, depth);
    const int head_y = projection_.car_row(drop + upright.driver_y, depth) + std::max(-24, -24 * 64 / size_depth);
    if (!player) draw_label(car, head_x, head_y, depth);
    canvas_.draw(driver.view(), {head_x, head_y + sunk, scaled(driver.width), scaled(driver.height), clip, depth},
                 driver_paint, Scaling::steps);

    if (sim_.track.setup.dust && car.spray != TyreSpray::none && car.grounded && !car.recovering())
        draw_spray(car, pose, car_x, dry_y, depth, player);
}

// The name of a rival and an arrow over its driver.
void WorldPainter::draw_label(const Car& car, int x, int y, int depth)
{
    if (depth < 96 || depth > 256 || driver_label_phase(sim_) + depth / 32 < 0) return;
    const int left = x - 20, top = y - 3200 / depth;
    if (left < 0 || left > 280 || top < 0 || top > 183) return;
    wrf::draw_text(canvas_.view(), common_.small_font, left, top, driver_labels[car.id]);
    wrf::draw_text(canvas_.view(), common_.small_font, left + 12, top + 8, "<>");
}

void WorldPainter::draw_spray(const Car& car, const CarPose& pose, int car_x, int bottom, int depth, bool player)
{
    const auto kind = static_cast<std::size_t>(car.spray);
    const int phase = sim_.race.ticks / 5 & 1; // of the two pictures that take turns
    const auto picture = assets_.shared.spray->frames[kind][2 * pose.direction + phase];
    const int picture_width = wrf::width_of(picture), picture_height = wrf::height_of(picture);
    const Point& offset = spray_offsets[kind][pose.picture()][phase];
    const auto scaled = [depth](int size) { return std::max(1, size * 64 / std::max(depth, section)); };
    const Placement place{Projection::column(car_x + offset.x + picture_width / 2 - 88, depth),
                          bottom + (offset.y + picture_height / 2 - 10) * 64 / depth,
                          scaled(picture_width), scaled(picture_height),
                          player ? height : projection_.clip_y(depth - 8), depth};
    if (!player || place.y - place.height / 2 < 185) canvas_.draw(picture, place);
}

// Sparks between two cars. Those of the player lie flat on the screen, before everything else.
void WorldPainter::draw_impact(const CarImpact& impact)
{
    if (!impact.active || !impact.visible) return;
    const int frame = (sim_.race.ticks - impact.start_tick) / CarImpact::ticks_per_frame;
    if (frame < 0 || frame >= CarImpact::frames) return;
    const auto picture = common_.impact[frame];
    if (impact.car_a == sim_.player || impact.car_b == sim_.player)
        return wrf::draw(canvas_.view(), picture, impact.x, impact.y);

    const int depth = projection_.depth_of(impact.progress);
    if (depth < nearest_car || depth >= view_distance) return;
    int before = depth; // the nearer one of the two cars
    if (impact.car_a >= 0 && impact.car_a < cars && impact.car_b >= 0 && impact.car_b < cars) {
        const double length = sim_.track.length();
        for (const int car : {impact.car_a, impact.car_b}) {
            const double ahead = std::remainder(sim_.field[car].progress - projection_.origin(), length);
            before = std::min(before, static_cast<int>(std::floor(ahead)) + section);
        }
    }
    const int size_depth = depth - 8;
    const int size = std::clamp(CarImpact::size * 96 / size_depth, 8, CarImpact::size);
    const int x = projection_.car_x(static_cast<int>(std::floor(impact.lateral)), depth);
    canvas_.draw(picture, {Projection::column(x, depth), projection_.car_row(projection_.car_drop(impact.height_fp), depth),
                           size, size, projection_.clip_y(size_depth), std::max(1, before - 2)});
}
}  // namespace

int driver_label_phase(const RaceSimulation& sim)
{
    // Names show at depths from 96 to 256. Beyond these limits nothing changes any more.
    return std::clamp((sim.camera.ticks + 16) % 32 - 16, -9, -3);
}

int engine_phase(const RaceSimulation& sim) { return (210 - sim.race.countdown + sim.race.ticks) / 4 & 1; }

void draw_world(wrf::Frame& target, const RaceSimulation& sim, const CourseAssets& assets)
{
    WorldPainter(target, sim, assets).draw();
}

}  // namespace road
