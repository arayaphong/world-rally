// The road of the 3D renderer as the graphics card draws it, against the DOS picture: world_flight GAME_ROOT OUTPUT_DIR [COURSE]
// The same laps as in tests/native/verify_3d_flight.cpp, but with the edges that a card has painted at 320x200. This is
// one program for WebGL 2 in a browser and for OpenGL ES 3 on a PC. scripts/verify_3d_gpu.py builds and runs both.
#include "gl_world.h"
#include "road_edges.h"
#include "silent_host.h"
#include "world_renderer.h"
#include "road_render.h"
#include <cstdlib>
#include <memory>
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

    explicit CardHost(std::string folder) : root(std::move(folder))
    {
        auto& base = services.base.base.base.base.base.base;
        base = silent_host(this, [](void* c, const char* path, std::uint64_t offset, std::uint8_t* out, std::uint32_t capacity, std::uint32_t* got) {
            return read_file(&static_cast<CardHost*>(c)->root, path, offset, out, capacity, got);
        });
        base.struct_size = sizeof(services);
        services.load_world = [](void* c, const wrf_world_model* model) {
            static_cast<CardHost*>(c)->world.load(*model);
            return 0;
        };
        services.draw_world = [](void* c, const wrf_world_picture* picture) {
            auto& self = *static_cast<CardHost*>(c);
            self.asked = *picture;
            self.bends.assign(picture->bends, picture->bends + picture->bend_count);
            self.asked.bends = self.bends.data();
            return 0;
        };
    }
    wrf::Host host() const { return wrf::Host(services.base.base.base.base.base.base); }
};

// The middles of the pixels with the color of the edges of the road, from the upper left corner on.
std::vector<Spot> painted_edges(const std::vector<std::uint8_t>& pixels)
{
    std::vector<Spot> found;
    for (int y = 0; y < road::height; ++y)
        for (int x = 0; x < road::width; ++x) {
            const auto* p = &pixels[static_cast<std::size_t>((road::height - 1 - y) * road::width + x) * 4];
            if (p[0] == 255 && p[1] == 224 && p[2] == 96) found.push_back({x + .5, y + .5});
        }
    return found;
}

void compare(const road::CourseStrip& strip, const road::WorldView& view, const std::vector<Spot>& painted, int moment, Result& result)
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
            if (!on_screen(spot) || spot.x < 3 || spot.x > road::width - 3) continue; // the painted edge can lie just outside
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
    for (const Spot& at : painted) {
        if (near_break(at.y - .5, breaks) || at.y < top + 2.5 || at.y > std::min(foot, road::height - 1.)) continue;
        // The deepest road in this row has the most rounding.
        double depth = 64;
        for (const auto& row : sprites.spots)
            for (const Spot& spot : row)
                if (std::abs(spot.y + .5 - at.y) < 1) depth = std::max(depth, spot.depth);
        result.add(distance_to(at, edges), rounding_of(view, depth), moment);
    }
    result.end_moment();
}

void check_course(const std::string& root, const std::string& out, std::uint32_t id)
{
    CardHost card(root);
    const wrf::Host host = card.host();
    const auto& course = *road::find_course_config(id);
    const auto track = road::load_track(host, course);
    const auto look = road::look_of(course, track);
    const road::CourseStrip strip(look);
    const auto renderer = road::make_world_renderer("3d/wireframe", host, look, nullptr);
    Target exact(road::width, road::height, 0), smooth(road::width * large, road::height * large, 4);
    wrf::Frame frame;
    std::array<Result, 3> results;
    const int often = track.length() / 7 / 6;
    go_around(host, course, [&](Motion motion, int step, const road::RaceSimulation&, const road::WorldView& view) {
        renderer->draw(frame, view);
        compare(strip, view, painted_edges(exact.draw(card.world, card.asked)), step, results[motion]);
        if (step % often == 0)
            smooth.save(out + "/" + motions[motion] + "-" + std::to_string(id) + "-" + std::to_string(step) + ".ppm", smooth.draw(card.world, card.asked));
    });
    report(id, results);
}
}  // namespace

int main(int argc, char** argv)
{
    if (argc != 3 && argc != 4) return 2;
    int status = 0;
    try {
        open_card();
        check_course(argv[1], argv[2], argc == 4 ? static_cast<std::uint32_t>(std::atoi(argv[3])) : 1u);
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
