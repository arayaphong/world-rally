#include "road_moving.h"
#include <algorithm>
#include <array>
#include <cmath>
#include <limits>

namespace road {
namespace {
struct ShatterPattern {
    std::array<uint8_t, 8> id_delta;
    std::array<int8_t, 8> side;
    std::array<int8_t, 8> vertical;
};

// ROAD.EXE LE 0x56534 shatter patterns (4 patterns x 8 slots).
constexpr std::array<ShatterPattern, 4> kPatterns{{
    {{1, 1, 2, 2, 3, 3, 1, 2}, {-60, 60, -30, 30, -50, 50, -15, 15}, {-5, -5, 10, 5, -7, 7, -12, 12}},
    {{1, 1, 1, 1, 1, 1, 1, 1}, {-60, 60, -30, 30, -50, 50, -15, 15}, {-5, -5, 10, 5, -7, 7, -12, 12}},
    {{1, 0, 0, 0, 0, 0, 0, 0}, {-2, 60, -30, 30, -50, 50, -15, 15}, {-5, -5, 10, 5, -7, 7, -12, 12}},
    {{4, 0, 0, 0, 0, 0, 0, 0}, {-2, 60, -30, 30, -50, 50, -15, 15}, {-5, -5, 10, 5, -7, 7, -12, 12}},
}};

// ROAD.EXE LE 0x56abb 6 explosion animation paths (ticks + 4 offsets).
struct EffectFrame {
    uint8_t ticks;
    std::array<std::array<int8_t, 2>, 4> xy;
};

constexpr std::array<EffectFrame, 6> kEffectFrames{{
    {6, {{{-33, 32}, {40, -22}, {1, 0}, {-10, 15}}}},
    {4, {{{0, 7}, {-64, -5}, {32, -32}, {64, -15}}}},
    {3, {{{-55, 10}, {-40, 16}, {10, -7}, {20, -20}}}},
    {8, {{{7, 30}, {28, -15}, {-30, -8}, {-60, 5}}}},
    {2, {{{-45, 0}, {52, -24}, {25, 30}, {0, 2}}}},
    {5, {{{7, 32}, {-64, 29}, {49, -15}, {23, 31}}}},
}};

constexpr size_t kMaxMovingPool = 256;

int wrap_distance(int d, int track_len)
{
    if (track_len <= 0) return d;
    return (d % track_len + track_len) % track_len;
}

template <typename MotionState>
void move_with_drag(MovingObject& obj, MotionState& motion, int32_t forward_limit, int track_len)
{
    const int32_t lateral_step = motion.lateral_motion >> 5;
    int32_t forward_step = motion.forward_motion >> 5;
    if (forward_step > forward_limit)
        forward_step = forward_limit;
    motion.lateral_motion -= lateral_step;
    motion.forward_motion -= forward_step;

    const int64_t lat_fp = (int64_t(obj.lateral) << 16) | motion.lateral_fraction;
    const int64_t next_lat = lat_fp + lateral_step;
    obj.lateral = int(next_lat >> 16);
    motion.lateral_fraction = uint16_t(next_lat & 0xffff);

    const uint32_t frac = uint32_t(motion.forward_fraction) + uint32_t(uint16_t(forward_step & 0xffff));
    motion.forward_fraction = uint16_t(frac & 0xffff);
    obj.distance = wrap_distance(obj.distance + (forward_step >> 16) + int(frac >> 16), track_len);
}

void update_drifting(MovingObject& obj, DriftingProp& prop, int track_len)
{
    const bool stop_after = prop.forward_motion < 0x8000;
    move_with_drag(obj, prop, std::numeric_limits<int32_t>::max(), track_len);
    if (stop_after)
        obj.state = IdleProp{};
}

void split_object(size_t index, std::vector<MovingObject>& pool, const TrackData& track)
{
    const MovingObject src = pool[index];
    const auto pending = std::get<ShatterPending>(src.state);
    const auto& pattern = kPatterns[pending.pattern % kPatterns.size()];
    size_t extra = 0;
    while (extra < 7 && pattern.id_delta[extra + 1] != 0)
        ++extra;
    if (pool.size() + extra > kMaxMovingPool)
        extra = kMaxMovingPool - pool.size();

    const size_t base_dest = pool.size();
    pool.resize(pool.size() + extra);

    for (size_t i = 0; i <= extra; ++i) {
        MovingObject& frag_obj = (i == 0) ? pool[index] : pool[base_dest + i - 1];
        const unsigned frag_id = std::min<unsigned>(
            src.id + pattern.id_delta[i],
            unsigned(track.object_descriptors.empty() ? 0 : track.object_descriptors.size() - 1));
        const int side = pattern.side[i];
        const int vertical = pattern.vertical[i];
        const int sprite_h = track.object_descriptors.empty() ? 16
                                                              : track.object_descriptors[frag_id].sprite_height;

        Fragment frag{};
        frag.height_limit = int16_t(sprite_h >> 1);
        frag.origin_height = int16_t(src.height + vertical);
        frag.bounces_left = 4;
        frag.visible_ticks = uint8_t(8 + i);

        const int toward_center = side < 0 ? side : -side;
        const int64_t forward = int64_t(pending.impact_speed) * 50 +
                                int64_t(toward_center) * 0x20000 +
                                int64_t(vertical) * 0x40000;
        frag.forward_motion = forward < 0 ? 0 : int32_t(std::min<int64_t>(forward, std::numeric_limits<int32_t>::max()));
        int32_t spread = int32_t(((index + i) * 3u & 0xfu) << 16);
        if ((8 - i) & 1)
            spread = -spread;
        frag.lateral_motion = int32_t(side + (vertical >> 1)) * 0x40000 + spread;
        frag.arc_span = uint8_t((((index + i) * 11u) & 0x3fu) + 0x3fu);
        frag.arc_frame = 0;

        frag_obj = MovingObject{};
        frag_obj.id = frag_id;
        frag_obj.lateral = src.lateral + side;
        frag_obj.height = src.height + vertical;
        frag_obj.distance = src.distance;
        frag_obj.owner_car = src.owner_car;
        frag_obj.state = frag;
        frag_obj.alive = true;
    }
}

void update_fragment(MovingObject& obj, Fragment& frag, int track_len)
{
    if (frag.bounces_left == 0) {
        obj.state = IdleProp{};
        obj.alive = false;
        return;
    }
    move_with_drag(obj, frag, 0x80000, track_len);
    const int32_t half_span = frag.arc_span >> 1;
    const int32_t frame = int32_t(frag.arc_frame++) - half_span;
    int16_t h = int16_t(frag.origin_height + ((frame * frame) >> 4) - ((half_span * half_span) >> 4));
    const int16_t limit = int16_t(-frag.height_limit);
    if (h >= limit) {
        h = limit;
        frag.origin_height = int16_t(limit - 1);
        --frag.bounces_left;
        frag.arc_frame = 0;
        frag.arc_span >>= 1;
    }
    obj.height = h;

    uint8_t visible = uint8_t(frag.visible_ticks - 1u);
    if (int8_t(visible - frag.hidden_ticks) < 0) {
        obj.height = 0x4000;
        visible = 16;
        ++frag.hidden_ticks;
        if (int8_t(frag.hidden_ticks) >= 16)
            --frag.hidden_ticks;
    }
    frag.visible_ticks = visible;
}

void update_sliding(MovingObject& obj, SlidingHazard& hazard, const TrackData& track)
{
    obj.lateral += (hazard.target_lateral - obj.lateral) >> 4;
    hazard.vertical_speed += (1 << 14);
    const int16_t rise = int16_t(hazard.vertical_speed >> 16);
    if (int16_t(obj.height + hazard.half_height) < 0)
        obj.height = int16_t(obj.height + rise);

    const int row_idx = wrap_distance(obj.distance, track.length()) / section;
    const Surface surf = track.surface_at(track.segment_at(row_idx), double(obj.lateral));
    if (surf.type == 2) {
        obj.height = int16_t(obj.height + rise);
        if (int16_t(obj.height) >= 50) {
            obj.state = ShatterPending{0, 0};
        }
    } else if (int16_t(obj.height + hazard.half_height) > 0) {
        obj.height = int16_t(-hazard.half_height);
    }
}

void emit_effect(size_t index, RaceSimulation& sim)
{
    auto& pool = sim.moving_objects;
    if (pool.size() + 5 > kMaxMovingPool)
        return;
    const MovingObject src = pool[index];
    const unsigned base_id = sim.track.effect_base() + 6u;
    const size_t base_dest = pool.size();
    pool.resize(pool.size() + 5);

    for (size_t i = 0; i < 6; ++i) {
        MovingObject& fx_obj = (i == 0) ? pool[index] : pool[base_dest + i - 1];
        const auto& path = kEffectFrames[i];
        ExplosionFx fx{};
        fx.origin_lateral = int16_t(src.lateral);
        fx.origin_height = int16_t(src.height);
        fx.slot = uint8_t(i);
        fx.frames_left = 4;
        fx.anim_half = 0;
        fx.frame_ticks = path.ticks;

        fx_obj = MovingObject{};
        fx_obj.id = base_id;
        fx_obj.lateral = src.lateral + path.xy[0][0];
        fx_obj.height = src.height + path.xy[0][1];
        fx_obj.distance = src.distance;
        fx_obj.owner_car = src.owner_car;
        fx_obj.state = fx;
        fx_obj.alive = true;
    }

    RaceEvent ev{};
    ev.kind = RaceEventKind::bomb_explode;
    ev.tick = sim.race.ticks;
    ev.id = base_id;
    ev.distance = src.distance;
    ev.lateral = src.lateral;
    ev.attacker = src.owner_car;
    ev.flag = true;
    sim.events.push_back(ev);
}

void update_homing(size_t index, RaceSimulation& sim)
{
    auto& homing = std::get<HomingProjectile>(sim.moving_objects[index].state);
    if (homing.gap <= 0) {
        emit_effect(index, sim);
        return;
    }
    MovingObject& obj = sim.moving_objects[index];
    const int track_len = sim.track.length();
    homing.gap -= 4;
    if (homing.target_car < 0) {
        obj.distance = wrap_distance(obj.distance + 4, track_len);
    } else {
        obj.distance = wrap_distance(int(std::floor(sim.field[homing.target_car].progress)) - homing.gap, track_len);
    }
    const int32_t half_span = homing.initial_gap >> 1;
    const int32_t frame = homing.gap - half_span;
    const int32_t arc = (half_span * half_span - frame * frame) >> 7;
    obj.height = int(homing.origin_height) - arc;
}

void update_wave(MovingObject& obj, WaveMine& mine)
{
    const int32_t offset = int32_t(mine.wave_phase & 0x3ffu) - 0x200;
    int32_t rise = (offset * offset) / 0x8000;
    if (int16_t(mine.wave_phase) > 0x3ff)
        rise = 16 - rise;
    obj.height = int(mine.base_height) + rise;
    mine.wave_phase = uint16_t((mine.wave_phase + 64u) & 0x7ffu);
    if (mine.triggered)
        obj.alive = false;
}

void update_effect(MovingObject& obj, ExplosionFx& fx, const TrackData& track)
{
    int8_t rem = int8_t(int(fx.frame_ticks) - 1);
    if (rem < 0) {
        rem = int8_t(kEffectFrames[fx.slot].ticks);
        fx.anim_half ^= 1u;
        if (!fx.anim_half) {
            if (--fx.frames_left == 0) {
                obj.alive = false;
                return;
            }
            const size_t step_idx = 4u - size_t(fx.frames_left);
            const auto& xy = kEffectFrames[fx.slot].xy[step_idx];
            obj.lateral = int(fx.origin_lateral) + xy[0];
            obj.height = int(fx.origin_height) + xy[1];
        }
    }
    fx.frame_ticks = uint8_t(rem);
    obj.id = track.effect_base() + 6u + fx.anim_half;
}
}  // namespace

void step_moving_objects(RaceSimulation& sim)
{
    const int track_len = sim.track.length();
    const size_t initial_count = sim.moving_objects.size();
    for (size_t i = 0; i < initial_count; ++i) {
        MovingObject& obj = sim.moving_objects[i];
        if (!obj.alive) continue;
        if (std::holds_alternative<ShatterPending>(obj.state)) {
            split_object(i, sim.moving_objects, sim.track);
        } else if (std::holds_alternative<HomingProjectile>(obj.state)) {
            update_homing(i, sim);
        } else if (auto* prop = std::get_if<DriftingProp>(&obj.state)) {
            update_drifting(obj, *prop, track_len);
        } else if (auto* frag = std::get_if<Fragment>(&obj.state)) {
            update_fragment(obj, *frag, track_len);
        } else if (auto* hazard = std::get_if<SlidingHazard>(&obj.state)) {
            update_sliding(obj, *hazard, sim.track);
        } else if (auto* mine = std::get_if<WaveMine>(&obj.state)) {
            update_wave(obj, *mine);
        } else if (auto* fx = std::get_if<ExplosionFx>(&obj.state)) {
            update_effect(obj, *fx, sim.track);
        }
    }
    sim.moving_objects.erase(
        std::remove_if(sim.moving_objects.begin(), sim.moving_objects.end(),
                       [](const MovingObject& o) { return !o.alive; }),
        sim.moving_objects.end());
}

}  // namespace road
