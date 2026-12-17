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

void move_with_drag(MovingObject& obj, int32_t forward_limit, int track_len)
{
    const int32_t lateral_step = obj.lateral_motion >> 5;
    int32_t forward_step = obj.forward_motion >> 5;
    if (forward_step > forward_limit)
        forward_step = forward_limit;
    obj.lateral_motion -= lateral_step;
    obj.forward_motion -= forward_step;

    const int64_t lat_fp = (int64_t(obj.lateral) << 16) | obj.lateral_fraction;
    const int64_t next_lat = lat_fp + lateral_step;
    obj.lateral = int(next_lat >> 16);
    obj.lateral_fraction = uint16_t(next_lat & 0xffff);

    const uint32_t frac = uint32_t(obj.forward_fraction) + uint32_t(uint16_t(forward_step & 0xffff));
    obj.forward_fraction = uint16_t(frac & 0xffff);
    obj.distance = wrap_distance(obj.distance + (forward_step >> 16) + int(frac >> 16), track_len);
}

void update_drifting(MovingObject& obj, int track_len)
{
    if (obj.forward_motion < 0x8000) {
        obj.type = 0xff;
        obj.param = 0xff;
    }
    move_with_drag(obj, std::numeric_limits<int32_t>::max(), track_len);
}

void split_object(size_t index, std::vector<MovingObject>& pool, const TrackData& track)
{
    const MovingObject src = pool[index];
    const auto& pattern = kPatterns[src.param % kPatterns.size()];
    size_t extra = 0;
    while (extra < 7 && pattern.id_delta[extra + 1] != 0)
        ++extra;
    if (pool.size() + extra > kMaxMovingPool)
        extra = kMaxMovingPool - pool.size();

    const size_t base_dest = pool.size();
    pool.resize(pool.size() + extra);

    for (size_t i = 0; i <= extra; ++i) {
        MovingObject& frag = (i == 0) ? pool[index] : pool[base_dest + i - 1];
        const unsigned frag_id = std::min<unsigned>(
            src.id + pattern.id_delta[i],
            unsigned(track.object_descriptors.empty() ? 0 : track.object_descriptors.size() - 1));
        const int side = pattern.side[i];
        const int vertical = pattern.vertical[i];
        const int sprite_h = track.object_descriptors.empty() ? 16
                                                              : track.object_descriptors[frag_id].sprite_height;

        frag = MovingObject{};
        frag.id = frag_id;
        frag.height_limit = int16_t(sprite_h >> 1);
        frag.lateral = src.lateral + side;
        frag.height = src.height + vertical;
        frag.origin_height = int16_t(frag.height);
        frag.distance = src.distance;
        frag.type = 2;
        frag.param = 4;
        frag.visible_ticks = uint8_t(8 + i);

        const int toward_center = side < 0 ? side : -side;
        const int64_t forward = int64_t(src.lateral_motion) * 50 +
                                int64_t(toward_center) * 0x20000 +
                                int64_t(vertical) * 0x40000;
        frag.forward_motion = forward < 0 ? 0 : int32_t(std::min<int64_t>(forward, std::numeric_limits<int32_t>::max()));
        int32_t spread = int32_t(((index + i) * 3u & 0xfu) << 16);
        if ((8 - i) & 1)
            spread = -spread;
        frag.lateral_motion = int32_t(side + (vertical >> 1)) * 0x40000 + spread;
        frag.arc_span = uint8_t((((index + i) * 11u) & 0x3fu) + 0x3fu);
        frag.arc_frame = 0;
        frag.alive = true;
    }
}

void update_fragment(MovingObject& obj, int track_len)
{
    if (obj.param == 0) {
        obj.type = 0xff;
        obj.param = 0xff;
        obj.alive = false;
        return;
    }
    move_with_drag(obj, 0x80000, track_len);
    const int32_t half_span = obj.arc_span >> 1;
    const int32_t frame = int32_t(obj.arc_frame++) - half_span;
    int16_t h = int16_t(obj.origin_height + ((frame * frame) >> 4) - ((half_span * half_span) >> 4));
    const int16_t limit = int16_t(-obj.height_limit);
    if (h >= limit) {
        h = limit;
        obj.origin_height = int16_t(limit - 1);
        --obj.param;
        obj.arc_frame = 0;
        obj.arc_span >>= 1;
    }
    obj.height = h;

    uint8_t visible = uint8_t(obj.visible_ticks - 1u);
    if (int8_t(visible - obj.hidden_ticks) < 0) {
        obj.height = 0x4000;
        visible = 16;
        ++obj.hidden_ticks;
        if (int8_t(obj.hidden_ticks) >= 16)
            --obj.hidden_ticks;
    }
    obj.visible_ticks = visible;
}

