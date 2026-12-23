// Android entry point: owns the window, runs the game once per display refresh and shows its picture.
#include "android_frontend.h"
#include "asset_files.h"
#include "gl_renderer.h"
#include "module_services.h"
#include "scene_ids.h"
#include "scene_runner.h"
#include "setup_config.h"

#include <EGL/egl.h>
#include <android/choreographer.h>
#include <android/log.h>
#include <android/native_window.h>
#include <game-activity/GameActivity.h>
#include <game-activity/native_app_glue/android_native_app_glue.h>

#include <cstdint>
#include <memory>
#include <stdexcept>
#include <string>

extern "C" {
const wrf_scene_v3* front_get_scene(void);
const wrf_scene_v3* selection_get_scene(void);
const wrf_scene_v3* road_get_scene(void);
}

namespace {

constexpr float drawn_frames_per_second = 60;

// Show why the game cannot go on. The phone has no other place to read it.
void show_error(const android_app* android, const char* message)
{
    __android_log_print(ANDROID_LOG_ERROR, "rally", "%s", message);
    const auto* activity = android->activity;
    JNIEnv* env = nullptr;
    const bool attached = activity->vm->GetEnv(reinterpret_cast<void**>(&env), JNI_VERSION_1_6) == JNI_OK;
    if (!attached && activity->vm->AttachCurrentThread(&env, nullptr) != JNI_OK) return;
    const auto type = env->GetObjectClass(activity->javaGameActivity);
    const auto method = env->GetMethodID(type, "showError", "(Ljava/lang/String;)V");
    env->CallVoidMethod(activity->javaGameActivity, method, env->NewStringUTF(message));
    if (!attached) activity->vm->DetachCurrentThread();
}

// One window with everything drawn into it. A new window gets a new one, and so does a lost
// context, because the latest picture stays in android_frontend.
class Screen {
public:
    explicit Screen(ANativeWindow* window)
    {
        try {
            open(window);
        } catch (...) {
            close();
            throw;
        }
    }
    ~Screen() { close(); }
    Screen(const Screen&) = delete;
    Screen& operator=(const Screen&) = delete;

    // Returns false when the graphics driver has lost the context.
    bool show()
    {
        auto& frontend = android_frontend;
        if (frontend.changed) renderer->set_picture(frontend.indices.data(), frontend.palette.data());
        frontend.changed = false;
        renderer->draw(measure(EGL_WIDTH), measure(EGL_HEIGHT));
        if (eglSwapBuffers(display, surface)) return true;
        const EGLint error = eglGetError();
        // The window can disappear between two callbacks. Its close command follows.
        __android_log_print(ANDROID_LOG_WARN, "rally", "eglSwapBuffers: 0x%x", error);
        return error != EGL_CONTEXT_LOST;
    }

private:
    EGLDisplay display = EGL_NO_DISPLAY;
    EGLContext context = EGL_NO_CONTEXT;
    EGLSurface surface = EGL_NO_SURFACE;
    std::unique_ptr<GlRenderer> renderer;

    void open(ANativeWindow* window)
    {
        display = eglGetDisplay(EGL_DEFAULT_DISPLAY);
        check(eglInitialize(display, nullptr, nullptr), "eglInitialize");
        const EGLint wanted[] = {EGL_RENDERABLE_TYPE, EGL_OPENGL_ES3_BIT, EGL_SURFACE_TYPE, EGL_WINDOW_BIT,
                                 EGL_RED_SIZE, 8, EGL_GREEN_SIZE, 8, EGL_BLUE_SIZE, 8, EGL_NONE};
        EGLConfig config = nullptr;
        EGLint found = 0;
        check(eglChooseConfig(display, wanted, &config, 1, &found) && found, "eglChooseConfig");
        const EGLint version[] = {EGL_CONTEXT_CLIENT_VERSION, 3, EGL_NONE};
        context = eglCreateContext(display, config, EGL_NO_CONTEXT, version);
        check(context != EGL_NO_CONTEXT, "eglCreateContext");
        surface = eglCreateWindowSurface(display, config, window, nullptr);
        check(surface != EGL_NO_SURFACE, "eglCreateWindowSurface");
        check(eglMakeCurrent(display, surface, surface, context), "eglMakeCurrent");
        if (__builtin_available(android 30, *))
            ANativeWindow_setFrameRate(window, drawn_frames_per_second, ANATIVEWINDOW_FRAME_RATE_COMPATIBILITY_DEFAULT);
        renderer = std::make_unique<GlRenderer>();
        android_frontend.changed = true;
    }
    void close()
    {
        renderer.reset();
        eglMakeCurrent(display, EGL_NO_SURFACE, EGL_NO_SURFACE, EGL_NO_CONTEXT);
        if (surface != EGL_NO_SURFACE) eglDestroySurface(display, surface);
        if (context != EGL_NO_CONTEXT) eglDestroyContext(display, context);
        eglTerminate(display);
    }
    static void check(bool ok, const char* action)
    {
        if (!ok) throw std::runtime_error(std::string(action) + " failed, code " + std::to_string(eglGetError()));
    }
    int measure(EGLint side) const
    {
        EGLint size = 0;
        eglQuerySurface(display, surface, side, &size);
        return size;
    }
};

struct Game {
    ModuleResources front{front_get_scene()}, selection{selection_get_scene()}, road{road_get_scene()};
    NativeServices services;
    SceneRunner runner{services, [this](std::string_view name) -> ModuleResources& {
        return name == "road" ? road : name == "selection" ? selection : front;
    }, "front"};
    std::uint32_t scene = UINT32_MAX;

