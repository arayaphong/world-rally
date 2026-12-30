// The road of the 3D renderer as the graphics card draws it, against the DOS picture: world_flight GAME_ROOT OUTPUT_DIR [COURSE [road|things|solid|sprites|motion|speed]]
// The same laps as in tests/native/verify_3d_flight.cpp, but with the edges that a card has painted at 320x200. This is
// one program for WebGL 2 in a browser and for OpenGL ES 3 on a PC. scripts/verify_3d_gpu.py builds and runs both.
#include "gl_world.h"
#include "road_edges.h"
#include "silent_host.h"
#include "thing_check.h"
#include "world_renderer.h"
#include "road_render.h"
#include "sprites/road_view.h"
#include <chrono>
#include <cstdlib>
#include <cstring>
#include <map>
#include <memory>
#include <format>
#include <numbers>
#include <sstream>
#include <stdexcept>

#ifdef __EMSCRIPTEN__
#include <emscripten.h>
#include <emscripten/html5.h>
#else
#include <EGL/egl.h>
#include <EGL/eglext.h>
#endif

namespace {
constexpr int large = 4; // scale of the pictures for people

void open_card()
{
#ifdef __EMSCRIPTEN__
    EmscriptenWebGLContextAttributes wanted;
    emscripten_webgl_init_context_attributes(&wanted);
    wanted.majorVersion = 2;
    wanted.antialias = false;
    require(emscripten_webgl_make_context_current(emscripten_webgl_create_context("#world", &wanted)) == EMSCRIPTEN_RESULT_SUCCESS, "WebGL 2");
#else
    const auto display = eglGetPlatformDisplay(EGL_PLATFORM_SURFACELESS_MESA, EGL_DEFAULT_DISPLAY, nullptr);
    require(eglInitialize(display, nullptr, nullptr), "eglInitialize");
    const EGLint wanted[] = {EGL_RENDERABLE_TYPE, EGL_OPENGL_ES3_BIT, EGL_SURFACE_TYPE, EGL_PBUFFER_BIT, EGL_NONE};
    EGLConfig config;
    EGLint found = 0;
    require(eglChooseConfig(display, wanted, &config, 1, &found) && found, "eglChooseConfig");
    const EGLint version[] = {EGL_CONTEXT_CLIENT_VERSION, 3, EGL_NONE};
    require(eglMakeCurrent(display, EGL_NO_SURFACE, EGL_NO_SURFACE, eglCreateContext(display, config, EGL_NO_CONTEXT, version)), "eglMakeCurrent");
#endif
    std::printf("Drawn by %s\n", reinterpret_cast<const char*>(glGetString(GL_RENDERER)));
}

// A picture in the memory of the card. Samples smooth the lines of the pictures for people.
class Target {
public:
    Target(int width, int height, int samples) : width_(width), height_(height)
    {
        glGenFramebuffers(2, frames_);
        glGenRenderbuffers(3, buffers_);
        const auto attach = [&](GLuint frame, GLuint buffer, GLenum format, GLenum place, int count) {
            glBindFramebuffer(GL_FRAMEBUFFER, frame);
            glBindRenderbuffer(GL_RENDERBUFFER, buffer);
            glRenderbufferStorageMultisample(GL_RENDERBUFFER, count, format, width, height);
            glFramebufferRenderbuffer(GL_FRAMEBUFFER, place, GL_RENDERBUFFER, buffer);
        };
        attach(frames_[1], buffers_[2], GL_RGBA8, GL_COLOR_ATTACHMENT0, 0);
        attach(frames_[0], buffers_[0], GL_RGBA8, GL_COLOR_ATTACHMENT0, samples);
        attach(frames_[0], buffers_[1], GL_DEPTH_COMPONENT24, GL_DEPTH_ATTACHMENT, samples);
        require(glCheckFramebufferStatus(GL_FRAMEBUFFER) == GL_FRAMEBUFFER_COMPLETE, "a framebuffer");
    }
    // RGBA, from the lowest row on.
    std::vector<std::uint8_t> draw(GlWorld& world, const wrf_world_picture& picture)
    {
        glBindFramebuffer(GL_FRAMEBUFFER, frames_[0]);
        world.draw(picture, width_, height_);
        glBindFramebuffer(GL_DRAW_FRAMEBUFFER, frames_[1]);
        glBlitFramebuffer(0, 0, width_, height_, 0, 0, width_, height_, GL_COLOR_BUFFER_BIT, GL_NEAREST);
        glBindFramebuffer(GL_READ_FRAMEBUFFER, frames_[1]);
        std::vector<std::uint8_t> pixels(static_cast<std::size_t>(width_ * height_) * 4);
        glReadPixels(0, 0, width_, height_, GL_RGBA, GL_UNSIGNED_BYTE, pixels.data());
        const auto error = glGetError();
        require(error == GL_NO_ERROR, "OpenGL reports " + std::to_string(error));
        return pixels;
    }
    void save(const std::string& path, const std::vector<std::uint8_t>& pixels) const
    {
        std::ofstream out(path, std::ios::binary);
        out << "P6\n" << width_ << ' ' << height_ << "\n255\n";
        for (int y = height_ - 1; y >= 0; --y)
            for (int x = 0; x < width_; ++x) out.write(reinterpret_cast<const char*>(&pixels[static_cast<std::size_t>(y * width_ + x) * 4]), 3);
        require(out.good(), "cannot write " + path);
    }

private:
    int width_, height_;
    GLuint frames_[2]{}, buffers_[3]{};
};

// The host of the renderer, with a graphics card.
struct CardHost {
    wrf_host_with_world services{};
    std::string root;
    GlWorld world;
    wrf_world_picture asked{};
    std::vector<std::int16_t> bends;
    std::vector<wrf_world_line> lines, moving_lines; // copies of what the renderer sent
    std::vector<wrf_world_vertex> triangles, moving_triangles;

