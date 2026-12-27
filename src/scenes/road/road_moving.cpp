#include "road_moving.h"

#include <algorithm>
#include <array>
#include <cstdlib>
#include <limits>
#include <variant>

namespace road {
namespace {

// The parts of an object that breaks. A pattern ends at the first part that has the number of the object itself.
struct ShatterPattern {
    std::array<unsigned, 8> next_id;
    std::array<int, 8> side, vertical;
};

// ROAD.EXE LE 0x56534 shatter patterns (4 patterns x 8 slots).
constexpr std::array<ShatterPattern, 4> shatter_patterns{{
    {{1, 1, 2, 2, 3, 3, 1, 2}, {-60, 60, -30, 30, -50, 50, -15, 15}, {-5, -5, 10, 5, -7, 7, -12, 12}},
    {{1, 1, 1, 1, 1, 1, 1, 1}, {-60, 60, -30, 30, -50, 50, -15, 15}, {-5, -5, 10, 5, -7, 7, -12, 12}},
    {{1, 0, 0, 0, 0, 0, 0, 0}, {-2, 60, -30, 30, -50, 50, -15, 15}, {-5, -5, 10, 5, -7, 7, -12, 12}},
    {{4, 0, 0, 0, 0, 0, 0, 0}, {-2, 60, -30, 30, -50, 50, -15, 15}, {-5, -5, 10, 5, -7, 7, -12, 12}},
}};

// ROAD.EXE LE 0x56abb: an explosion has six flames. Each shows its two pictures at four places.
struct ExplosionPath {
    int ticks; // of one picture, less one
    std::array<std::array<int, 2>, 4> places;
};

constexpr std::array<ExplosionPath, 6> explosion_paths{{
    {6, {{{-33, 32}, {40, -22}, {1, 0}, {-10, 15}}}},
    {4, {{{0, 7}, {-64, -5}, {32, -32}, {64, -15}}}},
    {3, {{{-55, 10}, {-40, 16}, {10, -7}, {20, -20}}}},
    {8, {{{7, 30}, {28, -15}, {-30, -8}, {-60, 5}}}},
    {2, {{{-45, 0}, {52, -24}, {25, 30}, {0, 2}}}},
    {5, {{{7, 32}, {-64, 29}, {49, -15}, {23, 31}}}},
}};

constexpr unsigned flame_id = 6; // after the first effect, and the second picture follows
constexpr int missile_step = 4;
constexpr int hidden_height = 0x4000; // far below the picture

// Move by a 16.16 step, and keep what is left of it.
int moved(int position, std::uint16_t& fraction, std::int32_t step)
{
    const std::int64_t next = std::int64_t{position} * 0x10000 + fraction + step;
    fraction = static_cast<std::uint16_t>(next & 0xffff);
    return static_cast<int>(next >> 16);
}

// Each tick takes a part of the motion that is left.
template <typename Motion>
void move_with_drag(MovingObject& object, Motion& motion, const TrackData& track,
                    std::int32_t forward_limit = std::numeric_limits<std::int32_t>::max())
{
    const std::int32_t lateral_step = motion.lateral_motion >> 5;
    const std::int32_t forward_step = std::min(motion.forward_motion >> 5, forward_limit);
    motion.lateral_motion -= lateral_step;
    motion.forward_motion -= forward_step;
    object.lateral = moved(object.lateral, motion.lateral_fraction, lateral_step);
    object.distance = track.wrap_distance(moved(object.distance, motion.forward_fraction, forward_step));
}

MovingObject make_part(const MovingObject& whole, const ShatterPending& broken, std::size_t index, std::size_t part,
                       const TrackData& track)
{
    const auto& pattern = shatter_patterns[broken.pattern % shatter_patterns.size()];
    const int side = pattern.side[part], vertical = pattern.vertical[part];
    const auto last_id = static_cast<unsigned>(std::max<std::size_t>(track.object_descriptors.size(), 1) - 1);
    const unsigned id = std::min(whole.id + pattern.next_id[part], last_id);

    // The parts fly apart in different ways, which the place of the object in the list decides.
    const auto variety = static_cast<unsigned>(index + part);
    const auto extra = static_cast<std::int32_t>((variety * 3 & 0xf) << 16);
    const std::int64_t forward = std::int64_t{broken.impact_speed} * 50 - std::int64_t{std::abs(side)} * 0x20000 +
                                 std::int64_t{vertical} * 0x40000;
    return {.id = id, .lateral = whole.lateral + side, .height = whole.height + vertical, .distance = whole.distance,
            .owner_car = whole.owner_car,
            .state = Fragment{
                .lateral_motion = (side + (vertical >> 1)) * 0x40000 + (part % 2 ? -extra : extra),
                .forward_motion = static_cast<std::int32_t>(
                    std::clamp<std::int64_t>(forward, 0, std::numeric_limits<std::int32_t>::max())),
                .height_limit = track.half_height(id), .origin_height = whole.height + vertical, .bounces_left = 4,
                .arc_span = static_cast<int>(variety * 11 & 0x3f) + 0x3f,
                .visible_ticks = 8 + static_cast<int>(part)}};
}

MovingObject make_flame(const MovingObject& missile, int slot, unsigned id)
{
    const auto& path = explosion_paths[static_cast<std::size_t>(slot)];
    return {.id = id, .lateral = missile.lateral + path.places[0][0], .height = missile.height + path.places[0][1],
            .distance = missile.distance, .owner_car = missile.owner_car,
            .state = ExplosionFx{.origin_lateral = missile.lateral, .origin_height = missile.height, .slot = slot,
                                 .frames_left = static_cast<int>(path.places.size()), .frame_ticks = path.ticks}};
}

// One tick of the object at this place in the list. An object that comes apart gives its place to its first part
// and puts the others at the end, so its state and any reference to it are gone after that.
struct Mover {
    RaceSimulation& sim;
    std::size_t index;

