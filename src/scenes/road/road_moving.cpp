#include "road_moving.h"
#include <algorithm>
#include <array>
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
