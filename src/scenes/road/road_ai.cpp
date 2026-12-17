#include "road_ai.h"
#include "road_sim_physics.h"
#include <algorithm>
#include <array>
#include <cmath>
#include <numeric>

namespace road {
namespace {

// ROAD.EXE LE 0x5c9e8 (opponent defensive/blocking tactics per course slot).
constexpr std::array<uint8_t, 20> kCourseTactics{{
    0, 0, 0, 0, 0,
    1, 1, 1, 1, 1,
    1, 1, 1, 1, 1,
    1, 1, 1, 1, 1,
}};

// ROAD.EXE LE 0x5ca00 (lead opponent base pace per course slot).
constexpr std::array<uint32_t, 20> kCoursePace{{
    0x57000, 0x66000, 0x5c000, 0x58000, 0,
    0x5e000, 0x5d000, 0x5c000, 0x5d000, 0,
    0x5f000, 0x5f000, 0x5e000, 0x5e000, 0,
    0x60000, 0x5e000, 0x60000, 0x60000, 0,
}};

// ROAD.EXE LE 0x5cac5 (lead time/distance factor per course slot).
constexpr std::array<uint32_t, 20> kCoursePaceFactor{{
    0x1ea, 0x15e, 0x15e, 0x15e, 0,
    0xd2,  0x15e, 0x348, 0xd2,  0,
    0x8c,  0x8c,  0x8c,  0x46,  0,
    0x0,   0x0,   0x8c,  0x8c,  0,
}};

// ROAD.EXE LE 0x5ca50 (grid-rank pace drops across the 7 AI opponents).
constexpr std::array<uint32_t, 7> kPaceDrops{{
    0x2d00, 0x2400, 0x1f00, 0x3000, 0x2600, 0x3100, 0x2100,
}};

unsigned course_table_index(uint32_t course_id)
{
    const uint32_t z = std::clamp<uint32_t>(course_id, 1, 16) - 1;
    return (z / 4u) * 5u + (z % 4u);
}

std::array<int, cars> sorted_order(const RaceSimulation& sim)
{
    std::array<int, cars> order{};
    std::iota(order.begin(), order.end(), 0);
    std::sort(order.begin(), order.end(), [&](int a, int b) {
        return sim.field[a].progress > sim.field[b].progress;
    });
    return order;
}

}  // namespace

void init_opponents(RaceSimulation& sim)
{
    const unsigned idx = course_table_index(sim.track.course_id);
    sim.ai_tactics = kCourseTactics[idx];
    sim.ai_pace_factor = kCoursePaceFactor[idx];

    const int normal_laps = (sim.track.course_id == WRF_COURSE_SCOTLAND) ? 4 : 5;
    uint32_t pace = kCoursePace[idx];
    if (sim.limit < normal_laps) {
        pace -= 0x8000u;
    }

    size_t drop_idx = 0;
    for (int i = 0; i < cars; ++i) {
        Car& car = sim.field[i];
        car.ai_weave = 0;
        car.ai_weave_dir = (i % 2) ? -1 : 1;
        if (!sim.demo_mode && i == sim.player) {
            car.ai_base_pace = 0;
            car.ai_live_pace = 0;
            continue;
        }
        car.ai_base_pace = pace;
        car.ai_live_pace = pace;
        if (drop_idx < kPaceDrops.size()) {
            pace -= kPaceDrops[drop_idx++];
        }
    }
}

void update_opponents_pace(RaceSimulation& sim)
{
    const uint32_t origin = uint32_t(sim.track.length() - 1000);
    const int32_t elapsed = sim.ticks;
    const uint32_t factor = sim.ai_pace_factor;

    for (int i = 0; i < cars; ++i) {
        if (!sim.demo_mode && i == sim.player) {
            continue;
        }
        Car& car = sim.field[i];
        const uint32_t grid_distance = uint32_t(cars - 1 - i) * 64u;
        const int64_t product = int64_t(int32_t(car.ai_base_pace)) * int64_t(elapsed);
        const uint32_t predicted = origin + grid_distance +
                                   uint32_t(uint64_t(product) >> 16) +
                                   uint32_t((uint64_t(factor) * car.ai_base_pace) >> 16);
        const int32_t actual = int32_t(std::floor(car.progress));
        const int64_t diff = int64_t(int32_t(predicted)) - int64_t(actual);
        const int32_t correction = int32_t(std::clamp<int64_t>(diff * 1024, -0x20000, 0x20000));
        int32_t pace = int32_t(car.ai_base_pace) + correction;
        if (pace < 0x30000) {
            pace = 0x30000;
        }
        if (sim.finished) {
            pace += 0x50000;
        }
        car.ai_live_pace = uint32_t(pace);
    }
}

uint32_t ai_input(const RaceSimulation& sim, int index)
{
    const Car& car = sim.field[index];
    uint32_t flags = kAccelerate;

    const double check_pos = car.progress + (car.speed >= 0x78000u ? 64.0 : 0.0);
    if (sim.track.segment_at(int(std::floor(check_pos / section))).ai_jump) {
        flags |= kJump;
    }

    const int track_len = sim.track.length();
    const size_t desc_count = sim.track.object_descriptors.size();
    for (const MovingObject& obj : sim.moving_objects) {
        if (!obj.alive || obj.id >= desc_count) {
            continue;
        }
        if (sim.track.object_descriptors[obj.id].kind != 4) {
            continue;
        }
        double rel = std::fmod(double(obj.distance) - std::floor(car.progress), double(track_len));
        if (rel < 0.0) {
            rel += track_len;
        }
        if (rel >= 8.0 && rel <= 200.0 && std::abs(double(obj.lateral) - car.lateral) <= 57.0) {
            flags |= kJump;
            break;
        }
    }
    return flags;
}

double ai_lateral_step(RaceSimulation& sim, int index, uint32_t speed_limit)
{
    Car& car = sim.field[index];
    const int row_idx = int(std::floor(car.progress / section));
    const int sub = int(std::floor(car.progress)) & 63;
    const int32_t cur = sim.track.segment_at(row_idx).recovery_lateral;
    const int32_t nxt = sim.track.segment_at(row_idx + 1).recovery_lateral;
    int32_t target = cur + ((nxt - cur) * sub) / 64;

    const auto order = sorted_order(sim);
    size_t pos = 0;
    while (pos < order.size() && order[pos] != index) {
        ++pos;
    }

    if (target == 0) {
        if (pos > 0) {
            const int ahead_idx = order[pos - 1];
            const Car& ahead = sim.field[ahead_idx];
            if (ahead.progress - car.progress <= 150.0 &&
                car.ai_base_pace >= ahead.ai_base_pace &&
                (sim.ai_tactics != 0 || ahead_idx != sim.player)) {
                target = 250;
            }
        }
        if (pos + 1 < order.size()) {
            const int behind_idx = order[pos + 1];
            const Car& behind = sim.field[behind_idx];
            if (car.progress - behind.progress <= 40.0 &&
                car.ai_base_pace >= behind.ai_base_pace &&
                (sim.ai_tactics != 0 || behind_idx != sim.player)) {
                target = 250;
            }
        }
        const uint32_t course_parity = ((std::clamp<uint32_t>(sim.track.course_id, 1, 16) - 1) % 4u) & 1u;
        if (((unsigned(car.id) ^ course_parity) & 1u) != 0) {
            target = -target;
        }
    }

    if (sim.ai_tactics != 0) {
        int weave = int(car.ai_weave);
        if (pos + 1 < order.size() && order[pos + 1] == sim.player &&
            (car.progress - sim.field[sim.player].progress) < 200.0) {
            weave += int(car.ai_weave_dir) * 2;
            if (weave > 250) {
                weave = 250;
                car.ai_weave_dir = -car.ai_weave_dir;
            } else if (weave < -250) {
                weave = -250;
                car.ai_weave_dir = -car.ai_weave_dir;
            }
        } else {
            if (weave >= 2) {
                weave -= 2;
            } else if (weave <= -2) {
                weave += 2;
            } else {
                weave = 0;
            }
        }
        car.ai_weave = int16_t(weave);
        if (target == 0) {
            target += car.ai_weave;
        }
    }

    const double max_step = speed_limit > 0 ? (8.0 * double(car.speed) / double(speed_limit)) : 0.0;
    return std::clamp(double(target) - car.lateral, -max_step, max_step);
}

}  // namespace road