    explicit CardHost(std::string folder) : root(std::move(folder))
    {
        auto& base = services.base.base.base.base.base.base;
        base = silent_host(this, [](void* c, const char* path, std::uint64_t offset, std::uint8_t* out, std::uint32_t capacity, std::uint32_t* got) {
            return read_file(&static_cast<CardHost*>(c)->root, path, offset, out, capacity, got);
        });
        base.struct_size = sizeof(services);
        services.load_world = [](void* c, const wrf_world_model* model, const wrf_world_textures* textures) {
            auto& self = *static_cast<CardHost*>(c);
            self.world.load(*model, *textures);
            self.lines.assign(model->lines, model->lines + model->line_count);
            self.triangles.assign(model->triangles, model->triangles + model->triangle_vertex_count);
            return 0;
        };
        services.draw_world = [](void* c, const wrf_world_picture* picture) {
            auto& self = *static_cast<CardHost*>(c);
            self.asked = *picture;
            self.bends.assign(picture->bends, picture->bends + picture->bend_count);
            self.asked.bends = self.bends.data();
            const wrf_world_model& moving = picture->moving;
            self.moving_triangles.assign(moving.triangles, moving.triangles + moving.triangle_vertex_count);
            self.moving_lines.assign(moving.lines, moving.lines + moving.line_count);
            self.asked.moving = {self.moving_triangles.data(), moving.triangle_vertex_count, self.moving_lines.data(), moving.line_count};
            return 0;
        };
    }
    wrf::Host host() const { return wrf::Host(services.base.base.base.base.base.base); }
};

// How the last step of the sprites moves the picture of the world, measured from the pixels that it copies: the best
// straight way from the middles of the pixels of the picture to those of the world.
struct Turn {
    std::array<double, 3> x{}, y{}; // the world is x[0] * column + x[1] * row + x[2]

