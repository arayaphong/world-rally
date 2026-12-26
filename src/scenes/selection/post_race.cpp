#include "post_race.h"
#include "course_catalog.h"
#include "high_scores.h"
#include "scene_ids.h"
#include "scene_module.h"
#include "trace.h"
#include <algorithm>
#include <climits>
#include <format>
#include <stdexcept>
#include <string>
#include <string_view>
#include <utility>

namespace wrf::selection {
namespace {
constexpr int rank_ticks = 498, winner_ticks = 358;

constexpr std::array<Name, WRF_RACER_COUNT> driver_names{{{'d', 'e', 'w'}, {'k', 'o', 's'}, {'h', 'a', 'm'}, {'a', 'm', 'b'},
                                                          {'m', 'a', 't'}, {'c', 'h', 'u'}, {'r', 'o', 's'}, {'b', 'a', 'n'}}};
constexpr std::array ordinals{"1st", "2nd", "3rd", "4th", "5th", "6th", "7th", "8th"};

// The name of the player, or that of the driver if there is none.
Name player_name(const wrf_state_v2& state, unsigned driver)
{
    Name name = std::to_array(state.driver_name);
    if (std::ranges::contains(name, '\0')) return driver_names[driver % WRF_RACER_COUNT];
    for (char& c : name) {
        if (c >= 'A' && c <= 'Z') c = char(c - 'A' + 'a');
        if (name_alphabet.find(c) == std::string_view::npos) c = '-';
    }
    return name;
}

Name name_of(const wrf_race_entry_v2& entry, const wrf_state_v2& state)
{
    return entry.is_player ? player_name(state, entry.driver) : driver_names[entry.driver % WRF_RACER_COUNT];
}

bool is_faster(std::uint32_t ticks, const Score& score) { return ticks > 0 && (score.ticks == 0 || ticks < score.ticks); }

// Returns whether the race changed the scores.
bool add_race(CourseScores& scores, const wrf_state_v2& state)
{
    const CourseScores before = scores;
    for (const auto& entry : state.race_result.entries) {
        if (entry.driver >= WRF_RACER_COUNT) continue;
        const Score score{std::uint8_t(entry.driver), name_of(entry, state), entry.total_ticks};
        auto& fastest = scores.fastest;
        const auto place = std::ranges::find_if(fastest, [&](const Score& other) { return is_faster(score.ticks, other); });
        if (entry.finish_rank >= 0 && place != fastest.end()) {
            std::shift_right(place, fastest.end(), 1);
            *place = score;
        }
        if (is_faster(entry.best_lap_ticks, scores.best_lap)) scores.best_lap = {score.driver, score.name, entry.best_lap_ticks};
    }
    return scores != before;
}

bool has_course(std::uint32_t course) { return course >= WRF_COURSE_SCOTLAND && course <= WRF_COURSE_COUNT; }

int course_index(std::uint32_t course)
{
    if (!has_course(course)) throw std::invalid_argument("the race had no course");
    return int(course) - WRF_COURSE_SCOTLAND;
}

// The page can do without this picture.
std::optional<Image> try_picture(const Host& host, const std::string& name)
{
    const auto file = host.try_read(picture_path(name));
    return file ? decode_png(*file) : std::nullopt;
}

int squared_distance(Color a, Color b)
{
    const int r = a.r - b.r, g = a.g - b.g, blue = a.b - b.b;
    return r * r + g * g + blue * blue;
}

// The most similar color of the palette for each color but 0, which stays.
std::array<std::uint8_t, 256> match_colors(const Palette& from, const Palette& to)
{
    std::array<std::uint8_t, 256> matches{};
    for (int color = 1; color < 256; ++color) {
        int nearest = INT_MAX;
        for (int candidate = 1; candidate < 256; ++candidate)
            if (const int distance = squared_distance(from[color], to[candidate]); distance < nearest) {
                nearest = distance;
                matches[color] = std::uint8_t(candidate);
            }
    }
    return matches;
}

wrf_result_v2 leave_for(std::uint32_t scene)
{
    trace("gov_exit next_scene={}", scene);
    return go_to(scene);
}
}  // namespace

ScorePage::ScorePage(Context& context, const wrf_state_v2& state)
{
    HighScores scores = HighScores::load(context.host);
    bool changed = scores.origin != HighScores::Origin::file;
    const auto& race = state.race_result;
    if (race.result_ready && has_course(race.course)) {
        CourseScores& course = scores.courses[course_index(race.course)];
        changed |= add_race(course, state);
        trace("hisort_done course={} top1={} best_lap={} dirty={:d}", race.course, course.fastest[0].ticks, course.best_lap.ticks, changed);
    }
    if (changed) scores.save(context.host);
}

wrf_result_v2 ScorePage::update(wrf_state_v2&) { return go_to(WRF_SCENE_GOV); }

ResultPage::ResultPage(Context& context, const wrf_state_v2& state)
    : context_(context), cup_(course_index(state.course) / stages_per_cup), stage_(course_index(state.course) % stages_per_cup),
      map_(load_picture(context.host, "MAP")), background_(load_picture(context.host, "DRVBCK")),
      small_font_(load_small_font(context.host)), large_font_(load_large_font(context.host))
{
    context.palette = menu_palette(map_);
    load_faces();

    const auto& race = state.race_result;
    if (race.result_ready) {
        std::ranges::copy(race.entries, entries_.begin());
    } else {
        std::ranges::transform(state.grid, entries_.begin(), [](const wrf_grid_entry_v2& car) {
            return wrf_race_entry_v2{.driver = car.driver, .finish_rank = -1, .total_ticks = 0, .best_lap_ticks = 0,
                                     .is_player = car.is_player, .alternate_color = 0};
        });
    }
    driver_ = int(state.grid[WRF_RACER_COUNT - 1].driver % WRF_RACER_COUNT);
    for (const auto& entry : entries_)
        if (entry.is_player) {
            driver_ = int(entry.driver % WRF_RACER_COUNT);
            rank_ = entry.finish_rank;
        }
    passed_ = race.result_ready && race.finish_status != 2 && rank_ >= 0 && rank_ <= 2;
    record_result();
    sort_ranks();

    cup_picture_ = try_picture(context.host, std::format("CUP{}", cup_ + 1));
    driver_picture_ = try_picture(context.host, driver_pictures[driver_]);
    trace("gov_enter course={} player_rank={} stars={} won={:d}", state.course, rank_, context.profile.stars[cup_][stage_], won_);
    context.play_track(12);
    draw(state);
}

void ResultPage::load_faces()
{
    constexpr int size = 16;
    Image faces = load_image(context_.host, "assets/HISCORE/PORT16.png");
    if (faces.width != size || faces.height < size * int{WRF_RACER_COUNT}) throw std::runtime_error("the portraits have another size");
    const auto colors = match_colors(faces.palette, map_.palette);
    for (auto& pixel : faces.pixels) pixel = colors[pixel];
    faces_ = {size, size, faces.height / size, std::move(faces.pixels)};
}

// Keep the best result of the stage and see whether it wins the cup.
void ResultPage::record_result()
{
    Profile& profile = context_.profile;
    auto& best = profile.stars[cup_][stage_];
    const bool was_won = profile.cup_won(cup_);
    if (passed_ && 3 - rank_ > best) {
        best = std::uint8_t(3 - rank_);
        profile.save(context_.host);
    }
    // A better result on any stage can win the cup. Later wins show again after the last stage.
    won_ = profile.cup_won(cup_) && (!was_won || (stage_ == stages_per_cup - 1 && passed_));
}

// The ranked cars in their order, then the player and the others that did not finish.
void ResultPage::sort_ranks()
{
    const auto before = [](const wrf_race_entry_v2& a, const wrf_race_entry_v2& b) {
        if (a.finish_rank >= 0) return b.finish_rank < 0 || a.finish_rank < b.finish_rank;
        return b.finish_rank < 0 && a.is_player && !b.is_player;
    };
    // This exchange also decides the order of equal cars.
    for (std::size_t i = 0; i < entries_.size(); ++i)
        for (std::size_t j = i + 1; j < entries_.size(); ++j)
            if (before(entries_[j], entries_[i])) std::swap(entries_[i], entries_[j]);
}

wrf_result_v2 ResultPage::update(wrf_state_v2& state)
{
    while (const auto key = context_.next_press()) {
        const bool confirm = key == WRF_KEY_ENTER || key == WRF_KEY_SPACE;
        if (!confirm && !(winner_ && key == WRF_KEY_ESCAPE)) continue;
        context_.play(Sound::accept);
        if (const auto result = leave(state); result.action != WRF_CONTINUE) return result;
    }
    ++context_.ticks;
    if (++timer_ >= (winner_ ? winner_ticks : rank_ticks))
        if (const auto result = leave(state); result.action != WRF_CONTINUE) return result;
    draw(state);
    return stay();
}

wrf_result_v2 ResultPage::leave(wrf_state_v2& state) { return winner_ ? leave_winner(state) : leave_ranks(state); }

wrf_result_v2 ResultPage::leave_ranks(wrf_state_v2& state)
{
    if (won_) {
        winner_ = true;
        timer_ = 0;
        trace("gov_winner cup={}", cup_);
        context_.play(Sound::cups);
        return stay();
    }
    if (passed_ && stage_ < stages_per_cup - 1) ++state.course; // SELECT CUP shows the next stage, or this one again
    return leave_for(WRF_SCENE_CUP);
}

wrf_result_v2 ResultPage::leave_winner(wrf_state_v2& state)
{
    if (cup_ == cup_count - 1) {
        state.fade_in_menu = 0;
        return leave_for(WRF_SCENE_CREDITS);
    }
    state.course = std::uint32_t(WRF_COURSE_SCOTLAND + (cup_ + 1) * stages_per_cup); // SELECT CUP shows the cup this opened
    return leave_for(WRF_SCENE_CUP);
}

void ResultPage::draw(const wrf_state_v2& state)
{
    context_.draw_background(background_);
    if (winner_) draw_winner(state);
    else draw_ranks(state);
    context_.show();
}

void ResultPage::draw_ranks(const wrf_state_v2& state)
{
    const auto screen = context_.frame.view();
    const int course = cup_ * stages_per_cup + stage_;
    draw_text(screen, large_font_, 128, 8, "rank");
    draw_centered(screen, small_font_, 28, course_info[course].caption);
    for (int i = 0; i < int{WRF_RACER_COUNT}; ++i) draw_entry(entries_[i], state, i < 4 ? 12 : 168, 44 + i % 4 * 34);

    std::string message = "more stars to win the cup";
    if (won_) message = std::format("{} cup won", cup_names[cup_]);
    else if (!passed_) message = "not ranked";
    else if (stage_ < stages_per_cup - 1) message = std::format("next stage {}", course_info[course + 1].caption);
    draw_centered(screen, small_font_, 184, message);
}

void ResultPage::draw_entry(const wrf_race_entry_v2& entry, const wrf_state_v2& state, int x, int y)
{
    const auto screen = context_.frame.view();
    const int rank = entry.finish_rank;
    draw_text(screen, small_font_, x, y + 4, rank >= 0 && rank < int(ordinals.size()) ? ordinals[rank] : "---");
    const PixelView face = faces_[int(entry.driver % WRF_RACER_COUNT)];
    for (int row = 0; row < faces_.height; ++row)
        for (int column = 0; column < faces_.width; ++column) screen[y + row, x + 28 + column] = face[row, column];
    if (entry.is_player) draw_text(screen, small_font_, x + 48, y, ">");
    draw_text(screen, small_font_, x + 56, y, std::string_view(name_of(entry, state)));
    if (rank < 0) {
        draw_text(screen, small_font_, x + 48, y + 10, "out");
        return;
    }
    draw_stars(context_.frame, x + 48, y + 10, 3 - rank);
    if (entry.total_ticks > 0) draw_text(screen, small_font_, x + 48, y + 20, race_time(entry.total_ticks, ':', '.'));
}

void ResultPage::draw_winner(const wrf_state_v2& state)
{
    const auto screen = context_.frame.view();
    if (driver_picture_) wrf::draw(screen, driver_picture_->view(), 40, 32);
    if (cup_picture_) wrf::draw(screen, cup_picture_->view(), 210, 40);
    draw_text(screen, large_font_, 112, 12, "winner");
    const Name name = player_name(state, unsigned(driver_));
    draw_centered(screen, small_font_, 174, std::format("{} won {} cup", std::string_view(name), cup_names[cup_]));
    // Confetti.
    for (int i = 0; i < 18; ++i)
        fill(screen, (i * 37 + timer_ * (1 + i % 3)) % screen_width, (i * 29 + timer_ * (2 + i % 2)) % screen_height, 4, 2,
             std::uint8_t(4 + i % 6));
}

}  // namespace wrf::selection
