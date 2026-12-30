#include "world_view.h"
#include "road.h"
#include <cmath>
#include <ranges>
#include <span>

namespace road {
namespace {
// ROAD divides a turn into 1440 units.
int angle_of(const Segment& segment) { return -(segment.heading >> 3); }

// The same angle, less than half a turn from another one. A unit is one of the 1440 parts.
int nearest_angle(int angle, int other, int unit)
{
    const int half_turn = 720 * unit;
    if (angle - other >= half_turn) return angle - 2 * half_turn;
    if (angle - other <= -half_turn) return angle + 2 * half_turn;
    return angle;
}

// Looks at the race from the place of the player.
class Observer {
public:
    Observer(const RaceSimulation& sim, WorldView& view)
        : sim_(sim), track_(sim.track), view_(view), origin_(static_cast<int>(sim.field[sim.player].progress)),
          row_(origin_ / section)
    {
        view_.first_row = track_.wrap_row(row_);
        view_.passed = origin_ % section;
    }

    void look()
    {
        look_through_camera();
        view_.ticks = sim_.race.ticks;
        view_.engine_phase = (210 - sim_.race.countdown + sim_.race.ticks) / 4 & 1;
        view_.plain_ground = !track_.setup.road_mapping;
        for (int i = 0; ViewRow& row : view_.rows) {
            const Segment& segment = track_.segment_at(row_ + i++ - 1);
            row = {segment.elevation, segment.surface};
        }
        bend_road();
        find_scenery();
        for (const MovingObject& object : sim_.moving_objects) add(object);
        for (int i = 0; i < cars; ++i) add_car(i);
        for (const CarImpact& impact : sim_.car_impacts) add(impact);
    }

private:
    // How far ahead a distance from the start line is. The course is a circle.
    int depth_of(double distance) const { return static_cast<int>(track_.shortest_way(origin_, distance)) + section; }
    static bool in_view(int depth) { return depth > 0 && depth < view_distance; }

    void look_through_camera();
    void bend_road();
    void find_scenery();
    void add(const MovingObject& object);
    void add_car(int index);
    void add(const CarImpact& impact);
    bool shows_name(int depth) const;

