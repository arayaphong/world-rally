#include "driver.h"
#include "scene_ids.h"
#include "scene_module.h"
#include <algorithm>
#include <cmath>
#include <numbers>
#include <stdexcept>
#include <string_view>
#include <utility>

namespace wrf::selection {
namespace {
constexpr int driver_count = WRF_RACER_COUNT;

double radians(int degrees) { return degrees * (std::numbers::pi / 180); }

// The player starts last, and the others follow the order of their numbers.
void line_up(wrf_state_v2& state, int driver)
{
    for (int i = 0; i < driver_count; ++i) {
        const int id = (driver + i + 1) % driver_count;
        state.grid[i] = {std::uint32_t(id), id == driver, id == driver};
    }
}

void start_race(wrf_state_v2& state, const Name& name)
{
    std::ranges::copy(name, state.driver_name);
    state.grid_ready = 1;
}
}  // namespace

Carousel::Carousel(Context& context) : background_(load_picture(context.host, "DRVBCK"))
{
    context.palette = menu_palette(load_picture(context.host, "MAP"));
    std::ranges::transform(driver_pictures, drivers_.begin(), [&](const char* name) { return load_picture(context.host, name); });
}

// INTRO2 projects a carousel with radius 200, camera depth -200 and a 1024-unit projection plane.
void Carousel::draw(Context& context, int angle) const
{
    struct Place { int x, depth, driver; };
    std::array<Place, driver_count> places;
    const int turn_sin = int(std::round(std::sin(radians(angle)) * 1024));
    const int turn_cos = int(std::round(std::cos(radians(angle)) * 1024));
    for (int i = 0; i < driver_count; ++i) {
        const int x0 = int(std::floor(std::round(std::sin(radians(i * 45)) * 1024) * 200 / 1024));
        const int z0 = int(std::floor(std::round(std::cos(radians(i * 45)) * 1024) * 200 / 1024));
        const int x = x0 * turn_cos + z0 * turn_sin;
        const int z = -200 * 1024 - x0 * turn_sin + z0 * turn_cos;
        places[i] = {screen_width / 2 + x / (1024 - (z >> 8)), z, i};
    }
    std::ranges::sort(places, {}, [](const Place& place) { return std::pair(place.depth, place.driver); });

    context.draw_background(background_, true);
    for (const auto& [x, depth, driver] : places) {
        const Image& image = drivers_[driver];
        const int divisor = 64 + (-depth >> 10) / 4;
        const int width = image.width * 64 / divisor, height = image.height * 64 / divisor;
        draw_scaled(context.frame.view(), image.view(), x - width / 2, 125 - height / 2, width, height);
    }
}

DriverPage::DriverPage(Context& context, const wrf_state_v2& state)
    : context_(context), carousel_(context), large_font_(load_large_font(context.host))
{
    // START clears the grid, so a player in it has raced or comes back from the name.
    const auto& player = state.grid[driver_count - 1];
    driver_ = player.is_player ? int(player.driver % driver_count) : 0;
    target_angle_ = angle_ = -driver_ * 45;
    context.play(Sound::drivers);
    draw();
}

wrf_result_v2 DriverPage::update(wrf_state_v2& state)
{
    while (const auto key = context_.next_press())
        if (const auto result = press(*key, state); result.action != WRF_CONTINUE) return result;
    ++context_.ticks;
    turn();
    draw();
    return stay();
}

wrf_result_v2 DriverPage::press(wrf_key key, wrf_state_v2& state)
{
    if (key == WRF_KEY_ESCAPE) {
        state.fade_in_menu = 0;
        return go_to(WRF_SCENE_CUP);
    }
    if (angle_ != target_angle_) return stay();
    if (key == WRF_KEY_LEFT || key == WRF_KEY_RIGHT) {
        const int direction = key == WRF_KEY_RIGHT ? 1 : -1;
        target_angle_ += direction * 45;
        driver_ = (driver_ - direction + driver_count) % driver_count;
        context_.play(Sound::move);
    } else if (key == WRF_KEY_ENTER || key == WRF_KEY_SPACE) {
        line_up(state, driver_);
        const auto& name = context_.profile.name;
        if (name) start_race(state, *name);
        context_.play(Sound::accept);
        return go_to(name ? WRF_SCENE_PRERACE : WRF_SCENE_NAME);
    }
    return stay();
}

void DriverPage::turn()
{
    angle_ += std::clamp(target_angle_ - angle_, -2, 2);
    if (angle_ == target_angle_) target_angle_ = angle_ %= 360;
}

void DriverPage::draw()
{
    carousel_.draw(context_, angle_);
    draw_text(context_.frame.view(), large_font_, 56, 14, "select driver");
    context_.show();
}

NamePage::NamePage(Context& context, const wrf_state_v2& state)
    : context_(context), carousel_(context), small_font_(load_small_font(context.host)), large_font_(load_large_font(context.host))
{
    const auto driver = state.grid[driver_count - 1].driver;
    if (driver >= driver_count) throw std::invalid_argument("the player has no driver");
    angle_ = -int(driver) * 45;
    draw();
}

wrf_result_v2 NamePage::update(wrf_state_v2& state)
{
    while (const auto key = context_.next_press())
        if (const auto result = press(*key, state); result.action != WRF_CONTINUE) return result;
    ++context_.ticks;
    draw();
    return stay();
}

wrf_result_v2 NamePage::press(wrf_key key, wrf_state_v2& state)
{
    if (key == WRF_KEY_ESCAPE) {
        state.fade_in_menu = 0;
        return go_to(WRF_SCENE_DRIVER);
    }
    constexpr std::size_t last = name_alphabet.size() - 1;
    if (key == WRF_KEY_LEFT || key == WRF_KEY_RIGHT) {
        if (key == WRF_KEY_RIGHT) letter_ = letter_ == last ? 0 : letter_ + 1;
        else letter_ = letter_ <= 1 ? last : letter_ - 1;
        name_[slot_] = name_alphabet[letter_];
        context_.play(Sound::move);
    } else if (key == WRF_KEY_ENTER || key == WRF_KEY_SPACE) {
        if (++slot_ == name_.size()) {
            start_race(state, name_);
            context_.profile.name = name_;
            context_.profile.save(context_.host);
            context_.play(Sound::accept);
            return go_to(WRF_SCENE_PRERACE);
        }
        letter_ = 0;
        name_[slot_] = name_alphabet[0];
        context_.play(Sound::accept);
    }
    return stay();
}

void NamePage::draw()
{
    carousel_.draw(context_, angle_);
    draw_text(context_.frame.view(), large_font_, 40, 14, "enter your name");
    Name shown = name_;
    if (context_.ticks / 10 % 2) shown[slot_] = ' ';
    draw_text(context_.frame.view(), small_font_, 148, 36, std::string_view(shown));
    context_.show();
}

}  // namespace wrf::selection
