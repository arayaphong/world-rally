#include "road_hud.h"
#include "world_view.h"
#include <algorithm>
#include <format>
#include <string>
#include <string_view>
#include <utility>

namespace road {
namespace {
constexpr int separator = 10; // follows the digits in both strips of numbers

// Such as "01[23]45". The factor is a little less than 100/70, so some times show 0.01 s less than on the score pages.
std::string clock_text(unsigned ticks)
{
    return std::format("{:02}[{:02}]{:02}", ticks / 4200 % 100, ticks / 70 % 60, (ticks % 70 * 0x16db6) >> 16);
}

std::string_view result_text(const RaceSimulation& sim)
{
    const int rank = sim.field[sim.player].timing.finish_rank; // from 0
    if (sim.race.finish != RaceFinish::completed || rank < 0 || rank > 2) return "you lose!";
    return rank == 0 ? "you win!" : "well done!";
}

class Hud {
public:
    Hud(wrf::MutablePixelView target, const RaceSimulation& sim, const HudAssets& assets)
        : target_(target), sim_(sim), assets_(assets), common_(*assets.common),
          // ROAD draws the instruments two rows further down in a picture that turns.
          top_(rotation_mode(sim.track.setup) ? 0 : -2)
    {}

    void draw_instruments() const;
    void draw_minimap() const;
    void draw_lamps() const;
    void draw_demonstration() const { wrf::draw_centered(target_, common_.small_font, 40 + top_, "demonstration"); }
    void draw_result() const;
    void draw_pause_menu(PauseChoice chosen) const;

private:
    void text(int x, int y, std::string_view words) const { wrf::draw_text(target_, common_.small_font, x, y, words); }
    void picture(const wrf::Strip& strip, int index, int x, int y) const { wrf::draw(target_, strip[index], x, y); }
    void draw_minimap_dot(int car) const;
    void darken_middle() const;

    wrf::MutablePixelView target_;
    const RaceSimulation& sim_;
    const HudAssets& assets_;
    const HudPictures& common_;
    int top_;
};

void Hud::draw_instruments() const
{
    const Car& car = sim_.field[sim_.player];
    picture(common_.icons, sim_.race.player_rank - 1, 269, top_ + 6);
    picture(common_.icons, sim_.weapons.hud_icon, 144, top_ + 3);

    text(4, top_ + 6, "  time");
    text(4, top_ + 16, clock_text(car.timing.race_ticks));
    text(4, top_ + 25, "lap time");
    text(4, top_ + 34, clock_text(car.timing.lap_ticks));
    text(4, top_ + 43, "best lap");
    text(4, top_ + 52, clock_text(car.timing.best_lap));

    text(24, top_ + 74, "lap");
    picture(common_.lap_digits, std::clamp(car.timing.lap, 0, sim_.race.lap_limit), 24, top_ + 83);
    picture(common_.lap_digits, separator, 32, top_ + 83);
    picture(common_.lap_digits, sim_.race.lap_limit, 40, top_ + 83);

    int speed = static_cast<int>(kmh(car.speed));
    for (const int x : {280, 264, 248}) {
        picture(common_.speed_digits, speed % 10, x, top_ + 176);
        speed /= 10;
    }
    picture(common_.speed_digits, separator, 298, top_ + 176); // "km/h"
}

void Hud::draw_minimap() const
{
    wrf::draw(target_, assets_.minimap.view(), 224, top_ + 60);
    for (int car = 0; car < cars; ++car)
        if (car != sim_.player) draw_minimap_dot(car);
    draw_minimap_dot(sim_.player); // over the others
}

void Hud::draw_minimap_dot(int car) const
{
    const auto [x, y] = sim_.track.segment_at(row_of(sim_.field[car].progress)).minimap;
    text(222 + x, top_ + 58 + y, car == sim_.player ? "%" : "\234");
}

void Hud::draw_lamps() const
{
    constexpr int first_lit = 17, dark = 21;
    const int phase = lamp_phase(sim_);
    if (phase < 0) return;
    for (int i = 0; i < 4; ++i) picture(common_.icons, i == phase ? first_lit + i : dark, 96 + 32 * i, 84);
}

// Every second pixel turns black.
void Hud::darken_middle() const
{
    for (int y = 65; y < 135; ++y)
        for (int x = 64 + y % 2; x < 256; x += 2) target_[y, x] = 0;
}

void Hud::draw_result() const
{
    darken_middle();
    wrf::draw_centered(target_, common_.large_font, 78, result_text(sim_));
    text(100, 108, "enter to return");
}

void Hud::draw_pause_menu(PauseChoice chosen) const
{
    darken_middle();
    wrf::draw_centered(target_, common_.large_font, 70, "paused");
    int y = 92;
    for (const auto& [choice, name] : {std::pair{PauseChoice::resume, "continue"}, {PauseChoice::lose, "lose"},
                                       {PauseChoice::quit, "quit"}}) {
        if (choice == chosen) text(120, y, ">");
        text(136, y, name);
        y += 13;
    }
}
}  // namespace

HudPictures::HudPictures(const wrf::Host& host)
    : small_font(wrf::load_small_font(host)),
      large_font(wrf::load_large_font(host)),
      lap_digits(wrf::load_strip(host, "assets/DATA/FONT8X16.png", 8, 16, 11)),
      speed_digits(wrf::load_strip(host, "assets/DATA/SPD16X16.png", 16, 16, 11)),
      icons(wrf::load_strip(host, "assets/DATA/FNT32X32.png", 32, 32, 22))
{
}

HudAssets load_hud(const wrf::Host& host, std::string_view level, std::shared_ptr<const HudPictures> kept)
{
    if (!kept) kept = std::make_shared<HudPictures>(host);
    HudAssets assets{std::move(kept), wrf::load_image(host, std::format("assets/MAP/LEVEL{}.png", level), 96, 96)};
    assets.minimap.palette = wrf::vga_palette(assets.minimap.palette);
    return assets;
}

int lamp_phase(const RaceSimulation& sim)
{
    if (!sim.camera.at_grid() || (!sim.race.countdown && sim.race.ticks >= 55)) return -1;
    return sim.race.countdown ? std::min(2, (210 - sim.race.countdown) / 70) : 3;
}

void draw_hud(wrf::MutablePixelView target, const RaceSimulation& sim, const HudAssets& assets,
              std::optional<PauseChoice> pause)
{
    const Hud hud(target, sim, assets);
    hud.draw_instruments();
    hud.draw_minimap();
    hud.draw_lamps();
    if (sim.demo_mode) hud.draw_demonstration();
    if (sim.race.finished()) hud.draw_result();
    else if (pause) hud.draw_pause_menu(*pause);
    // The outermost rows stay black.
    wrf::fill(target, 0, 0, width, 1, 0);
    wrf::fill(target, 0, height - 1, width, 1, 0);
}

}  // namespace road