    explicit Game(const GameActivity* activity)
        : services(activity->internalDataPath,
                   std::make_unique<AssetFiles>(activity->assetManager, activity->internalDataPath))
    {
        // The process can outlive the previous game.
        android_frontend = {};
    }

    // Returns false when the player quits.
    bool step()
    {
        auto& controls = android_frontend.controls;
        services.set_steering(controls.steering());
        if (!runner.step()) return false;
        if (scene == runner.scene_id()) return true;
        scene = runner.scene_id();
        __android_log_print(ANDROID_LOG_INFO, "rally", "scene %u", scene);
        std::uint8_t cfg[SETUP_SIZE];
        const bool driving = scene == WRF_SCENE_ROAD && setup_load(&services.host(), cfg) == 0;
        controls.use_bindings(driving ? cfg + SETUP_BINDINGS : nullptr);
        return true;
    }

    // The race waits in its pause menu when the player comes back.
    void pause_race()
    {
        if (scene != WRF_SCENE_ROAD) return;
        android_frontend.controls.key(WRF_KEY_ESCAPE, true);
        android_frontend.controls.key(WRF_KEY_ESCAPE, false);
    }
};

struct App {
    android_app* android;
    std::unique_ptr<Screen> screen;
    std::unique_ptr<Game> game;
    bool resumed = false, frame_requested = false, stopped = false;

    explicit App(android_app* android) : android(android) {}

    bool can_run() const { return resumed && !stopped && screen; }
    void request_frame()
    {
        if (frame_requested || !can_run()) return;
        frame_requested = true;
        AChoreographer_postFrameCallback64(AChoreographer_getInstance(), [](std::int64_t, void* self) {
            auto& app = *static_cast<App*>(self);
            app.frame_requested = false;
            if (!app.can_run()) return;
            app.guard([&] { app.run_frame(); });
            app.request_frame();
        }, this);
    }

    // Android calls these through C code that exceptions must not cross.
    template <class Work> void guard(Work work)
    {
        try {
            work();
        } catch (const std::exception& error) {
            stopped = true;
            show_error(android, error.what());
        }
    }

    void run_frame()
    {
        if (auto* input = android_app_swap_input_buffers(android)) {
            android_app_clear_motion_events(input);
            android_app_clear_key_events(input);
        }
        if (!game) game = std::make_unique<Game>(android->activity);
        if (!game->step()) {
            stopped = true;
            game.reset();
            GameActivity_finish(android->activity);
            return;
        }
        if (android_frontend.changed) show();
    }

    void show()
    {
        if (screen->show()) return;
        screen.reset(); // its surface must go before the window can have another
        screen = std::make_unique<Screen>(android->window);
        screen->show();
    }

    void command(std::int32_t code)
    {
        switch (code) {
        case APP_CMD_INIT_WINDOW:
            screen.reset();
            screen = std::make_unique<Screen>(android->window);
            break;
        case APP_CMD_TERM_WINDOW: screen.reset(); break;
        case APP_CMD_WINDOW_RESIZED:
        case APP_CMD_WINDOW_REDRAW_NEEDED: android_frontend.changed = true; break;
        case APP_CMD_RESUME: resumed = true; break;
        case APP_CMD_PAUSE:
            resumed = false;
            android_frontend.controls.release_keys();
            if (game) game->pause_race();
            break;
        default: return;
        }
        request_frame();
    }
};

} // namespace

void android_main(android_app* android)
{
    App app(android);
    android->userData = &app;
    android->onAppCmd = [](android_app* android, std::int32_t code) {
        auto& app = *static_cast<App*>(android->userData);
        app.guard([&] { app.command(code); });
    };
    // Keep answering after an error, because the Java side waits for some commands to finish.
    while (!android->destroyRequested) {
        android_poll_source* source = nullptr;
        ALooper_pollOnce(-1, nullptr, nullptr, reinterpret_cast<void**>(&source));
        if (source) source->process(android, source);
    }
    app.guard([&] {
        if (app.game) app.game->runner.stop();
    });
}
