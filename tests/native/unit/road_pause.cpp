#include "require.h"
#include "road_pause.h"
#include "road_demo.h"
#include <array>
#include <string_view>

namespace {
using road::PauseChoice;

void check_menu()
{
    road::PauseMenu menu;
    require(!menu.is_open() && !menu.press(WRF_KEY_ENTER) && !menu.press(WRF_KEY_DOWN) && !menu.is_open(),
            "keys do nothing while the race goes on");
    using Keys = std::array<wrf_key, 3>;
    for (const auto& [up, down, confirm] : {Keys{WRF_KEY_UP, WRF_KEY_DOWN, WRF_KEY_ENTER}, Keys{WRF_PAD_UP, WRF_PAD_DOWN, WRF_PAD_A}}) {
        menu.open();
        require(menu.choice() == PauseChoice::resume, "the menu starts at the top");
        for (const auto next : {PauseChoice::lose, PauseChoice::quit, PauseChoice::resume})
            require(!menu.press(down) && menu.choice() == next, "down goes round");
        for (const auto next : {PauseChoice::quit, PauseChoice::lose, PauseChoice::resume, PauseChoice::quit})
            require(!menu.press(up) && menu.choice() == next, "up goes round");
        require(!menu.press(WRF_KEY_LEFT) && !menu.press(WRF_PAD_X) && menu.choice() == PauseChoice::quit, "other keys");
        require(menu.press(confirm) == PauseChoice::quit && menu.is_open(), "the menu stays when the player quits");
        for (const auto choice : {PauseChoice::resume, PauseChoice::lose}) {
            menu.open();
            if (choice == PauseChoice::lose) menu.press(down);
            require(menu.press(confirm) == choice && !menu.is_open(), "confirm takes the choice");
        }
    }
    for (const int back : {int(WRF_KEY_ESCAPE), int(WRF_PAD_START), int(WRF_PAD_BACK)}) {
        menu.open();
        menu.press(WRF_KEY_DOWN);
        require(menu.press(wrf_key(back)) == PauseChoice::resume && !menu.is_open(), "back goes on whatever is chosen");
    }
}

void check_demo()
{
    road::DemoEnding ending;
    for (int i = 0; i < 1000; ++i) require(!ending.advance() && !ending.fades(), "a demonstration goes on until it is told");
    ending.begin("key");
    ending.begin("timeout");
    require(ending.reason() == std::string_view("key"), "the first reason counts");
    wrf::Palette white;
    white.fill({255, 255, 255});
    int ticks = 0, brightness = 255;
    for (; !ending.advance(); ++ticks) {
        if (!ending.fades()) continue;
        const auto now = ending.faded(white);
        require(now[7].r <= brightness && now[7].r == now[255].b, "all colors turn darker");
        brightness = now[7].r;
    }
    require(ticks == 99 && brightness == 0, "it ends black");
}
}  // namespace

int main()
{
    check_menu();
    check_demo();
}