    MovingObject& self() const { return sim.moving_objects[index]; }

    void operator()(IdleProp&) const {}

    void operator()(DriftingProp& prop) const
    {
        const bool last = prop.forward_motion < 0x8000;
        move_with_drag(self(), prop, sim.track);
        if (last) self().state = IdleProp{};
    }

    void operator()(ShatterPending& state) const
    {
        const MovingObject whole = self();
        const ShatterPending broken = state;
        self() = make_part(whole, broken, index, 0, sim.track);
        const auto& parts = shatter_patterns[broken.pattern % shatter_patterns.size()].next_id;
        const auto room = [&] { return sim.moving_objects.size() < max_moving_objects; };
        for (std::size_t i = 1; i < parts.size() && parts[i] != 0 && room(); ++i)
            sim.moving_objects.push_back(make_part(whole, broken, index, i, sim.track));
    }

    void operator()(Fragment& part) const
    {
        MovingObject& object = self();
        if (part.bounces_left == 0) {
            object.alive = false;
            return;
        }
        move_with_drag(object, part, sim.track, 0x80000);
        const int half_span = part.arc_span >> 1;
        const int frame = part.arc_frame++ - half_span;
        object.height = part.origin_height + (frame * frame >> 4) - (half_span * half_span >> 4);
        const int ground = -part.height_limit;
        if (object.height >= ground) {
            object.height = ground;
            part.origin_height = ground - 1;
            --part.bounces_left;
            part.arc_frame = 0;
            part.arc_span >>= 1;
        }
        // It blinks, and stays away longer each time.
        if (--part.visible_ticks < part.hidden_ticks) {
            object.height = hidden_height;
            part.visible_ticks = 16;
            part.hidden_ticks = std::min(part.hidden_ticks + 1, 15);
        }
    }

    void operator()(SlidingHazard& mine) const
    {
        MovingObject& object = self();
        object.lateral += (mine.target_lateral - object.lateral) >> 4;
        mine.vertical_speed += 0x4000;
        const int fall = mine.vertical_speed >> 16;
        if (object.height + mine.half_height < 0) object.height += fall;

        const Segment& segment = sim.track.segment_at(row_of(object.distance));
        if (sim.track.surface_at(segment, object.lateral).type == 2) {
            // There is no ground here.
            object.height += fall;
            if (object.height >= 50) object.state = ShatterPending{};
        } else {
            object.height = std::min(object.height, -mine.half_height);
        }
    }

    void operator()(HomingProjectile& missile) const
    {
        if (missile.gap <= 0) {
            explode();
            return;
        }
        MovingObject& object = self();
        missile.gap -= missile_step;
        object.distance = sim.track.wrap_distance(
            missile.target_car < 0 ? object.distance + missile_step
                                   : floor_to_int(sim.field[missile.target_car].progress) - missile.gap);
        const int half_span = missile.initial_gap >> 1;
        const int frame = missile.gap - half_span;
        object.height = missile.origin_height - ((half_span * half_span - frame * frame) >> 7);
    }

    void operator()(WaveMine& mine) const
    {
        const int offset = (mine.wave_phase & 0x3ff) - 0x200;
        const int rise = offset * offset / 0x8000;
        self().height = mine.base_height + (mine.wave_phase > 0x3ff ? 16 - rise : rise);
        mine.wave_phase = (mine.wave_phase + 64) & 0x7ff;
        if (mine.triggered) self().alive = false;
    }

    void operator()(ExplosionFx& flame) const
    {
        MovingObject& object = self();
        const auto& path = explosion_paths[static_cast<std::size_t>(flame.slot)];
        if (--flame.frame_ticks < 0) {
            flame.frame_ticks = path.ticks;
            flame.anim_half ^= 1;
            if (!flame.anim_half) {
                if (--flame.frames_left == 0) {
                    object.alive = false;
                    return;
                }
                const auto& place = path.places[path.places.size() - static_cast<std::size_t>(flame.frames_left)];
                object.lateral = flame.origin_lateral + place[0];
                object.height = flame.origin_height + place[1];
            }
        }
        object.id = sim.track.effect_base() + flame_id + static_cast<unsigned>(flame.anim_half);
    }

private:
    // A missile waits when there is no room for all of the flames.
    void explode() const
    {
        constexpr auto flames = static_cast<int>(explosion_paths.size());
        if (sim.moving_objects.size() + explosion_paths.size() - 1 > max_moving_objects) return;
        const MovingObject missile = self();
        const unsigned id = sim.track.effect_base() + flame_id;
        self() = make_flame(missile, 0, id);
        for (int slot = 1; slot < flames; ++slot) sim.moving_objects.push_back(make_flame(missile, slot, id));
        sim.report({.kind = RaceEventKind::bomb_explode, .id = id, .distance = double(missile.distance),
                    .lateral = double(missile.lateral), .attacker = missile.owner_car, .flag = true});
    }
};

}  // namespace

void step_moving_objects(RaceSimulation& sim)
{
    // The parts of an object that breaks now start to move in the next tick.
    const std::size_t count = sim.moving_objects.size();
    for (std::size_t i = 0; i < count; ++i)
        if (sim.moving_objects[i].alive) std::visit(Mover{sim, i}, sim.moving_objects[i].state);
    std::erase_if(sim.moving_objects, [](const MovingObject& object) { return !object.alive; });
}

}  // namespace road
