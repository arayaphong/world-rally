// Play the game from its intro to the START menu, then draw that picture as the phone would:
//   start_screen GAME_ROOT OUTPUT_DIR WIDTHxHEIGHT...
// Writes the 320x200 picture to start.frame and each screen to WIDTHxHEIGHT.rgba.
#include "android_frontend.h"
#include "gl_renderer.h"
#include "module_services.h"
#include "scene_ids.h"
#include "scene_runner.h"

#include <EGL/egl.h>
#include <EGL/eglext.h>

#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <stdexcept>
#include <string>
#include <thread>
#include <vector>

extern "C" {
const wrf_scene_v3* front_get_scene(void);
const wrf_scene_v3* selection_get_scene(void);
const wrf_scene_v3* road_get_scene(void);
}

// Silence, because this test is about the picture.
struct AudioOutput::Device {};
AudioOutput::AudioOutput() = default;
AudioOutput::~AudioOutput() = default;
void AudioOutput::submit(unsigned, const std::uint8_t*, std::size_t) {}
long AudioOutput::queued() { return -1; }
void AudioOutput::finish() {}
void AudioOutput::print_trace(std::ostream&) const {}

namespace {

void require(bool ok, const char* action)
{
    if (!ok) throw std::runtime_error(std::string(action) + " failed");
}

void play_to_start(const std::string& game, const std::string& saves)
{
    ModuleResources front(front_get_scene()), selection(selection_get_scene()), road(road_get_scene());
    NativeServices services(saves, std::make_unique<FolderFiles>(game));
    SceneRunner runner(services, [&](std::string_view name) -> ModuleResources& {
        return name == "road" ? road : name == "selection" ? selection : front;
    }, "front");
    const auto begin = SceneRunner::Clock::now();
    auto arrived = begin;
    for (std::uint32_t scene = UINT32_MAX;;) {
        require(runner.step(), "playing on");
        const auto now = SceneRunner::Clock::now();
        if (scene != runner.scene_id()) {
            scene = runner.scene_id();
            arrived = now;
            std::printf("scene %u after %.1f s\n", scene, std::chrono::duration<double>(now - begin).count());
        }
        if (scene == WRF_SCENE_START && now - arrived > std::chrono::seconds(2)) break;
        require(now - begin < std::chrono::minutes(1), "reaching START within a minute");
        std::this_thread::sleep_until(runner.next_tick());
    }
    runner.stop();
}

void draw(int width, int height, const std::string& path)
{
    const auto display = eglGetPlatformDisplay(EGL_PLATFORM_SURFACELESS_MESA, EGL_DEFAULT_DISPLAY, nullptr);
    require(eglInitialize(display, nullptr, nullptr), "eglInitialize");
    const EGLint wanted[] = {EGL_RENDERABLE_TYPE, EGL_OPENGL_ES3_BIT, EGL_SURFACE_TYPE, EGL_PBUFFER_BIT,
                             EGL_RED_SIZE, 8, EGL_GREEN_SIZE, 8, EGL_BLUE_SIZE, 8, EGL_NONE};
    EGLConfig config;
    EGLint found = 0;
    require(eglChooseConfig(display, wanted, &config, 1, &found) && found, "eglChooseConfig");
    const EGLint version[] = {EGL_CONTEXT_CLIENT_VERSION, 3, EGL_NONE};
    const auto context = eglCreateContext(display, config, EGL_NO_CONTEXT, version);
    const EGLint size[] = {EGL_WIDTH, width, EGL_HEIGHT, height, EGL_NONE};
    const auto surface = eglCreatePbufferSurface(display, config, size);
    require(eglMakeCurrent(display, surface, surface, context), "eglMakeCurrent");
    {
        GlRenderer renderer;
        renderer.set_picture(android_frontend.indices.data(), android_frontend.palette.data());
        renderer.draw(width, height);
        std::vector<char> pixels(std::size_t(width) * height * 4);
        glReadPixels(0, 0, width, height, GL_RGBA, GL_UNSIGNED_BYTE, pixels.data());
        require(glGetError() == GL_NO_ERROR, "drawing");
        std::ofstream(path, std::ios::binary).write(pixels.data(), pixels.size());
        if (std::getenv("WRF_TRACE")) std::printf("%s\n", glGetString(GL_RENDERER));
    }
    eglTerminate(display);
}

} // namespace

int main(int argc, char** argv)
{
    if (argc < 4) return 2;
    const std::string out = std::string(argv[2]) + "/";
    play_to_start(argv[1], out + "saves");
    std::ofstream frame(out + "start.frame", std::ios::binary);
    frame.write(reinterpret_cast<const char*>(android_frontend.indices.data()), android_frontend.indices.size());
    frame.write(reinterpret_cast<const char*>(android_frontend.palette.data()), android_frontend.palette.size());
    for (int i = 3; i < argc; ++i) {
        int width = 0, height = 0;
        require(std::sscanf(argv[i], "%dx%d", &width, &height) == 2, "reading the size");
        draw(width, height, out + argv[i] + ".rgba");
    }
}
