#include "road_ai.h"
#include "road_collision.h"
#include "road_weapons.h"

#include <algorithm>
#include <cmath>
#include <limits>
#include <optional>

namespace road {
namespace {

constexpr int passing_lane = 250;                       // from the middle of the road, and the widest weave
constexpr int weave_step = 2;
constexpr int rows_in_sight = 4;
constexpr double farthest_in_sight = 192;
constexpr int half_width_needed = car_half_width + 16;  // to pass an obstacle
constexpr int passing_gap = half_width_needed + 12;     // that the car takes when it does
constexpr int road_edge = 360;

double longest_step(const Car& car, std::uint32_t speed_limit)
{
    return speed_limit > 0 ? 8. * car.speed / speed_limit : 0;
}

double step_to(double target, const Car& car, std::uint32_t speed_limit)
{
    const double longest = longest_step(car, speed_limit);
    return std::clamp(target - car.lateral, -longest, longest);
}

int racing_line(const TrackData& track, double progress)
{
    const int row = row_of(progress);
    const int here = track.segment_at(row).recovery_lateral, next = track.segment_at(row + 1).recovery_lateral;
    return here + (next - here) * wrap(floor_to_int(progress), section) / section;
}

// A rival leaves the middle of the road to pass a car that is not faster, or to let it go by.
// On some courses it does not do that for the player.
bool wants_to_pass(const RaceSimulation& sim, const Car& car, const RunningOrder& order, std::size_t place)
{
    const auto close = [&](int other, double gap, double longest_gap) {
        return gap <= longest_gap && car.ai_base_pace >= sim.field[other].ai_base_pace &&
               (sim.track.ai.tactics != 0 || other != sim.player);
    };
    return (place > 0 && close(order[place - 1], sim.field[order[place - 1]].progress - car.progress, 150)) ||
           (place + 1 < order.size() &&
            close(order[place + 1], car.progress - sim.field[order[place + 1]].progress, 40));
}

int side_of(const RaceSimulation& sim, const Car& car)
{
    return (static_cast<unsigned>(car.id) + sim.track.course_id - 1) % 2 ? -1 : 1;
}

// Swing from side to side while the player is right behind, and go back to the middle after that.
void weave(Car& car, bool player_behind)
{
    if (!player_behind) {
        car.ai_weave -= std::clamp(car.ai_weave, -weave_step, weave_step);
        return;
    }
    car.ai_weave += car.ai_weave_dir * weave_step;
    if (std::abs(car.ai_weave) > passing_lane) {
        car.ai_weave = std::clamp(car.ai_weave, -passing_lane, passing_lane);
        car.ai_weave_dir = -car.ai_weave_dir;
    }
}

double way_around(const Obstacle& obstacle, const Car& car)
{
    const int left = obstacle.left - passing_gap, right = obstacle.right + passing_gap;
    const bool left_open = left >= -road_edge, right_open = right <= road_edge;
    if (left_open && right_open)
        return std::abs(car.lateral - left) <= std::abs(right - car.lateral) ? left : right;
    return left_open ? left : right_open ? right : 0;
}

// Go through what the car could touch, with the distance to its near side.
template <typename Visit>
void visit_ahead(const TrackData& track, const Car& car, Visit visit)
{
    const double bottom = track.elevation_at(car.progress) - from_fixed(car.effective_height());
    const int first_row = row_of(car.progress);
    for (int row = first_row; row < first_row + rows_in_sight; ++row) {
        const auto& obstacles = track.obstacles[track.segment_at(row).group];
        for (std::size_t i = 0; i < obstacles.size(); ++i) {
            const Obstacle& obstacle = obstacles[i];
            const double near = row * section + obstacle.near - car.progress;
            const double far = row * section + obstacle.far - car.progress;
            if (far >= 0 && near <= farthest_in_sight && car_reaches(bottom, obstacle.top, obstacle.bottom))
                visit(obstacle, near, bonus_box_id(track.wrap_row(row), i));
        }
    }
}

// Where to steer because of the nearest obstacle in the way, or else because of the nearest bonus box.
std::optional<double> target_ahead(const TrackData& track, const Car& car)
{
    constexpr double nowhere = std::numeric_limits<double>::infinity();
    double nearest_obstacle = nowhere, nearest_box = nowhere;
    std::optional<double> around, to_box;
    visit_ahead(track, car, [&](const Obstacle& obstacle, double near, std::uint32_t box) {
        if (obstacle.kind == ObjectKind::solid || obstacle.kind == ObjectKind::wall) {
            if (near < nearest_obstacle && car.lateral > obstacle.left - half_width_needed &&
                car.lateral < obstacle.right + half_width_needed) {
                nearest_obstacle = near;
                around = way_around(obstacle, car);
            }
        } else if (obstacle.kind == ObjectKind::bonus_box && car.items.selector == WeaponSelector::none) {
            const double middle = (obstacle.left + obstacle.right) / 2.;
            if (near < nearest_box && near >= 12 && box != car.items.last_bonus &&
                std::abs(middle - car.lateral) <= 140) {
                nearest_box = near;
                to_box = middle;
            }
        }
    });
    return around ? around : to_box;
}

}  // namespace

double ai_lateral_step(RaceSimulation& sim, int index, std::uint32_t speed_limit)
{
    Car& car = sim.field[index];
    const auto order = running_order(sim.field);
    const std::size_t place = place_in(order, index);

    int target = racing_line(sim.track, car.progress);
    if (target == 0 && wants_to_pass(sim, car, order, place)) target = passing_lane * side_of(sim, car);
    if (sim.track.ai.tactics != 0) {
        const bool player_behind = place + 1 < order.size() && order[place + 1] == sim.player &&
                                   car.progress - sim.field[sim.player].progress < 200;
        weave(car, player_behind);
        if (target == 0) target = car.ai_weave;
    }
    return step_to(target, car, speed_limit);
}

double ai_steering_step(RaceSimulation& sim, int index, std::uint32_t speed_limit)
{
    // The lane comes first, because the weave goes on while the car steers around something.
    const double step = ai_lateral_step(sim, index, speed_limit);
    const Car& car = sim.field[index];
    if (car.ai_base_pace == 0 || speed_limit == 0 || car.speed == 0) return step;
    const auto target = target_ahead(sim.track, car);
    return target ? step_to(*target, car, speed_limit) : step;
}

}  // namespace road
