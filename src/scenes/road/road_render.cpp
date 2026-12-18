#include "road_render.h"
#include "road_ground.h"
#include "road_walls.h"
extern "C" {
#include "front_font.h"
#include "simd_blit.h"
}
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <limits>

namespace road {
namespace {
constexpr int view = RoadGeometry::view_distance;

using Frame = std::array<uint8_t, width * height>;

int driver_label_phase(const RaceSimulation& sim)
{
    // Labels are eligible at depths 96..256. Phases outside this range of
    // thresholds affect all labels identically.
    return std::clamp((sim.camera.ticks + 16) % 32 - 16, -9, -3);
}

int engine_phase(const RaceSimulation& sim)
{
    return (210 - sim.race.countdown + sim.race.ticks) / 4 & 1;
}

int lamp_phase(const RaceSimulation& sim)
{
    if (!sim.camera.at_grid() || (!sim.race.countdown && sim.race.ticks >= 55))
        return -1;
    return sim.race.countdown ? std::min(2, (210 - sim.race.countdown) / 70) : 3;
}

int sky_front_x(const Camera& camera)
{
    return std::min(0, int(camera.front_scroll >> 17));
}

int sky_back_x(const Camera& camera)
{
    return int(camera.back_scroll >> 17);
}

// The names and arrows are five/two pre-drawn glyphs per label in FONT8X82.COD.
// The original driver draw leaf places them in the world, before the VGA sampler.
void driver_label(Frame& frame, const CourseAssets& assets, const RaceSimulation& sim, const Car& car, int x, int y, int depth)
{
    if (depth < 96 || depth > 256) return;
    if (driver_label_phase(sim) + depth / 32 < 0) return;
    x -= 20;
    y -= 3200 / depth;
    if (x < 0 || x > 280 || y < 0 || y > 183) return;
    static constexpr char labels[cars][6] = {
        "ABCDE", "UVWXY", "Z_&@#", "~\1\2\3\4", "^{}*=", "PQRST", "FGHIJ", "KLMNO"
    };
    front_text(frame.data(), assets.shared.common->font8.data(), 8, 8, 99, x, y, labels[car.id]);
    front_text(frame.data(), assets.shared.common->font8.data(), 8, 8, 99, x + 12, y + 8, "<>");
}

void stamp(Frame& frame, const uint8_t* pixels, int w, int h, int x, int y)
{
    const int x0 = std::max(0, x), x1 = std::min(width, x + w);
    if (x0 >= x1) return;
    const int y0 = std::max(0, y), y1 = std::min(height, y + h);
    const size_t span = size_t(x1 - x0);
    for (int sy = y0; sy < y1; ++sy)
        wrf_simd_blit_masked_u8(frame.data() + size_t(sy) * width + x0,
                                pixels + size_t(sy - y) * w + (x0 - x), span);
}

struct Projection {
    const RaceSimulation& sim;
    const CourseAssets& assets;
    int origin, altitude, eye_x;
    RoadGeometry road;
    Projection(const RaceSimulation& s, const CourseAssets& a)
        : sim(s), assets(a), origin(int(s.field[s.player].progress)),
          altitude(s.camera.y), eye_x(-s.camera.x),
          road(s.track, int(origin), s.camera.x, s.camera.y, s.camera.slope, s.camera.yaw)
    {}
    int center(double z) const { return road.center(int(z)); }
    int clip_y(int depth) const { return road.clip_y(depth); }
};

struct Canvas {
    Frame& pixels;
    // Reciprocal depth also clips scenery and cars against the crests of hills.
    std::array<float, width*height> depths{};
    std::vector<int> samples_x, samples_y;
    void dot(int x,int y,uint8_t color,float reciprocal)
    {
        int k=y*width+x;
        if (reciprocal >= depths[k]) { depths[k]=reciprocal; pixels[k]=color; }
    }
};

int wrap(int n,int d) { return (n%d+d)%d; }

void background(Frame& frame,const Projection& p)
{
    const auto& assets = p.assets;
    const Camera& camera = p.sim.camera;
    const Image& front = assets.skyline;
    const Image& back = assets.sky;
    int vertical = camera.y * 64 + int(int64_t(camera.slope) * 2560 >> 10);
    int front_y = vertical / 2368, back_y = vertical / 2048;
    int front_x = sky_front_x(camera);
    int back_x = sky_back_x(camera);
    const int first_front = wrap(-front_x, int(front.w));
    const int first_back = wrap(-back_x, int(back.w));
    for (int y = 0; y < height; ++y) {
        int fr = std::clamp(y - front_y, 0, int(front.h)-1) * int(front.w);
        int br = std::clamp(y - back_y, 0, int(back.h)-1) * int(back.w);
        int fx = first_front;
        int bx = first_back;
        for (int x = 0; x < width; ) {
            const int chunk = std::min({width - x, int(front.w) - fx, int(back.w) - bx});
            wrf_simd_blend_sky_u8(frame.data() + y*width + x,
                                  front.pixels.data() + fr + fx,
                                  back.pixels.data() + br + bx, size_t(chunk));
            x += chunk;
            fx += chunk;
            bx += chunk;
            if (fx == int(front.w)) fx = 0;
            if (bx == int(back.w)) bx = 0;
        }
    }
}

void draw_ground(Canvas& canvas, const Projection& p)
{
    const CourseAssets& assets = p.assets;
    for (int y = 0; y < int(p.road.rows.size()); ++y) {
        paint_ground_row(p.road.rows[y], assets.ground, assets.textured,
                         canvas.pixels.data() + y * width);
    }
}

struct Point { int x, y; };
#include "road_spray_offsets.inc"

// ROAD's wall routines interpolate the opposing edges in screen space. Side walls
// store a whole bottom-to-top column in each source row (+0x26d48).
void draw_wall(Canvas& out, const Projection& p, const Object& object, int depth, int clip)
{
    const Wall& wall = p.sim.track.walls[object.id-0x1000];
    Point v[4];
    for (int i=0; i<4; ++i) {
        const Vertex& corner = wall.v[i];
        int z = depth+corner.z;
        if (z<=0) return;
        int x = object.x + corner.x - int(p.eye_x) + p.center(z);
        int y = object.y + corner.y + int(p.altitude)
              + int(std::floor(-p.sim.track.elevation_at(p.origin+z-section)));
        v[i] = {160 + x*64/z, 100 + int((y*64 + ((z-section)*int64_t(p.sim.camera.slope)>>10))/z)};
    }
    if (clip<=0) return;
    const Image* image = wall.texture>=0 ? &p.assets.textures[wall.texture] : nullptr;
    const float reciprocal = 1.f/depth;
    // Mapping modes correspond to column-major side/sloped walls (mode 2) vs
    // row-major fronts and horizontal trapezoids in the vertex table.
    if (wall.mode == 2) {
        int left=v[0].x, span=v[1].x-left;
        if (span<=0) return;
        for (int x=std::max(0,left); x<std::min(width,left+span); ++x) {
            int column=x-left;
            int top=v[0].y + int(((int64_t(v[1].y-v[0].y)*65536/span)*column)>>16);
            int bottom=v[3].y + int(((int64_t(v[2].y-v[3].y)*65536/span)*column)>>16);
            if (bottom<=top) continue;
            int tx = image ? column*((int(image->w)<<16)/span)>>16 : 0;
            for (int y=std::min(bottom,clip); y>std::max(-1,top); --y) {
                // The DOS loader rotates mode-2 textures clockwise (+0x28ea3).
                // Map its column walk back into the original row-major MAW.
                int ty=image ? int(image->h)-1-((bottom-y)*((int(image->h)<<16)/(bottom-top))>>16) : 0;
                uint8_t color=image ? image->pixels[ty*image->w+tx] : uint8_t(wall.color);
                out.dot(x,y,color,reciprocal);
            }
        }
        return;
    }

    int top=v[0].y, span=v[3].y-top;
    if (span<=0) return;
    for (int y=std::max(0,top); y<std::min(clip,top+span); ++y) {
        int row=y-top;
        int left=v[0].x + int(((int64_t(v[3].x-v[0].x)*65536/span)*row)>>16);
        int right=v[1].x + int(((int64_t(v[2].x-v[1].x)*65536/span)*row)>>16);
        if (right<=left) continue;
        int ty=image ? row*((int(image->h)<<16)/span)>>16 : 0;
        for (int x=std::max(0,left); x<std::min(width,right); ++x) {
            int tx=image ? (x-left)*((int(image->w)<<16)/(right-left))>>16 : 0;
            uint8_t color=image ? image->pixels[ty*image->w+tx] : uint8_t(wall.color);
            out.dot(x,y,color,reciprocal);
        }
    }
}

// ROAD +0x34a9c builds alternating copy/skip runs. Both the roadside sprite
// cache and scaled car bodies use these source positions.
void sprite_samples(std::vector<int>& result, int source, int target)
{
    result.clear();
    result.reserve(target);
    if (source==target || target==source/2) {
        int stride=source==target ? 1 : 2;
        for (int i=0; i<target; ++i) result.push_back(i*stride);
        return;
    }
    bool sparse=target<source/2;
    int64_t spacing=(int64_t(source)<<16)/target-65536;
    if (!sparse) spacing=(int64_t(1)<<32)/spacing;
    int64_t fraction=spacing/2;
    int pos=0;
    while (int(result.size())<target) {
        int run=int(fraction>>16);
        if (run || pos) {
            if (sparse) {
                pos+=run;
                result.push_back(std::min(pos,source-1));
            } else {
                for (int i=0; i<run && int(result.size())<target; ++i)
                    result.push_back(std::min(pos+i,source-1));
                pos+=run;
            }
            ++pos;
        }
        fraction=(fraction&65535)+spacing;
    }
}

void sprite(Canvas& out, const Image& src, int cx, int cy, int w, int h,
            int clip, int depth, bool blue_body=false, bool driver=false, bool shield_flash=false)
{
    int left=cx-w/2, top=cy-h/2;
    if (left>=width || left+w<=0 || top>=clip || top+h<=0) return;
    auto& xs = out.samples_x;
    auto& ys = out.samples_y;
    if (driver) {
        // HERO uses a separate fixed-point scaler (+0x48098, +0x47314).
        auto sample=[](std::vector<int>& axis,int source,int target) {
            axis.resize(target);
            int step=(source<<16)/target;
            for (int i=0;i<target;++i) axis[i]=((step&65535)/2+i*step)>>16;
        };
        sample(xs,src.w,w);
        sample(ys,src.h,h);
    } else {
        sprite_samples(xs,src.w,w);
        sprite_samples(ys,src.h,h);
    }
    float reciprocal=1.f/depth;
    for (int y=std::max(0,top); y<std::min(clip,top+h); ++y) {
        size_t row=size_t(ys[y-top])*src.w;
        for (int x=std::max(0,left); x<std::min(width,left+w); ++x) {
            size_t index=row+xs[x-left];
            uint8_t color=src.pixels[index];
            if (!color) continue;
            // +0x43990 subtracts 0x20202020 for the second paint ramp.
            if (shield_flash) color = 127;
            else if (blue_body) color -= 32 + ((index&3)!=0 && src.pixels[index-1]<32);
            out.dot(x,y,color,reciprocal);
        }
    }
}

void scenery(Canvas& canvas,const Projection& p,bool before_ground=false)
{
    const auto& track=p.sim.track;
    const auto& assets=p.assets;
    int subrow=int(p.origin)%section;
    int first=int(p.origin)/section;
    int start=section-subrow;
    if (subrow<10) { --first; start-=section; }
    // Walk equal-depth records in reverse producer order, as the DOS painter does.
    for (int i=(view-start-1)/section; i>=0; --i) {
        const auto& group=track.groups[track.segment_at(first+i).group];
        for (auto it=group.rbegin(); it!=group.rend(); ++it) {
            const auto& object=*it;
            if (before_ground ? object.y<0 : object.y>0) continue;
            int z=start+i*section+object.z;
            if (z<54 || z>=view) continue;
            int clip=before_ground ? height-1 : p.clip_y(z);
            if (object.id>=0x1000) {
                draw_wall(canvas,p,object,z,clip);
            } else {
                const auto& src=assets.objects[object.id];
                const auto& size=assets.object_sizes[object.id][std::max(0,z-section)/4];
                int x=160 + (object.x-int(p.eye_x)+p.center(z))*64/z;
                int world_y=object.y + int(p.altitude) + int(std::floor(-track.elevation_at(p.origin+z-section)));
                int y=100 + (world_y*64 + ((z-section)*int64_t(p.sim.camera.slope)>>10) + 320)/z;
                sprite(canvas,src,x,y,size[0],size[1],clip,z);
            }
        }
    }
}

void draw_moving_objects(Canvas& canvas, const Projection& p)
{
    const auto& track = p.sim.track;
    const auto& assets = p.assets;
    for (const auto& obj : p.sim.moving_objects) {
        if (!obj.alive || obj.height >= 0x3000 || obj.id >= assets.objects.size()) continue;
        int relative = int(std::remainder(double(obj.distance - int(p.origin)), double(track.length())));
        int z = relative + section;
        if (z < 54 || z >= view) continue;
        int clip = p.clip_y(z);
        const auto& src = assets.objects[obj.id];
        const auto& size = assets.object_sizes[obj.id][std::max(0, z - section) / 4];
        int x = 160 + (obj.lateral - int(p.eye_x) + p.center(z)) * 64 / z;
        int world_y = obj.height + int(p.altitude) + int(std::floor(-track.elevation_at(p.origin + z - section)));
        int y = 100 + (world_y * 64 + ((z - section) * int64_t(p.sim.camera.slope) >> 10) + 320) / z;
        sprite(canvas, src, x, y, size[0], size[1], clip, z);
    }
}

struct CarAnchor { int x, y, driver_x, driver_y; };
// Body anchor and relative seated-driver displacement, LE +0x5283c and +0x528a8.
constexpr CarAnchor anchors[27] = {
    {3,2,-5,0},{6,1,-5,0},{7,0,-4,1},{5,0,-3,1},{0,0,0,1},{-4,0,2,1},{-7,0,3,1},{-5,1,5,0},{-3,2,4,0},
    {3,2,-3,-2},{6,1,-6,0},{7,0,-6,0},{5,0,-3,0},{0,0,0,0},{-4,0,3,0},{-7,0,5,0},{-5,1,5,0},{-3,2,2,-2},
    {4,2,-2,-2},{7,1,-6,0},{6,0,-6,0},{5,0,-4,0},{0,0,0,0},{-4,0,3,0},{-6,0,6,0},{-6,1,5,0},{-4,2,2,-2}
};

void vehicles(Canvas& canvas,const Projection& p)
{
    const RaceSimulation& sim=p.sim;
    const TrackData& track=sim.track;
    const CourseAssets& assets=p.assets;
    const auto& common = *assets.shared.common;
    // The alternate image switches every five ticks, independently of the car pose.
    int spray_phase = (sim.race.ticks / 5) & 1;
    for (int i=0; i<cars; ++i) {
        const Car& car=sim.field[i];
        if (car.recovery_blink) continue;
        int relative=int(std::remainder(double(int(car.progress)-int(p.origin)),double(track.length())));
        int z=relative+64;
        if (z<48 || z>=view) continue;
        bool player=i==sim.player;
        int car_x=int(car.lateral)+sim.camera.x+(player?0:p.center(z+16));
        const auto& row=track.segment_at(int(car.progress)/section);
        int rise=track.segment_at(int(car.progress)/section+1).elevation-row.elevation;
        int tilt=rise*1024-sim.camera.slope;
        int pitch=tilt<=-0xa000 ? 0 : tilt>=0xa000 ? 18 : 9;
        // +0x51988 bins the steering/turn-limit ratio; +0x52260 adjusts it for
        // the camera-space bearing of each car, including opponents on either lane.
        double ratio=car.steer/(car.steering_limit);
        int magnitude=std::abs(ratio)*65536;
        int turn=magnitude>=0x3552 ? 3 : magnitude>=0xaaa ? 2 : magnitude>=0x2aa ? 1 : 0;
        int yaw=std::clamp(4+(ratio<0?-turn:turn)-car_x/(160*z/48/5),0,8);
        int pose=pitch+yaw;
        const CarAnchor& a=anchors[pose];
        int body_x=car_x+a.x;
        // The vertical anchor uses the uncorrected steering bin. The horizontal
        // anchor uses the final camera-relative pose (+0x5215b and +0x52307).
        const CarAnchor& vertical=anchors[pitch+std::clamp(4+(ratio<0?-turn:turn),0,8)];
        int body_y=sim.camera.y-(car.effective_height()>>16)-27+vertical.y;
        if (!car.alternate_color && pitch==0) body_y+=4;
        int projected=(z-section)*int64_t(sim.camera.slope+0xe00)>>10;
        int divisor=z-8;
        int tyre = (int(car.progress) - (track.length()-1000+(7-i)*64)) / 8 & 1;
        int engine = engine_phase(sim);
        const auto& body=(z<=100 ? common.body_with_engine[2*tyre+engine] :
                          z<=300 ? common.body_with_tyres[tyre] : common.body)[pose];
        const auto& driver=common.driver[car.id][pose];
        int bx=160+body_x*64/z;
        int dry_y=99+(body_y*64+projected)/z+std::min(4,(256*65536/divisor+32768)>>16);
        int hx=160+(body_x+a.driver_x)*64/z;
        int hy=99+((body_y+vertical.driver_y)*64+projected)/z+std::max(-24,-24*64/divisor);
        int clip=p.clip_y(divisor);
        auto size=[&](unsigned dim){return std::clamp(int(dim)*64/divisor,1,int(dim));};
        int sink = car.grounded ? int(car.water_depth >> 16) * 64 / z : 0;
        int body_height = size(body.h);
        // Keep the waterline at the original bottom of the projected tyres.
        int body_clip = sink ? std::min(clip, dry_y + (body_height + 1) / 2) : clip;
        const bool shield_flash = car.items.protection_ticks > 0 && ((sim.race.ticks & 1) == 0);
        sprite(canvas,body,bx,dry_y+sink,size(body.w),body_height,body_clip,z,car.alternate_color,false,shield_flash);
        if (!player) driver_label(canvas.pixels,assets,sim,car,hx,hy,z);
        sprite(canvas,driver,hx,hy+sink,size(driver.w),size(driver.h),body_clip,z,false,true,shield_flash);

        if (track.dust_enabled && car.spray != TyreSpray::none && car.grounded && !car.recovering()) {
            unsigned kind = unsigned(car.spray);
            const auto& spray = assets.shared.spray->frames[kind][2 * yaw + spray_phase];
            const auto& offset = spray_offsets[kind][pose][spray_phase];
            int scale_depth = std::max(z, section);
            int w = std::max(1, int(spray.w) * 64 / scale_depth);
            int h = std::max(1, int(spray.h) * 64 / scale_depth);
            int x = 160 + (car_x + offset.x + int(spray.w) / 2 - 88) * 64 / z;
            int y = dry_y + (offset.y + int(spray.h) / 2 - 10) * 64 / z;
            if (!player || y - h / 2 < 185)
                sprite(canvas,spray,x,y,w,h,player ? height : clip,z);
        }
    }
}

void draw_car_impacts(Canvas& canvas, RoadFrame& world, const Projection& p)
{
    const RaceSimulation& sim = p.sim;
    const TrackData& track = sim.track;
    const CourseAssets& assets = p.assets;
    constexpr int size = CarImpact::size;

    for (const CarImpact& impact : sim.car_impacts) {
        if (!impact.active || !impact.visible)
            continue;
        const int image = (sim.race.ticks - impact.start_tick) / CarImpact::ticks_per_frame;
        if (image < 0 || image >= CarImpact::frames)
            continue;
        if (impact.car_a == sim.player || impact.car_b == sim.player) {
            stamp(world, assets.shared.common->impact_frames[size_t(image)].pixels.data(),
                  size, size, impact.x, impact.y);
            continue;
        }
        const int relative = int(std::remainder(impact.progress - double(p.origin), double(track.length())));
        const int z = relative + section;
        if (z < 48 || z >= view)
            continue;
        int z_near = z;
        if (impact.car_a >= 0 && impact.car_a < cars && impact.car_b >= 0 && impact.car_b < cars) {
            const double rel_a = std::remainder(sim.field[impact.car_a].progress - double(p.origin), double(track.length()));
            const double rel_b = std::remainder(sim.field[impact.car_b].progress - double(p.origin), double(track.length()));
            z_near = std::min(z, int(std::floor(std::min(rel_a, rel_b))) + section);
        }
        const int divisor = std::max(1, z - 8);
        const int world_x = int(std::floor(impact.lateral)) + sim.camera.x + p.center(z + 16);
        const int cx = 160 + world_x * 64 / z;
        const int body_y = sim.camera.y - (impact.height_fp >> 16) - 27;
        const int projected = int((z - section) * int64_t(sim.camera.slope + 0xe00) >> 10);
        const int cy = 99 + (body_y * 64 + projected) / z;
        const int dim = std::clamp(size * 96 / divisor, 8, size);
        const int clip = p.clip_y(divisor);
        sprite(canvas, assets.shared.common->impact_frames[size_t(image)], cx, cy, dim, dim, clip, std::max(1, z_near - 2));
    }
}

void time_text(const CourseAssets& assets,Frame& pixels,int row,unsigned ticks)
{
    char text[16];
    std::snprintf(text,sizeof(text),"%02u[%02u]%02u",(ticks/4200)%100,(ticks/70)%60,((ticks%70)*0x16db6u)>>16);
    front_text(pixels.data(),assets.shared.common->font8.data(),8,8,99,4,row,text);
}

void hud(Frame& f, const RaceSimulation& sim, const CourseAssets& c, const RoadOverlay& overlay)
{
    const Car& car=sim.field[sim.player];
    const auto& common = *c.shared.common;
    // Mode 0 draws these instruments two rows into the buffer, then shifts the scene up four.
    const int hud_y = c.graphics_mode ? 0 : -2;
    const auto small=[&](int x,int y,const char* text) {
        front_text(f.data(),common.font8.data(),8,8,99,x,y,text);
    };
    const auto big=[&](int x,int y,const char* text) {
        front_text(f.data(),common.font16.data(),16,16,43,x,y,text);
    };
    const auto icon=[&](int n,int x,int y){stamp(f,common.icons.data()+n*1024,32,32,x,y);};
    icon(sim.race.player_rank-1,269,6+hud_y);
    icon(sim.weapons.hud_icon,144,3+hud_y);
    small(4,6+hud_y,"  time"); small(4,25+hud_y,"lap time"); small(4,43+hud_y,"best lap");
    time_text(c,f,16+hud_y,car.timing.race_ticks);time_text(c,f,34+hud_y,car.timing.lap_ticks);time_text(c,f,52+hud_y,car.timing.best_lap);
    small(24,74+hud_y,"lap");
    const int lap=std::clamp(car.timing.lap,0,sim.race.lap_limit);
    stamp(f,common.lap_digits.data()+128*lap,8,16,24,83+hud_y);
    stamp(f,common.lap_digits.data()+1280,8,16,32,83+hud_y);
    stamp(f,common.lap_digits.data()+128*sim.race.lap_limit,8,16,40,83+hud_y);
    stamp(f,c.outline.data(),96,96,224,60+hud_y);
    auto dot=[&](int i) {
        int index=(int(sim.field[i].progress)/section)%int(sim.track.rows.size());
        const auto* pos=c.minimap_positions.data()+index*2;
        small(222+pos[0],58+pos[1]+hud_y,i==sim.player?"%":"\234");
    };
    for (int i=0;i<cars;++i) if(i!=sim.player) dot(i);
    dot(sim.player);
    unsigned speed=car.speed/0xdbd;
    for(int i=2;i>=0;--i) {
        stamp(f,common.speed_digits.data()+(speed%10)*256,16,16,248+16*i,176+hud_y);
        speed/=10;
    }
    stamp(f,common.speed_digits.data()+10*256,16,16,298,176+hud_y);
    small(8,181+hud_y,"\357`|$;");
    char credit[2]={char('0'+std::clamp(sim.credits,0,9)),0};small(44,180+hud_y,credit);
    const int phase = lamp_phase(sim);
    if (phase >= 0) {
        for(int i=0;i<4;++i) icon(i==phase?17+i:21,96+i*32,84);
    }
    if (overlay.demonstration) {
        small((width - 13 * 8) / 2, 40 + hud_y, "demonstration");
    }
    if (overlay.paused||sim.race.finished()) {
        for (int y=65;y<135;++y) for(int x=64;x<256;++x) if ((x+y)%2==0) f[y*width+x]=0;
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
    std::fill_n(f.begin(),width,0);
    std::fill(f.end()-width,f.end(),0);
}
}

bool RoadRenderer::draw_if_changed(const RaceSimulation& sim, const CourseAssets& assets,
                                   const RoadOverlay& overlay)
{
    const std::array state{sim.race.ticks, sim.camera.x, sim.camera.y, sim.camera.slope, sim.camera.yaw,
                           sky_front_x(sim.camera), sky_back_x(sim.camera),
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
    Projection view_of_race{sim, assets};
    RoadFrame world;
    Canvas canvas{world, {}, {}, {}};
    background(world,view_of_race);
    scenery(canvas,view_of_race,true);
    draw_ground(canvas,view_of_race);
    canvas.depths.fill(0);
    scenery(canvas,view_of_race);
    draw_moving_objects(canvas,view_of_race);
    vehicles(canvas,view_of_race);
    draw_car_impacts(canvas, world, view_of_race);
    present_road_view(world,frame,assets,sim.field[sim.player].steer);
    hud(frame,sim,assets,overlay);
}
}
