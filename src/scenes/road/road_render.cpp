#include "road_render.h"
#include "road_sky.h"
#include "road_view.h"
#include "road_world.h"
#include "front_font.h"
#include <algorithm>
#include <cstdio>
#include <cstring>

namespace road {
namespace {
using wrf::Frame;

int lamp_phase(const RaceSimulation& sim)
{
    if (!sim.camera.at_grid() || (!sim.race.countdown && sim.race.ticks >= 55))
        return -1;
    return sim.race.countdown ? std::min(2, (210 - sim.race.countdown) / 70) : 3;
}

void time_text(const CourseAssets& assets,Frame& frame,int row,unsigned ticks)
{
    char text[16];
    std::snprintf(text,sizeof(text),"%02u[%02u]%02u",(ticks/4200)%100,(ticks/70)%60,((ticks%70)*0x16db6u)>>16);
    front_text(frame.pixels().data(),assets.shared.common->small_font.pixels.data(),8,8,99,4,row,text);
}

void hud(Frame& f, const RaceSimulation& sim, const CourseAssets& c, const RoadOverlay& overlay)
{
    const Car& car=sim.field[sim.player];
    const auto& common = *c.shared.common;
    // Mode 0 draws these instruments two rows into the buffer, then shifts the scene up four.
    const int hud_y = rotation_mode(sim.track.setup) ? 0 : -2;
    const auto small=[&](int x,int y,const char* text) {
        front_text(f.pixels().data(),common.small_font.pixels.data(),8,8,99,x,y,text);
    };
    const auto big=[&](int x,int y,const char* text) {
        front_text(f.pixels().data(),common.large_font.pixels.data(),16,16,43,x,y,text);
    };
    const auto icon=[&](int n,int x,int y){wrf::draw(f.view(),common.icons[n],x,y);};
    icon(sim.race.player_rank-1,269,6+hud_y);
    icon(sim.weapons.hud_icon,144,3+hud_y);
    small(4,6+hud_y,"  time"); small(4,25+hud_y,"lap time"); small(4,43+hud_y,"best lap");
    time_text(c,f,16+hud_y,car.timing.race_ticks);time_text(c,f,34+hud_y,car.timing.lap_ticks);time_text(c,f,52+hud_y,car.timing.best_lap);
    small(24,74+hud_y,"lap");
    const int lap=std::clamp(car.timing.lap,0,sim.race.lap_limit);
    wrf::draw(f.view(),common.lap_digits[lap],24,83+hud_y);
    wrf::draw(f.view(),common.lap_digits[10],32,83+hud_y);
    wrf::draw(f.view(),common.lap_digits[sim.race.lap_limit],40,83+hud_y);
    wrf::draw(f.view(),c.minimap.view(),224,60+hud_y);
    auto dot=[&](int i) {
        int index=(int(sim.field[i].progress)/section)%int(sim.track.rows.size());
        const auto [x,y]=c.minimap_points[index];
        small(222+x,58+y+hud_y,i==sim.player?"%":"\234");
    };
    for (int i=0;i<cars;++i) if(i!=sim.player) dot(i);
    dot(sim.player);
    unsigned speed=car.speed/0xdbd;
    for(int i=2;i>=0;--i) {
        wrf::draw(f.view(),common.speed_digits[int(speed%10)],248+16*i,176+hud_y);
        speed/=10;
    }
    wrf::draw(f.view(),common.speed_digits[10],298,176+hud_y);
    const int phase = lamp_phase(sim);
    if (phase >= 0) {
        for(int i=0;i<4;++i) icon(i==phase?17+i:21,96+i*32,84);
    }
    if (overlay.demonstration) {
        small((width - 13 * 8) / 2, 40 + hud_y, "demonstration");
    }
    if (overlay.paused||sim.race.finished()) {
        for (int y=65;y<135;++y) for(int x=64;x<256;++x) if ((x+y)%2==0) f[y,x]=0;
        if(sim.race.finished()) {
            const char* banner = (sim.race.finish == RaceFinish::completed && car.timing.finish_rank == 0) ? "you win!"
                               : (sim.race.finish == RaceFinish::completed && (car.timing.finish_rank == 1 || car.timing.finish_rank == 2)) ? "well done!"
                               : "you lose!";
            const int banner_x = (width - int(std::strlen(banner)) * 16) / 2;
            big(banner_x, 78, banner);
            small(100, 108, "enter to return");
        } else {
            big(112,70,"paused");
            small(120, 92, overlay.pause_selection == 0 ? "> continue" : "  continue");
            small(120,105, overlay.pause_selection == 1 ? "> lose"     : "  lose");
            small(120,118, overlay.pause_selection == 2 ? "> quit"     : "  quit");
        }
    }
    std::ranges::fill(f.pixels().first(width),0);
    std::ranges::fill(f.pixels().last(width),0);
}
}

bool RoadRenderer::draw_if_changed(const RaceSimulation& sim, const CourseAssets& assets,
                                   const RoadOverlay& overlay)
{
    const std::array state{sim.race.ticks, sim.camera.x, sim.camera.y, sim.camera.slope, sim.camera.yaw,
                           skyline_left(sim.camera), sky_left(sim.camera),
                           sim.field[sim.player].effective_height(),
                           int(sim.field[sim.player].recovery_blink),
                           driver_label_phase(sim), engine_phase(sim), lamp_phase(sim),
                           sim.weapons.hud_icon,
                           int(overlay.paused), overlay.pause_selection, int(overlay.demonstration),
                           int(sim.race.finish)};
    if (drawn_state == state)
        return false;
    // During the countdown a state change can affect only clipped scenery or
    // an animation frame with identical pixels. The running clock always
    // changes the HUD during driving.
    if (drawn_state && sim.race.countdown) {
        const auto previous = frame;
        draw(sim, assets, overlay);
        drawn_state = state;
        return frame != previous;
    }
    draw(sim, assets, overlay);
    drawn_state = state;
    return true;
}

void RoadRenderer::draw(const RaceSimulation& sim, const CourseAssets& assets,
                        const RoadOverlay& overlay)
{
    Frame world;
    draw_world(world, sim, assets);
    draw_turned(frame, world, assets.shared.common->view_sine, rotation_mode(sim.track.setup), sim.field[sim.player].steer);
    hud(frame,sim,assets,overlay);
}
}