    Spot to_world(double column, double row) const { return {x[0] * column + x[1] * row + x[2], y[0] * column + y[1] * row + y[2]}; }
    Spot to_picture(const Spot& at) const
    {
        const double size = x[0] * y[1] - x[1] * y[0], right = at.x - x[2], down = at.y - y[2];
        return {(y[1] * right - x[1] * down) / size, (x[0] * down - y[0] * right) / size};
    }
};

Turn measure_turn(int rotation, int tilt)
{
    std::array<std::int16_t, 512> sine; // the same numbers as in SIN512.BIN
    for (int i = 0; i < 512; ++i) sine[i] = static_cast<std::int16_t>(std::lround(256 * std::sin(i * std::numbers::pi / 256)));
    // Which column and which row of the world each pixel comes from. Black pixels have no source.
    const auto copied = [&](auto number) {
        std::array<wrf::Frame, 2> pictures; // the number needs two digits
        for (int digit = 0; digit < 2; ++digit) {
            wrf::Frame world;
            for (int y = 0; y < road::height; ++y)
                for (int x = 0; x < road::width; ++x) world[y, x] = static_cast<std::uint8_t>(1 + (digit ? number(x, y) / 100 : number(x, y) % 100));
            road::draw_turned(pictures[digit], world, sine, rotation, tilt);
        }
        return pictures;
    };
    const auto columns = copied([](int x, int) { return x; }), rows = copied([](int, int y) { return y; });
    // Least squares around the middle of the pixels used, away from the borders, where ROAD repeats pixels.
    std::vector<std::array<double, 4>> pairs;
    std::array<double, 4> middle{};
    for (int y = 30; y < 165; ++y)
        for (int x = 20; x < 300; ++x) {
            const std::array<double, 4> pair{x + .5, y + .5, (columns[0][y, x] - 1) + 100. * (columns[1][y, x] - 1) + .5,
                                             (rows[0][y, x] - 1) + 100. * (rows[1][y, x] - 1) + .5};
            pairs.push_back(pair);
            for (int i = 0; i < 4; ++i) middle[i] += pair[i];
        }
    for (double& part : middle) part /= double(pairs.size());
    double xx = 0, yy = 0, xu = 0, yu = 0, xv = 0, yv = 0; // the pixels fill a rectangle, so x and y are independent
    for (const auto& pair : pairs) {
        const double x = pair[0] - middle[0], y = pair[1] - middle[1], u = pair[2] - middle[2], v = pair[3] - middle[3];
        xx += x * x, yy += y * y, xu += x * u, yu += y * u, xv += x * v, yv += y * v;
    }
    const auto line = [&](double a, double b, double to) { return std::array{a, b, to - a * middle[0] - b * middle[1]}; };
    return {line(xu / xx, yu / yy, middle[2]), line(xv / xx, yv / yy, middle[3])};
}

// The middles of the pixels with the color of the edges of the road, in the world before it turns.
std::vector<Spot> painted_edges(const std::vector<std::uint8_t>& pixels, const Turn& turn)
{
    std::vector<Spot> found;
    for (int y = 0; y < road::height; ++y)
        for (int x = 0; x < road::width; ++x) {
            const auto* p = &pixels[static_cast<std::size_t>((road::height - 1 - y) * road::width + x) * 4];
            if (p[0] == 255 && p[1] == 224 && p[2] == 96) found.push_back(turn.to_world(x + .5, y + .5));
        }
    return found;
}

void compare(const road::CourseStrip& strip, const road::WorldView& view, const std::vector<Spot>& painted, const Turn& turn, int moment, Result& result)
{
    const Edges drawn = edges_of(strip, view);
    const auto breaks = breaks_of(drawn);
    const SpriteGround sprites(view, breaks);
    const double foot = std::max(foot_of(drawn[0]), foot_of(drawn[1]));
    double top = road::height;
    std::vector<Line> edges;
    for (int side = 0; side < 2; ++side) {
        if (!drawn[side].empty()) top = std::min(top, drawn[side].back().b.y);
        for (const Spot& spot : sprites.spots[side]) {
            if (spot.y > foot_of(drawn[side])) { ++result.below_hills; continue; }
            const Spot shown = turn.to_picture({spot.x, spot.y + .5});
            if (!on_screen(shown) || shown.x < 3 || shown.x > road::width - 3 || shown.y < 3) continue; // the painted edge can lie just outside
            double best = 1e9;
            for (const Spot& at : painted) best = std::min(best, std::hypot(at.x - spot.x, at.y - spot.y - .5));
            result.add(best, rounding_of(view, spot.depth), moment);
        }
        for (Line line : sprites.edges[side]) {
            line.a.y += .5;
            line.b.y += .5;
            edges.push_back(line);
        }
    }
    // The pixels of an enlarged picture lie between the rows of the sprites, and a flat road can go far to the side in
    // one row. So the first and the last row that both have is one further in.
    const double between = view.camera.rotation ? 1 : 0;
    for (const Spot& at : painted) {
        if (near_break(at.y - .5, breaks, 2 + between) || at.y < top + 2.5 + between || at.y > std::min(foot, road::height - 1.) - between) continue;
        // The deepest road in this row has the most rounding.
        double depth = 64;
        for (const auto& row : sprites.spots)
            for (const Spot& spot : row)
                if (std::abs(spot.y + .5 - at.y) < 1) depth = std::max(depth, spot.depth);
        result.add(distance_to(at, edges), rounding_of(view, depth), moment);
    }
    result.end_moment();
}

std::string picture_name(const std::string& out, Motion motion, std::uint32_t id, const std::string& kind, int step)
{
    return std::format("{}/{}-{}-{}-{}.ppm", out, motions[motion], id, kind, step);
}

// The bare road, since things hide its edges.
void check_road(const std::string& root, const std::string& out, std::uint32_t id, std::uint8_t rotation)
{
    CardHost card(root);
    const wrf::Host host = card.host();
    const auto& course = *road::find_course_config(id);
    const auto track = road::load_track(host, course);
    auto look = road::look_of(course, track);
    look.things.clear();
    const road::CourseStrip strip(look);
    const auto renderer = road::make_world_renderer("3d/wireframe", host, look, nullptr);
    std::map<int, Turn> turns;
    Target exact(road::width, road::height, 0), smooth(road::width * large, road::height * large, 4);
    wrf::Frame frame;
    std::array<Result, 3> results;
    const int often = track.length() / 7 / 3;
    go_around(host, course, [&](Motion motion, int step, const road::RaceSimulation&, road::WorldView view) {
        view.cars.clear();
        view.moving.clear();
        renderer->draw(frame, view);
        const int tilt = view.camera.tilt;
        if (!turns.contains(tilt)) turns[tilt] = measure_turn(rotation, tilt);
        const Turn& turn = turns[tilt];
        compare(strip, view, painted_edges(exact.draw(card.world, card.asked), turn), turn, step, results[motion]);
        if (step % often == 0)
            smooth.save(picture_name(out, motion, id, "road" + std::to_string(rotation), step), smooth.draw(card.world, card.asked));
    }, rotation);
    std::printf("The picture turns by up to %d/512, in %zu positions\n", std::max(-turns.begin()->first, turns.rbegin()->first), turns.size());
    require(static_cast<int>(turns.size()) == 6 * rotation + 1, "every position");
    report(id, results);
}

// Without the shadow on the ground, which models do not have.
std::vector<road::ScaledSprite> load_pictures(const wrf::Host& host, const road::CourseLook& look, const road::Models& models, const road::StripStyle& style)
{
    std::vector<road::ScaledSprite> pictures;
    std::map<unsigned, std::array<unsigned, 4>> bodies; // from make_3d_courses.py. Scotland has no such file.
    if (const auto file = host.try_read(std::format("assets/MODELS/{}/bodies.txt", look.level))) {
        std::istringstream text(std::string(file->begin(), file->end()));
        for (unsigned number; text >> number;) for (auto& side : bodies[number]) text >> side;
    }
    for (unsigned i = 0; i < look.object_count; ++i) {
        auto image = wrf::load_image(host, std::format("assets/OBJS/OBJS{}/{:02}.png", look.level, i));
        constexpr wrf::Color shadow{27, 0, 0};
        const auto& model = models.objects[i];
        if (!model || (!style.paints() && model->lines.empty())) {
            // A box has the size of the whole picture.
        } else if (const auto body = bodies.find(i); body != bodies.end()) {
            const auto [left, top, right, bottom] = body->second;
            for (std::size_t at = 0; at < image.pixels.size(); ++at) {
                const auto x = static_cast<unsigned>(at % image.width), y = static_cast<unsigned>(at / image.width);
                if (x < left || x >= right || y < top || y >= bottom) image.pixels[at] = 0;
            }
        } else for (auto& pixel : image.pixels) if (image.palette[pixel] == shadow) pixel = 0;
        pictures.emplace_back(road::Sprite{image.width, image.height, std::move(image.pixels)});
    }
    return pictures;
}

// Everything beside the road and on it.
void check_things(const std::string& root, const std::string& out, std::uint32_t id, std::string_view name, const road::StripStyle& style)
{
    CardHost card(root);
    const wrf::Host host = card.host();
    const auto& course = *road::find_course_config(id);
    const auto track = road::load_track(host, course);
    const auto look = road::look_of(course, track);
    const road::CourseStrip strip(look);
    const auto renderer = road::make_world_renderer(name, host, look, nullptr);
    const road::Shapes shapes{road::load_sizes(host, look.level, look.object_count), road::load_models(host, look.level, look.object_count), {}};
    const road::Shapes bodies = without_shadows(shapes);
    const StandingThings standing(style, strip, shapes, lines_of(card.lines, card.triangles), load_pictures(host, look, shapes.models, style));
    std::printf("Course %u %s: %zu of %zu things have models, %zu lines, %zu triangles\n", id, std::string(name).c_str(), standing.modeled(), standing.count(), card.lines.size(), card.triangles.size() / 3);
    const auto car_image = wrf::load_image(host, "assets/DATA/CARS/base/13.png");
    Target exact(road::width, road::height, 0), smooth(road::width * large, road::height * large, 4);
    wrf::Frame frame;
    Errors objects("objects"), walls("walls"), cars("cars", .95), moving("moving objects");
    const int often = track.length() / 7 / 6;
    std::uint32_t most_lines = 0, most_triangles = 0;
    go_around(host, course, [&](Motion motion, int step, const road::RaceSimulation&, const road::WorldView& view) {
        if (step % often == 0) {
            renderer->draw(frame, view);
            smooth.save(picture_name(out, motion, id, std::string(style.paints() ? "solid" : "things"), step), smooth.draw(card.world, card.asked));
        }
        if (step % 9) return;
        // Cars that drive straight on, since the turned ones have other pictures.
        auto straight = view;
        straight.impacts.clear();
        for (road::ViewCar& car : straight.cars) car = {.driver = car.driver, .player = car.player, .lateral = car.lateral, .depth = car.depth, .height = car.height};
        renderer->draw(frame, straight);
        most_lines = std::max(most_lines, card.asked.line_count);
        most_triangles = std::max(most_triangles, card.asked.vertex_count / 3);
        auto expected = standing.in(view, objects, walls);

        const road::Projection sprites(view);
        const road::StripCamera camera(view);
        // The style makes each body once more, to tell which of the lines are its own.
        const Ring sent = lines_of(card.moving_lines, card.moving_triangles);
        std::size_t next = 0;
        const auto ring_of = [&](int depth, auto add) {
            const road::StripPoint place{0, 0, camera.distance_of(static_cast<float>(depth))};
            road::Mesh alone, body;
            add(alone, place, shapes);
            add(body, place, bodies);
            const std::size_t without_shadow = next + lines_of(body.lines, body.triangles).size();
            Ring ring;
            const Ring own = lines_of(alone.lines, alone.triangles);
            require(!own.empty() && next + own.size() <= sent.size(), "each body is drawn");
            for (const auto& line : own) {
                if (next < without_shadow && std::abs(line.from.place[2] - place.distance) < .01 && std::abs(line.to.place[2] - place.distance) < .01) ring.push_back(sent[next]);
                ++next;
            }
            require(!ring.empty(), "a body has a shape");
            return ring;
        };
        for (const road::ViewThing& thing : straight.moving) {
            if (thing.id >= standing.pictures().size()) continue;
            const Ring ring = ring_of(thing.depth, [&](road::Mesh& mesh, const road::StripPoint& place, const road::Shapes& shapes) { style.add_object(mesh, thing, place, shapes); });
            if (thing.depth >= road::nearest_object)
                expected.push_back({ring, standing.box_of(sprites, thing), Expected::middle, &moving, std::format("moving object {} at the depth {}", thing.id, thing.depth)});
        }
        for (const road::ViewCar& car : straight.cars) {
            const Ring ring = ring_of(car.depth, [&](road::Mesh& mesh, const road::StripPoint& place, const road::Shapes& shapes) { style.add_car(mesh, car, place, shapes, view.ticks); });
            if (car.depth < road::nearest_car) continue;
            // As in WorldPainter::draw_car, but the anchors of its poses belong to the pictures.
            const int size_depth = car.depth - 8;
            const auto scaled = [&](int size) { return std::clamp(size * 64 / size_depth, 1, size); };
            const int x = road::Projection::column(car.player ? car.lateral + view.camera.x : sprites.car_x(car.lateral, car.depth), car.depth);
            // ROAD draws a car up to three rows lower the further away it is. A solid one would sink into the road, so
            // this row leaves that out.
            const int low = static_cast<int>(std::int64_t{car.depth - road::section} * 0xe00 >> 10) / car.depth;
            const int y = sprites.car_row(sprites.car_drop(car.height), car.depth) - low + std::min(4, (256 * 65536 / size_depth + 32768) >> 16);
            const int width = scaled(car_image.width), height = scaled(car_image.height);
            auto box = StandingThings::opaque_part(car_image.view(), x - width / 2, y - height / 2, width, height);
            if (shapes.models.car) {
                // The lower end from the middle and the exact size. Its size in the picture is rounded, and does not
                // grow when a car is nearer than that of the player. A solid car has to, or it would leave the road.
                const auto whole = StandingThings::opaque_part(car_image.view(), 0, 0, car_image.width, car_image.height);
                const double grown = 64. / (car.depth < road::section ? car.depth : std::max(size_depth, road::section));
                box.bottom = (box.top + box.bottom) / 2. + (whole.bottom - whole.top) / 2. * grown;
            }
            expected.push_back({ring, box,
                                shapes.models.car ? Expected::wheels : Expected::middle, &cars, std::format("car at the depth {} after {}", car.depth, step)});
        }
        require(next == sent.size(), "no other bodies");

        RingCheck::run(std::move(expected), [&](const std::vector<wrf_world_line>& lines) {
            auto picture = card.asked;
            picture.vertex_count = picture.line_count = 0;
            picture.backdrop = nullptr;
            picture.moving = {nullptr, 0, lines.data(), static_cast<std::uint32_t>(lines.size())};
            return exact.draw(card.world, picture);
        }, 4); // rows that ROAD moves the picture up
    });
    std::printf("Course %u, every ninth moment, up to %u triangles and %u lines in a picture\n", id, most_triangles, most_lines);
    for (const Errors* errors : {&objects, &walls, &cars, &moving}) if (errors->measured || errors == &objects) errors->report();
    std::fflush(stdout);
    for (const Errors* errors : {&objects, &walls, &cars, &moving}) errors->check();
}

// Things that a race shows only now and then: all rivals, weapons with their pieces, dust, water and sparks.
void add_rare_things(road::WorldView& view, int moment)
{
    std::erase_if(view.cars, [](const road::ViewCar& car) { return !car.player; });
    if (view.cars.empty()) return;
    view.moving.clear();
    view.cars[0].spray = moment % 2 ? road::TyreSpray::water : road::TyreSpray::dust;
    view.cars[0].steering = moment % 3 - 1;
    const auto level = [&](int depth) { return static_cast<std::int32_t>(view.elevation_at(depth) * 65536); };
    for (int i = 1; i < road::cars; ++i) {
        const int depth = 90 + 45 * i;
        view.cars.push_back({.driver = i, .lateral = i % 2 ? -230 + 12 * i : 200 - 12 * i, .depth = depth, .height = level(depth), .steering = (i + moment) % 3 * .5 - .5,
                             .flashes = i == 5, .named = i < 4, .spray = i % 3 == 1 ? road::TyreSpray::dust : road::TyreSpray::none});
    }
    unsigned id = 19; // of the first weapon
    for (const int lateral : {-330, -250, -150, -60, 40, 130, 210, 300})
        view.moving.push_back({id == 24 ? 28u : id, nullptr, lateral, id % 2 ? -50 : -90, 200 + 20 * (static_cast<int>(id) % 3)}), ++id;
    view.impacts = {{.age = 4 * (moment % 4), .player = true, .x = 50, .y = 0}, {.age = 8, .lateral = -120, .depth = 170, .height = level(170), .front_depth = 150}};
}

// The DOS picture on the left, then the lines and the solid shapes, for people.
// Or every tick of two seconds at four places without the lines, one after another in the file "motion".
void show_sprites(const std::string& root, const std::string& out, std::uint32_t id, bool motion)
{
    CardHost card(root), solid_card(root);
    const wrf::Host host = card.host();
    const auto& course = *road::find_course_config(id);
    const auto track = road::load_track(host, course);
    const auto look = road::look_of(course, track);
    const auto sprites = road::make_world_renderer("sprite", host, look, nullptr), lines = road::make_world_renderer("3d/wireframe", host, look, nullptr),
               solid = road::make_world_renderer("3d/solid", solid_card.host(), look, nullptr);
    const auto palette = wrf::load_image(host, std::format("assets/OBJS/OBJS{}/00.png", look.level)).palette;
    constexpr int wide = road::width * large, high = road::height * large;
    Target smooth(wide, high, 4);
    wrf::Frame frame;
    const int often = track.length() / 7 / 6;
    const auto show = [&](const road::WorldView& view, std::ofstream& file) {
        const auto picture_of = [&](road::WorldRenderer& renderer, CardHost& own) {
            wrf::Frame instruments; // and the names of the rivals
            renderer.draw(instruments, view);
            auto pixels = smooth.draw(own.world, own.asked);
            for (int y = 0; y < high; ++y)
                for (int x = 0; x < wide; ++x)
                    if (const auto index = instruments[y / large, x / large]; index != own.asked.see_through) {
                        const wrf::Color color = palette[index];
                        std::copy_n(std::array{color.r, color.g, color.b}.begin(), 3, &pixels[static_cast<std::size_t>((high - 1 - y) * wide + x) * 4]);
                    }
            return pixels;
        };
        std::vector<std::vector<std::uint8_t>> pictures{picture_of(*solid, solid_card)};
        if (!motion) pictures.insert(pictures.begin(), picture_of(*lines, card));
        sprites->draw(frame, view);
        if (!motion) file << "P6\n" << wide * 3 << ' ' << high << "\n255\n";
        for (int y = 0; y < high; ++y) {
            // The scene moves the picture of the sprites up before it shows it.
            const int row = y / large + 4;
            for (int x = 0; x < wide; ++x) {
                const wrf::Color color = row < road::height ? palette[frame[row, x / large]] : wrf::Color{};
                file.put(static_cast<char>(color.r)).put(static_cast<char>(color.g)).put(static_cast<char>(color.b));
            }
            for (const auto& pixels : pictures) for (int x = 0; x < wide; ++x) file.write(reinterpret_cast<const char*>(&pixels[static_cast<std::size_t>((high - 1 - y) * wide + x) * 4]), 3);
        }
        require(file.good(), "cannot write a picture");
    };
    if (motion) {
        std::ofstream film(out + "/motion", std::ios::binary);
        go_around(host, course, [&](Motion way, int step, const road::RaceSimulation&, const road::WorldView& view) {
            if (way == Motion::drive && step % 1100 >= 400 && step % 1100 < 540 && step < 4400) show(view, film);
        });
        return;
    }
    const auto save = [&](const road::WorldView& view, const std::string& path) {
        std::ofstream file(path, std::ios::binary);
        show(view, file);
    };
    int moment = 0;
    go_around(host, course, [&](Motion motion, int step, const road::RaceSimulation&, const road::WorldView& view) {
        if (step % often != often / 2) return;
        save(view, picture_name(out, motion, id, "sprites", step));
        if (id != 1) return; // the numbers of the things are those of Scotland
        auto busy = view;
        add_rare_things(busy, moment++);
        save(busy, picture_name(out, motion, id, "rare-sprites", step));
    });
}

// How long a picture of each style takes at the same moments, with all rivals and weapons in it.
void measure_speed(const std::string& root, std::uint32_t id)
{
    using Clock = std::chrono::steady_clock;
    struct Times {
        std::vector<double> all;

        void add(Clock::time_point from) { all.push_back(std::chrono::duration<double, std::milli>(Clock::now() - from).count()); }
        void report(const char* what)
        {
            std::ranges::sort(all);
            double sum = 0;
            for (const double time : all) sum += time;
            std::printf(" %s %.2f ms, 95%% under %.2f;", what, sum / double(all.size()), all[all.size() * 95 / 100]);
        }
    };
    struct Style {
        std::string name;
        std::unique_ptr<CardHost> card;
        std::unique_ptr<road::WorldRenderer> renderer;
        Times program{}, picture{};
        double triangles = 0, lines = 0;
    };
    std::vector<Style> styles;
    const auto& course = *road::find_course_config(id);
    auto files = std::make_unique<CardHost>(root);
    const auto track = road::load_track(files->host(), course);
    const auto look = road::look_of(course, track);
    for (const char* name : {"sprite", "3d/wireframe", "3d/solid"}) {
        auto card = std::make_unique<CardHost>(root);
        // The renderer keeps what it sent until its next picture, so nothing is copied here.
        card->services.draw_world = [](void* c, const wrf_world_picture* picture) { return static_cast<CardHost*>(c)->asked = *picture, 0; };
        auto renderer = road::make_world_renderer(name, card->host(), look, nullptr);
        styles.push_back({name, std::move(card), std::move(renderer)});
    }
    Target target(road::width * large, road::height * large, 4);
    wrf::Frame frame;
    int moment = 0;
    go_around(files->host(), course, [&](Motion motion, int step, const road::RaceSimulation&, const road::WorldView& view) {
        if (motion != Motion::drive || step % 9) return;
        auto busy = view;
        add_rare_things(busy, moment++);
        for (Style& style : styles) {
            auto start = Clock::now();
            style.renderer->draw(frame, busy);
            style.program.add(start);
            if (style.name == "sprite") continue;
            const auto& asked = style.card->asked;
            style.triangles += (asked.vertex_count + asked.moving.triangle_vertex_count) / 3;
            style.lines += asked.line_count + asked.moving.line_count;
            start = Clock::now();
            target.draw(style.card->world, asked); // reads the pixels, which waits for the card
            style.picture.add(start);
        }
    });
    for (Style& style : styles) {
        if (!style.card->triangles.empty() || !style.card->lines.empty())
            std::printf("%s, course %u in memory: %zu triangles, %.1f MB\n", style.name.c_str(), id, style.card->triangles.size() / 3,
                double(style.card->triangles.size() * sizeof(wrf_world_vertex) + style.card->lines.size() * sizeof(wrf_world_line)) / 1e6);
        std::printf("%s, %d pictures of course %u:", style.name.c_str(), moment, id);
        style.program.report("program");
        if (!style.picture.all.empty()) {
            style.picture.report("card");
            std::printf(" %.0f triangles and %.0f lines", style.triangles / moment, style.lines / moment);
        }
        std::printf("\n");
    }
}
}  // namespace

