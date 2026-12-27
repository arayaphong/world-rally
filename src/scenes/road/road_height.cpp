#include "road_height.h"
#include "road_ai.h"
#include "road_collision.h"
#include "road_controller.h"
#include "road_sim_physics.h"

#include <algorithm>
#include <optional>
#include <utility>

namespace road {
namespace {

constexpr std::int32_t units(int height) { return height * fixed_one; }

constexpr std::int32_t arc_step = 0x8000;
constexpr int fall_bounces = 4, crest_bounces = 2, jump_bounces = 3, water_bounces = 1;

std::int32_t arc_height(std::int32_t arc) { return fixed_mul(arc, arc) >> 2; }

void stand_at(CarHeight& height, std::int32_t base)
{
    height.base = base;
    height.lift = height.drop = 0;
}

void start_fall(CarHeight& height, int bounces)
{
    height.bounces = bounces;
    height.arc = 0;
    height.flags = (height.flags | HeightFlag::descending) & ~HeightFlag::contact;
}

void start_rise(CarHeight& height, std::int32_t arc)
{
    height.arc_start = height.arc = arc;
    height.flags = (height.flags | HeightFlag::ascending) & ~HeightFlag::contact;
}

// A fast car leaves the road behind the top of a hill, but not on a long way down.
bool is_past_crest(const TrackData& track, const Car& car)
{
    const int row = row_of(car.progress);
    const auto elevation = [&](int offset) { return track.segment_at(row + offset).elevation; };
    if (car.speed < 0x70000 || elevation(-1) <= elevation(-2) || elevation(-1) <= elevation(0)) return false;
    for (int i = 0; i < 5; ++i)
        if (elevation(i) <= elevation(i + 1)) return true;
    return false;
}

void touch_while_falling(RaceSimulation& sim, Car& car)
{
    CarHeight& height = car.height;
    const std::int32_t now = height.now();
    const auto land_at = [&](std::int32_t base) {
        height.flags |= HeightFlag::contact;
        stand_at(height, base);
    };
    if (height.deck) {
        if (now > *height.deck) return;
        if (now + units(car_height) >= *height.deck) return land_at(*height.deck);
    }
    if (height.lift) height.base += (height.ground - height.base) >> 3;
    if (now > height.ground) return;
    if (!height.over_void) return land_at(height.ground);
    if (now > units(-void_depth)) return;
    height.flags |= HeightFlag::recover | HeightFlag::return_offset;
    if (car.controls.is_human())
        sim.report({.kind = RaceEventKind::recovery_start, .distance = car.progress, .lateral = car.lateral,
                    .flag = true});
}

void touch_while_rising(CarHeight& height)
{
    if (!height.deck || height.now() + units(62) < *height.deck)
        height.base += (height.ground - height.base) >> 2;
    else if (height.now() + units(16) <= *height.deck)
        height.flags |= HeightFlag::contact; // with its roof
}

void touch_while_standing(const TrackData& track, Car& car)
{
    CarHeight& height = car.height;
    const std::int32_t now = height.now();
    if (height.deck && now + units(48) >= *height.deck) {
        if (now - units(48) > *height.deck) start_fall(height, fall_bounces);
        else height.base = *height.deck;
    } else if (height.over_void || now - units(78) > height.ground) {
        start_fall(height, fall_bounces);
    } else if (is_past_crest(track, car)) {
        start_fall(height, crest_bounces);
    } else {
        stand_at(height, height.ground);
    }
}

void step_rise(CarHeight& height)
{
    const bool hit_the_deck = has_any_flag(height.flags, HeightFlag::contact);
    if (!hit_the_deck) {
        height.lift = arc_height(height.arc_start) - arc_height(height.arc);
        height.arc -= arc_step;
    }
    if (hit_the_deck || height.arc < 0) {
        height.arc = 0;
        height.flags = (height.flags & ~(HeightFlag::ascending | HeightFlag::contact)) | HeightFlag::descending;
    }
}

// The car bounces, each time lower, until it stays on the ground.
void step_fall(RaceSimulation& sim, Car& car, bool in_water)
{
    CarHeight& height = car.height;
    if (!has_any_flag(height.flags, HeightFlag::contact)) {
        height.drop = arc_height(height.arc);
        height.arc += arc_step;
        return;
    }
    height.flags &= ~HeightFlag::descending;
    stand_at(height, height.now());
    if (car.controls.is_human())
        sim.report({.kind = RaceEventKind::jump_land, .distance = car.progress, .lateral = car.lateral});
    if (in_water) height.bounces = water_bounces;
    if (height.arc <= units(24) && height.bounces > 0) --height.bounces;
    if (height.bounces > 0) {
        const std::int32_t half = height.arc >> 1;
        start_rise(height, half - (half >> 2));
    }
}

void take_off(RaceSimulation& sim, Car& car, HeightFlag launch)
{
    const bool human = car.controls.is_human(), jumps = launch == HeightFlag::none;
    const std::uint32_t top = top_speed(car);
    const auto whole_top = std::max(1, static_cast<std::int32_t>(top >> 16));
    // The full height comes at half of the top speed.
    const auto ratio = static_cast<std::int32_t>(std::min(car.speed * 2, top) / static_cast<std::uint32_t>(whole_top));
    auto arc = static_cast<std::int32_t>(human ? car_tuning(car.id).base_launch : ai_base_launch);
    if (has_any_flag(launch, HeightFlag::launch)) {
        car.speed >>= 1;
        arc >>= 1;
    } else if (!jumps) {
        arc >>= 2;
    }
    car.height.lift = car.height.drop = 0;
    car.height.bounces = jump_bounces;
    start_rise(car.height, fixed_mul(ratio, arc));
    if (human)
        sim.report({.kind = RaceEventKind::jump_takeoff, .distance = car.progress, .lateral = car.lateral,
                    .flag = jumps});
}

}  // namespace

void sample_ground(const TrackData& track, Car& car)
{
    const int row = row_of(car.progress), way = wrap(floor_to_int(car.progress), section);
    const int here = track.segment_at(row).elevation;
    const int rise = here - track.segment_at(row - 1).elevation;
    const int next_rise = track.segment_at(row + 1).elevation - here;
    // Each step keeps 32 bits, as in the DOS game. Only a damaged course has a rise that needs more.
    const std::int32_t slope = (rise << 24) / section, next_slope = (next_rise << 24) / section;
    car.height.slope = (slope + static_cast<std::int32_t>(std::int64_t{next_slope - slope} * way) / section) >> 8;
    car.height.ground = static_cast<std::int32_t>((here << 16) + std::int64_t{next_rise << 16} * way / section);
}

// A deck is a line of points, such as the road on a bridge. The car stands between the nearest two of them.
void sample_deck(const TrackData& track, Car& car)
{
    struct Point {
        int distance, height, left, right;
    };
    std::optional<Point> ahead, behind;
    // Distances count from the row before the car.
    const int first_row = row_of(car.progress) - 1;
    const int distance = wrap(floor_to_int(car.progress), section) + section;
    for (int row = 2; row >= 0; --row) {
        const Segment& segment = track.segment_at(first_row + row);
        const int rise = track.segment_at(first_row + row + 1).elevation - segment.elevation;
        for (const DeckPoint& deck : track.decks[segment.group]) {
            const Point point{row * section + deck.z, segment.elevation + rise * deck.z / section - deck.height,
                              deck.lateral + deck.left, deck.lateral + deck.right};
            if (point.distance >= distance) {
                if (!ahead || point.distance < ahead->distance) ahead = point;
            } else if (!behind || point.distance >= behind->distance) {
                behind = point;
            }
        }
    }

    car.height.deck.reset();
    if (!ahead || !behind) return;
    const int gap = ahead->distance - behind->distance, lateral = static_cast<int>(car.lateral);
    if (gap >= 32 || ahead->left > lateral + car_half_width || ahead->right < lateral - car_half_width) return;
    const std::int32_t slope = ((ahead->height - behind->height) << 16) / gap;
    car.height.deck = (behind->height << 16) + slope * (distance - behind->distance);
}

void touch_ground(RaceSimulation& sim, Car& car)
{
    CarHeight& height = car.height;
    if (has_any_flag(height.last_flags, HeightFlag::return_offset)) height.base = height.ground;
    else if (has_any_flag(height.flags, HeightFlag::descending)) touch_while_falling(sim, car);
    else if (has_any_flag(height.flags, HeightFlag::ascending)) touch_while_rising(height);
    else touch_while_standing(sim.track, car);
}

void look_below(Car& car, const Surface& ground)
{
    const std::int32_t now = car.height.now();
    car.height.over_void = now < units(-62) || ground.type == 2;
    car.height.grounded = now - car.height.ground < units(2);
}

void step_jump(RaceSimulation& sim, Car& car, std::uint32_t buttons, bool in_water)
{
    CarHeight& height = car.height;
    const HeightFlag launch = std::exchange(height.pending_launch, HeightFlag::none);
    if (has_any_flag(height.flags, HeightFlag::ascending)) {
        step_rise(height);
    } else if (has_any_flag(height.flags, HeightFlag::descending) &&
               !has_any_flag(height.flags, HeightFlag::return_offset)) {
        step_fall(sim, car, in_water);
    } else if ((launch != HeightFlag::none || (buttons & kJump)) && car.speed > 0) {
        take_off(sim, car, launch);
    }
}

}  // namespace road
