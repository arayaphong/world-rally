#include "road.h"
extern "C" {
#include "front_font.h"
}
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <limits>

namespace scotland {
namespace {
constexpr int view = 2624;
struct Vertex { int x,y,z; };
struct Wall { int color, texture; Vertex v[4]; };
#include "road_walls.inc"

using Frame = std::array<uint8_t, width * height>;

void stamp(Frame& frame, const uint8_t* pixels, int w, int h, int x, int y)
{
    for (int sy=std::max(0,-y); sy<std::min(h,height-y); ++sy)
        for (int sx=std::max(0,-x); sx<std::min(w,width-x); ++sx) {
            uint8_t value = pixels[sy*w+sx];
            if (value) frame[(y+sy)*width+x+sx] = value;
        }
}

struct Projection {
    const Race& race;
    double origin, altitude, eye_x, heading, grade;
    std::array<double, view/section+5> centers{};
    explicit Projection(const Race& r): race(r), origin(r.field[r.player].progress),
        altitude(r.course.elevation_at(origin)+286), eye_x(r.field[r.player].lateral),
        heading(r.course.heading_at(origin)),
        grade((r.course.elevation_at(origin+32)-r.course.elevation_at(origin-32))/64.)
    {
        for (size_t i=1; i<centers.size(); ++i) {
            double angle=r.course.heading_at(origin+(double(i)-1.5)*section)-heading;
            centers[i]=centers[i-1]+std::sin(angle)*section*4;
        }
    }
    double center(double z) const
    {
        double index=std::clamp(z/section,0.,double(centers.size()-2));
        int i=int(index);
        return centers[i]+(centers[i+1]-centers[i])*(index-i);
    }
    double ground_y(double z) const
    {
        return altitude - race.course.elevation_at(origin+z-section) + grade*(z-section);
    }
    double sx(double x,double z) const { return 160+(x-eye_x+center(z))*64/z; }
    double sy(double y,double z) const { return 100+(ground_y(z)+y)*64/z; }
};

struct Canvas {
    Frame& pixels;
    // Reciprocal depth also clips scenery and cars against the crests of hills.
    std::array<float, width*height> depths{};
    void dot(int x,int y,uint8_t color,float reciprocal)
    {
        int k=y*width+x;
        if (reciprocal >= depths[k]) { depths[k]=reciprocal; pixels[k]=color; }
    }
};

int wrap(int n,int d) { return (n%d+d)%d; }

void background(Frame& frame,const Projection& p)
{
    auto& c=p.race.course;
    const auto& back=c.sky; const auto& front=c.skyline;
    int pan=int((p.heading-c.heading_at(c.length()-1000))*320/3.14159265);
    int by=int(p.altitude*64/2048), fy=int(p.altitude*64/2368);
    for (int y=0; y<height; ++y) {
        int br=std::clamp(y-by,0,int(back.h)-1)*int(back.w);
        int fr=std::clamp(y-fy,0,int(front.h)-1)*int(front.w);
        for (int x=0; x<width; ++x) {
            uint8_t fg=front.pixels[fr+wrap(x+pan,int(front.w))];
            frame[y*width+x]=fg ? fg : back.pixels[br+wrap(x+pan/2,int(back.w))];
        }
    }
}

void draw_ground(Canvas& canvas, const Projection& p)
{
    const auto& c=p.race.course;
    double near_z=section;
    double sub=p.origin-std::floor(p.origin/section)*section;
    double far_z=near_z+section-sub;
    int row_index=int(std::floor(p.origin/section));
    for (; near_z<view; ++row_index,near_z=far_z,far_z+=section) {
        const auto& tile=c.segment_at(row_index);
        double near_y=p.sy(0,near_z), far_y=p.sy(0,far_z);
        if (far_y>=near_y) continue;
        int first=std::max(0,int(std::ceil(far_y))), last=std::min(199,int(std::ceil(near_y)));
        for (int y=first; y<last; ++y) {
            double t=(near_y-y)/(near_y-far_y);
            double iz=(1-t)/near_z+t/far_z;
            double z=1/iz;
            double tex_row=p.origin+z-section;
            int ty=wrap(int(std::floor(tex_row)),section)/2;
            double road_w=51200.*iz;
            double road_left=p.sx(0,z)-road_w*.5;
            int shade=std::clamp(int((z-64)/-160)+3,0,3);
            for (int x=0; x<width; ++x) {
                double u=(x-road_left)/road_w;
                unsigned surface=tile.surface[u<0?0:u>=1?2:1];
                int tx=std::clamp(int((u-std::floor(u))*640),0,639);
                uint8_t color=c.ground.pixels[(surface*32+ty)*640+tx];
                canvas.dot(x,y,uint8_t(color+shade),float(iz));
            }
        }
    }
}

struct ScreenVertex { double x,y,iz,u,v; };
double edge(const ScreenVertex& a,const ScreenVertex& b,double x,double y)
{
    return (x-a.x)*(b.y-a.y)-(y-a.y)*(b.x-a.x);
}

void triangle(Canvas& out,const ScreenVertex& a,const ScreenVertex& b,const ScreenVertex& c,
              const Image* texture,uint8_t flat)
{
    double area=edge(a,b,c.x,c.y);
    if (std::abs(area)<.01) return;
    int xmin=std::max(0,int(std::floor(std::min({a.x,b.x,c.x}))));
    int xmax=std::min(width-1,int(std::ceil(std::max({a.x,b.x,c.x}))));
    int ymin=std::max(0,int(std::floor(std::min({a.y,b.y,c.y}))));
    int ymax=std::min(height-1,int(std::ceil(std::max({a.y,b.y,c.y}))));
    for (int y=ymin; y<=ymax; ++y) for (int x=xmin; x<=xmax; ++x) {
        double t1=edge(b,c,x+.5,y+.5)/area,t2=edge(c,a,x+.5,y+.5)/area,t3=1-t1-t2;
        if (t1<0 || t2<0 || t3<0) continue;
        double iz=t1*a.iz+t2*b.iz+t3*c.iz;
        uint8_t color=flat;
        if (texture) {
            double u=(t1*a.u+t2*b.u+t3*c.u)/iz;
            double v=(t1*a.v+t2*b.v+t3*c.v)/iz;
            int tx=std::clamp(int(u*texture->w),0,int(texture->w)-1);
            int ty=std::clamp(int(v*texture->h),0,int(texture->h)-1);
            color=texture->pixels[ty*texture->w+tx];
            if (color==0) continue;
        }
        out.dot(x,y,color,float(iz));
    }
}

void draw_wall(Canvas& out,const Projection& p,const Object& o,double depth)
{
    const auto& wall=walls[o.id-0x1000];
    ScreenVertex v[4];
    for (int i=0; i<4; ++i) {
        const auto& corner=wall.v[i];
        double z=std::max(8.,depth+corner.z),iz=1/z;
        v[i]={p.sx(o.x+corner.x,z),p.sy(o.y+corner.y,z),iz,
              (i==1||i==2)?iz:0.,i>=2?iz:0.};
    }
    const Image* texture=wall.texture>=0 ? &p.race.course.textures.at(wall.texture) : nullptr;
    triangle(out,v[0],v[1],v[2],texture,uint8_t(wall.color));
    triangle(out,v[0],v[2],v[3],texture,uint8_t(wall.color));
}

void sprite(Canvas& out,const Image& src,double center_x,double bottom_y,double scale,double depth,
            bool human_body=false)
{
    if (depth<8 || scale<=0) return;
    int w=std::max(1,int(src.w*scale)),h=std::max(1,int(src.h*scale));
    int x0=int(center_x-w*.5),y0=int(bottom_y-h);
    for (int y=std::max(0,y0);y<std::min(height,y0+h);++y) {
        unsigned source_y=unsigned(y-y0)*src.h/h;
        for (int x=std::max(0,x0);x<std::min(width,x0+w);++x) {
            unsigned source_x=unsigned(x-x0)*src.w/w;
            uint8_t color=src.pixels[source_y*src.w+source_x];
            if (!color) continue;
            // ROAD blue player body uses the second 32-colour ramp.
            if (human_body && color>=128 && color<192) color^=32;
            out.dot(x,y,color,float(1/depth));
        }
    }
}

void scenery(Canvas& canvas,const Projection& p)
{
    const auto& c=p.race.course;
    int index=int(std::floor(p.origin/section));
    double start=section-(p.origin-index*section);
    for (int i=0;i<view/section+1;++i) {
        const auto& row=c.segment_at(index+i);
        for (const auto& object:c.groups[row.group]) {
            double z=start+i*section+object.z;
            if (z<54 || z>=view) continue;
            if (object.id>=0x1000) draw_wall(canvas,p,object,z);
            else {
                const Image& src=c.objects[object.id];
                // ROAD +0x343d8 generates billboard sizes at four-unit depth intervals.
                double scale=64/std::max(64.,std::floor(z/4)*4);
                sprite(canvas,src,p.sx(object.x,z),p.sy(object.y,z)+src.h*scale*.5,scale,z);
            }
        }
    }
}

void vehicles(Canvas& canvas,const Projection& p)
{
    const auto& race=p.race;
    for (int i=0;i<cars;++i) {
        const Car& car=race.field[i];
        bool human=i==race.player;
        double relative=std::remainder(car.progress-p.origin,double(race.course.length()));
        // +0x51eb3 shifts the list origin back 16, then +0x52036 adds 48.
        double z=64+relative;
        if (z<64||z>view) continue;
        double x=human ? 160 : p.sx(car.lateral,z);
        double elevation=p.race.course.elevation_at(p.origin)-p.race.course.elevation_at(car.progress);
        double foot=100+(93+elevation+p.grade*relative)*64/z;
        double scale=std::min(1.,64/(z-8));
        int side=std::clamp(int(std::round((car.lateral-p.eye_x)/z*2+car.steer*.36)),-4,4);
        int pose=(human?18:9)+4+side;
        const auto& body=race.course.body[pose];
        const auto& driver=race.course.driver[car.id][pose];
        sprite(canvas,body,x,foot,scale,z-.25,human);
        sprite(canvas,driver,x,foot-body.h*scale*.49,scale,z-.5);
    }
}

void time_text(const Course& course,Frame& pixels,int row,unsigned ticks)
{
    char text[16];
    std::snprintf(text,sizeof(text),"%02u[%02u]%02u",(ticks/4200)%100,(ticks/70)%60,ticks%70*100/70);
    front_text(pixels.data(),course.font8.data(),8,8,99,4,row,text);
}

void hud(Race& r)
{
    auto& f=r.frame; const auto& c=r.course; const Car& car=r.field[r.player];
    const auto small=[&](int x,int y,const char* text) {
        front_text(f.data(),c.font8.data(),8,8,99,x,y,text);
    };
    const auto big=[&](int x,int y,const char* text) {
        front_text(f.data(),c.font16.data(),16,16,43,x,y,text);
    };
    const auto icon=[&](int n,int x,int y){stamp(f,c.icons.data()+n*1024,32,32,x,y);};
    icon(r.rank-1,269,6);
    icon(8,144,3);
    small(4,6,"  time"); small(4,25,"lap time"); small(4,43,"best lap");
    time_text(c,f,16,r.ticks);time_text(c,f,34,r.ticks-car.lap_start);time_text(c,f,52,car.best_lap);
    small(24,74,"lap");
    const int lap=std::clamp(car.lap,0,r.limit);
    stamp(f,c.lap_digits.data()+128*lap,8,16,24,83);
    stamp(f,c.lap_digits.data()+1280,8,16,32,83);
    stamp(f,c.lap_digits.data()+128*r.limit,8,16,40,83);
    stamp(f,c.outline.data(),96,96,224,60);
    auto dot=[&](int i) {
        int index=(int(r.field[i].progress)/section)%int(c.rows.size());
        const auto* pos=c.minimap_positions.data()+index*2;
        small(222+pos[0],58+pos[1],i==r.player?"%":"\234");
    };
    for (int i=0;i<cars;++i) if(i!=r.player) dot(i);
    dot(r.player);
    unsigned speed=car.speed/0xdbd;
    for(int i=2;i>=0;--i) {
        stamp(f,c.speed_digits.data()+(speed%10)*256,16,16,248+16*i,176);
        speed/=10;
    }
    stamp(f,c.speed_digits.data()+10*256,16,16,298,176);
    small(8,181,"\357`|$;");
    char credit[2]={char('0'+std::clamp(r.credits,0,9)),0};small(44,180,credit);
    if (r.countdown>0 || r.ticks<55) {
        int phase=r.countdown ? std::min(2,(210-r.countdown)/70) : 3;
        for(int i=0;i<4;++i) icon(i==phase?17+i:21,96+i*32,84);
    }
    if (r.paused||r.finished) {
        for (int y=65;y<135;++y) for(int x=64;x<256;++x) if ((x+y)%2==0) f[y*width+x]=0;
        if(r.finished) {big(96,78,"finished");small(96,108,"enter to return");}
        else {
            big(112,70,"paused");
            small(124,99,r.quit_selected?"  resume":"> resume");
            small(124,115,r.quit_selected?"> quit":"  quit");
        }
    }
    std::fill_n(f.begin(),width,0);
    std::fill(f.end()-width,f.end(),0);
}
}
void Race::draw()
{
    Projection view_of_race(*this);
    Canvas canvas{frame};
    background(frame,view_of_race);
    draw_ground(canvas,view_of_race);
    scenery(canvas,view_of_race);
    vehicles(canvas,view_of_race);
    hud(*this);
}
}