int main(int argc, char** argv)
{
    if (argc < 3 || argc > 5) return 2;
    int status = 0;
    try {
        open_card();
        const auto course = argc >= 4 ? static_cast<std::uint32_t>(std::atoi(argv[3])) : 1u;
        const bool all = argc < 5;
        if (all || !std::strcmp(argv[4], "road"))
            for (const std::uint8_t rotation : {0, 3}) check_road(argv[1], argv[2], course, rotation); // not at all, and the most
        if (all || !std::strcmp(argv[4], "things")) check_things(argv[1], argv[2], course, "3d/wireframe", road::wireframe());
        if (all || !std::strcmp(argv[4], "solid")) check_things(argv[1], argv[2], course, "3d/solid", road::solid());
        if (argc == 5 && !std::strcmp(argv[4], "sprites")) show_sprites(argv[1], argv[2], course, false);
        if (argc == 5 && !std::strcmp(argv[4], "motion")) show_sprites(argv[1], argv[2], course, true);
        if (argc == 5 && !std::strcmp(argv[4], "speed")) measure_speed(argv[1], course);
        std::puts("PASS");
    } catch (const std::exception& error) {
        std::printf("FAIL: %s\n", error.what());
        status = 1;
    }
    std::fflush(stdout);
#ifdef __EMSCRIPTEN__
    EM_ASM({ Module.finished = true; });
#endif
    return status;
}