void update_sliding(MovingObject& obj, const TrackData& track)
{
    obj.lateral += (obj.target_lateral - obj.lateral) >> 4;
    obj.lateral_motion += (1 << 14);
    const int16_t rise = int16_t(obj.lateral_motion >> 16);
    if (int16_t(obj.height + obj.half_height) < 0)
        obj.height = int16_t(obj.height + rise);

    const int row_idx = wrap_distance(obj.distance, track.length()) / section;
    const Surface surf = track.surface_at(track.segment_at(row_idx), double(obj.lateral));
    if (surf.type == 2) {
        obj.height = int16_t(obj.height + rise);
        if (int16_t(obj.height) >= 50) {
            obj.lateral_motion = 0;
            obj.type = 1;
            obj.param = 0;
        }
    } else if (int16_t(obj.height + obj.half_height) > 0) {
        obj.height = int16_t(-obj.half_height);
    }
}

void emit_effect(size_t index, std::vector<MovingObject>& pool, const TrackData& track)
{
    if (pool.size() + 5 > kMaxMovingPool)
        return;
    const MovingObject src = pool[index];
    const unsigned base_id = track.effect_base() + 6u;
    const size_t base_dest = pool.size();
    pool.resize(pool.size() + 5);

    for (size_t i = 0; i < 6; ++i) {
        MovingObject& fx = (i == 0) ? pool[index] : pool[base_dest + i - 1];
        const auto& path = kEffectFrames[i];
        fx = MovingObject{};
        fx.id = base_id;
        fx.type = 6;
        fx.param = path.ticks;
        fx.effect_slot = uint8_t(i);
        fx.effect_origin_lat = int16_t(src.lateral);
        fx.effect_origin_h = int16_t(src.height);
        fx.lateral = src.lateral + path.xy[0][0];
        fx.height = src.height + path.xy[0][1];
        fx.distance = src.distance;
        fx.frames_left = 4;
        fx.anim_half = 0;
        fx.frame_ticks = path.ticks;
        fx.alive = true;
    }
}

void update_homing(size_t index, RaceSimulation& sim)
{
    MovingObject& obj = sim.moving_objects[index];
    if (obj.gap <= 0) {
        emit_effect(index, sim.moving_objects, sim.track);
        return;
    }
    const int track_len = sim.track.length();
    obj.gap -= 4;
    if (obj.target_car < 0) {
        obj.distance = wrap_distance(obj.distance + 4, track_len);
    } else {
        obj.distance = wrap_distance(int(std::floor(sim.field[obj.target_car].progress)) - obj.gap, track_len);
    }
    const int32_t half_span = obj.lateral_motion >> 1;
    const int32_t frame = obj.gap - half_span;
    const int32_t arc = (half_span * half_span - frame * frame) >> 7;
    obj.height = int(obj.origin_height) - arc;
}

void update_wave(MovingObject& obj)
{
    const int32_t offset = int32_t(obj.wave_phase & 0x3ffu) - 0x200;
    int32_t rise = (offset * offset) / 0x8000;
    if (int16_t(obj.wave_phase) > 0x3ff)
        rise = 16 - rise;
    obj.height = int(obj.base_height) + rise;
    obj.wave_phase = uint16_t((obj.wave_phase + 64u) & 0x7ffu);
    if (obj.param != 0)
        obj.alive = false;
}

void update_effect(MovingObject& obj, const TrackData& track)
{
    int8_t rem = int8_t(int(obj.frame_ticks) - 1);
    if (rem < 0) {
        rem = int8_t(kEffectFrames[obj.effect_slot].ticks);
        obj.anim_half ^= 1u;
        if (!obj.anim_half) {
            if (--obj.frames_left == 0) {
                obj.alive = false;
                return;
            }
            const size_t step_idx = 4u - size_t(obj.frames_left);
            const auto& xy = kEffectFrames[obj.effect_slot].xy[step_idx];
            obj.lateral = int(obj.effect_origin_lat) + xy[0];
            obj.height = int(obj.effect_origin_h) + xy[1];
        }
    }
    obj.frame_ticks = uint8_t(rem);
    obj.id = track.effect_base() + 6u + obj.anim_half;
}
}  // namespace

void step_moving_objects(RaceSimulation& sim)
{
    const int track_len = sim.track.length();
    const size_t initial_count = sim.moving_objects.size();
    for (size_t i = 0; i < initial_count; ++i) {
        MovingObject& obj = sim.moving_objects[i];
        if (!obj.alive) continue;
        switch (obj.type) {
        case 0:
            update_drifting(obj, track_len);
            break;
        case 1:
            split_object(i, sim.moving_objects, sim.track);
            break;
        case 2:
            update_fragment(obj, track_len);
            break;
        case 3:
            update_sliding(obj, sim.track);
            break;
        case 4:
            update_homing(i, sim);
            break;
        case 5:
            update_wave(obj);
            break;
        case 6:
            update_effect(obj, sim.track);
            break;
        default:
            break;
        }
    }
    sim.moving_objects.erase(
        std::remove_if(sim.moving_objects.begin(), sim.moving_objects.end(),
                       [](const MovingObject& o) { return !o.alive; }),
        sim.moving_objects.end());
}

}  // namespace road
