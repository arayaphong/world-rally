#include "require.h"
#include "road.h"
#include "road_progress.h"

void test_lap_and_best_lap()
{
    road::CarField field{};
    road::RaceProgress race;
    constexpr int len = 1000;
    auto& car = field[0];
    const auto& timing = car.timing;
    const auto tick = [&] { return race.update_laps(field, 0, len); };

    // Advance across start line (lap 0 -> 1): race_ticks starts at 0, best_lap stays 0.
    car.progress = len + 10.0;
    tick();
    require(timing.lap == 1, "expected lap 1 after crossing start");
    require(timing.race_ticks == 0 && timing.lap_ticks == 0,
            "race_ticks/lap_ticks start at 0 on crossing 0->1");
    require(timing.best_lap == 0, "best_lap must stay 0 after lap 0->1");

    // Simulate 100 ticks in lap 1, then cross to lap 2.
    for (int t = 0; t < 100; ++t) tick();
    require(timing.race_ticks == 100 && timing.lap_ticks == 100, "lap 1 ticks == 100");
    car.progress = len * 2.0 + 10.0;
    tick();
    require(timing.lap == 2, "expected lap 2");
    require(timing.best_lap == 101 && timing.lap_ticks == 0 && timing.race_ticks == 101,
            "best_lap recorded on 1->2");

    // Simulate slower lap (150 ticks), best_lap must remain 101.
    for (int t = 0; t < 150; ++t) tick();
    car.progress = len * 3.0 + 10.0;
    tick();
    require(timing.lap == 3 && timing.best_lap == 101, "slower lap must not overwrite best_lap");

    // Simulate faster lap (80 ticks), best_lap must update to 81.
    for (int t = 0; t < 80; ++t) tick();
    car.progress = len * 4.0 + 10.0;
    tick();
    require(timing.lap == 4 && timing.best_lap == 81, "faster lap must update best_lap");

    // Finish line (4 -> 5) and extra crossing (5 -> 6): finish_rank assigned once, race_ticks frozen.
    for (int t = 0; t < 90; ++t) tick();
    car.progress = len * 5.0 + 10.0;
    tick();
    const uint32_t frozen_total = timing.race_ticks;
    require(timing.finish_rank == 0 && timing.best_lap == 81, "finish rank 0 and best lap preserved");
    for (int t = 0; t < 20; ++t) tick();
    car.progress = len * 6.0 + 10.0;
    tick();
    require(timing.finish_rank == 0 && timing.race_ticks == frozen_total && timing.best_lap == 81,
            "extra lap crossing after finish must not overwrite finish_rank, race_ticks, or best_lap");
}

void test_same_tick_finish()
{
    road::CarField field{};
    road::RaceProgress race;
    constexpr int player = 5;
    race.elapsed = road::RaceProgress::kTimeoutTicks;
    for (int i : {1, 3, player}) {
        field[i].timing.lap = race.lap_limit;
        field[i].progress = 5001.0 + i;
        field[i].items.last_bonus = 123;
    }
    field[2].items.last_bonus = 456;
    require(race.update_laps(field, player, 1000), "player lap crossing");
    require(field[1].timing.finish_rank == 0 && field[3].timing.finish_rank == 1 &&
            field[player].timing.finish_rank == 2 && race.player_rank == 3,
            "same-tick finish uses grid order even when player travels farthest");
    require(field[1].items.last_bonus == UINT32_MAX && field[player].items.last_bonus == UINT32_MAX &&
            field[2].items.last_bonus == 456, "only crossing cars can collect the same bonus again");
    race.evaluate_finish_gate(field, player, true);
    require(!race.finished(), "demo ignores the three-car gate");
    race.evaluate_finish_gate(field, player, false);
    require(race.finish == road::RaceFinish::completed, "ranked finish takes precedence over timeout");
    require(!race.update_laps(field, player, 1000) && field[player].timing.total_ticks() == 1,
            "same position must not repeat a crossing or advance final time");
}

void test_running_order()
{
    road::CarField field{};
    for (int i = 0; i < road::cars; ++i) field[i].progress = i % 3 * 100.;
    const auto order = road::running_order(field);
    // Cars at the same distance keep the order of the grid.
    require(order == road::RunningOrder{2, 5, 1, 4, 7, 0, 3, 6}, "the farthest car is first");
    for (int i = 0; i < road::cars; ++i) require(order[road::place_in(order, i)] == i, "place of each car");
}

void test_distances()
{
    road::TrackData track;
    track.rows.resize(100);
    const double length = track.length();
    require(length == 6400 && track.wrap_row(-1) == 99 && track.wrap_row(100) == 0 && track.wrap_distance(-1) == 6399,
            "a row or a distance before the start is at the end of the lap");
    require(road::row_of(-1) == -1 && road::row_of(63.9) == 0 && road::row_of(64) == 1, "rows begin at each 64 units");
    // One car has just crossed the line, the other is a lap ahead and near the line.
    require(track.way_ahead(length - 10, 20) == 30 && track.way_ahead(20, 2 * length - 10) == length - 30, "way ahead");
    require(track.shortest_way(20, 2 * length - 10) == -30 && track.shortest_way(length - 10, 20) == 30, "shortest way");
}

static_assert(road::fixed_mul(0x18000, -0x20000) == -0x30000 && road::fixed_mul(-1, 1) == -1); // rounds down
static_assert(road::to_fixed(-1.5) == -0x18000 && road::from_fixed(0x18000) == 1.5);

int main()
{
    test_lap_and_best_lap();
    test_same_tick_finish();
    test_running_order();
    test_distances();
}