    const RaceSimulation& sim_;
    const TrackData& track_;
    WorldView& view_;
    int origin_, row_;
};

void Observer::look_through_camera()
{
    const Camera& camera = sim_.camera;
    const int rotation = rotation_mode(track_.setup);
    view_.camera = {.x = camera.x, .y = camera.y, .slope = camera.slope, .front_scroll = camera.front_scroll,
                    .back_scroll = camera.back_scroll, .rotation = rotation,
                    .tilt = tilt_of(rotation, sim_.field[sim_.player].steer)};
}

void Observer::bend_road()
{
    int angle = angle_of(track_.segment_at(row_));
    const int next_angle = nearest_angle(angle_of(track_.segment_at(row_ + 1)), angle, 1);
    const int road_yaw = angle * fixed_one + (next_angle - angle) * (fixed_one / section) * view_.passed;
    const int view_angle = nearest_angle(sim_.camera.yaw, road_yaw, fixed_one) / section;

    // The road starts at the depth 64 with no bend. ROAD keeps the fraction that it has there.
    std::int64_t x = 0;
    int depth = section - view_.passed;
    for (int i = 0; i <= view_distance / section; ++i, depth += section) {
        angle = nearest_angle(angle_of(track_.segment_at(row_ + i)), angle, 1);
        const int increment = angle * (fixed_one / section) - view_angle;
        const auto part = std::span(view_.bend).subspan(depth, section);
        for (auto& bent : part) {
            x += increment;
            bent = static_cast<std::int16_t>(x >> 16);
        }
        if (i == 0) {
            const int offset = view_.bend[section];
            x -= std::int64_t{offset} * fixed_one;
            for (auto& bent : part) bent = static_cast<std::int16_t>(bent - offset);
        }
    }
}

void Observer::find_scenery()
{
    // Among objects at the same depth the first one of a row stays in front. The row behind may still reach into view.
    for (int i = view_distance / section; i >= -1; --i) {
        const int start = section - view_.passed + i * section;
        for (const Object& object : track_.groups[track_.segment_at(row_ + i).group] | std::views::reverse) {
            const int depth = start + object.z;
            if (!in_view(depth)) continue;
            const bool is_wall = object.id >= first_wall_id;
            const unsigned id = is_wall ? object.id - first_wall_id : object.id;
            view_.scenery.push_back({id, is_wall ? &track_.walls[id] : nullptr, object.x, object.y, depth});
        }
    }
}

void Observer::add(const MovingObject& object)
{
    if (!object.alive || object.height >= 0x3000) return;
    const int depth = depth_of(object.distance);
    if (in_view(depth)) view_.moving.push_back({object.id, nullptr, object.lateral, object.height, depth});
}

void Observer::add_car(int index)
{
    const Car& car = sim_.field[index];
    const int progress = static_cast<int>(car.progress);
    const int depth = depth_of(progress), row = progress / section;
    if (car.recovery.blink || !in_view(depth)) return;
    const bool player = index == sim_.player;
    const bool sprays = track_.setup.dust && car.height.grounded && !car.recovering();
    view_.cars.push_back({
        .driver = car.id, .player = player, .lateral = static_cast<int>(car.lateral), .depth = depth,
        .height = car.effective_height(), .steering = car.steer / car.steering_limit,
        .rise = track_.segment_at(row + 1).elevation - track_.segment_at(row).elevation,
        .water = car.height.grounded ? static_cast<int>(car.water_depth >> 16) : 0,
        .wheel_phase = (progress - (track_.length() - 1000 + (7 - index) * 64)) / 8 & 1,
        .second_color = car.alternate_color,
        .flashes = car.items.protection_ticks > 0 && sim_.race.ticks % 2 == 0,
        .named = !player && shows_name(depth),
        .spray = sprays ? car.spray : TyreSpray::none,
    });
}

// The names of rivals that are neither near nor far go on and off, those further away for a longer time.
bool Observer::shows_name(int depth) const
{
    return depth >= 96 && depth <= 256 && (sim_.camera.ticks + 16) % 32 - 16 + depth / 32 >= 0;
}

void Observer::add(const CarImpact& impact)
{
    const int age = sim_.race.ticks - impact.start_tick;
    if (!impact.active || !impact.visible || age < 0 || age >= CarImpact::lifetime) return;
    const int depth = depth_of(impact.progress);
    int front_depth = depth;
    for (const int car : {impact.car_a, impact.car_b})
        if (car >= 0 && car < cars)
            front_depth = std::min(front_depth, floor_to_int(track_.shortest_way(origin_, sim_.field[car].progress)) + section);
    view_.impacts.push_back({.age = age, .player = impact.car_a == sim_.player || impact.car_b == sim_.player,
                             .x = impact.x, .y = impact.y, .lateral = floor_to_int(impact.lateral), .depth = depth,
                             .height = impact.height_fp, .front_depth = front_depth});
}
}  // namespace

double WorldView::elevation_at(int depth) const
{
    const int way = depth - section + passed;
    const double fraction = wrap(way, section) / double(section);
    const int index = (way - wrap(way, section)) / section;
    return row(index).elevation * (1 - fraction) + row(index + 1).elevation * fraction;
}

WorldView view_of(const RaceSimulation& sim)
{
    WorldView view;
    Observer(sim, view).look();
    return view;
}

int rotation_mode(const wrf::Setup& setup) { return std::min<int>(setup.rotation, 3); }

int tilt_of(int rotation, double steering)
{
    return std::clamp(floor_to_int(steering * 2), -3 * rotation, 3 * rotation);
}

}  // namespace road
