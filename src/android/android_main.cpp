// Android entry point: owns the window and draws once per display refresh.
// It shows where the picture, the control panels and the fingers are. The game is not connected yet.
#include <EGL/egl.h>
#include <GLES3/gl3.h>
#include <android/choreographer.h>
#include <android/log.h>
#include <android/native_window.h>
#include <game-activity/GameActivity.h>
#include <game-activity/native_app_glue/android_native_app_glue.h>

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <map>
#include <memory>
#include <stdexcept>
#include <string>

namespace {

constexpr float drawn_frames_per_second = 60;

struct Point {
    float x, y;
};
struct Area {
    int x, y, width, height; // y runs down from the top
};
struct Color {
    float red, green, blue;
};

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

// The picture keeps the 4:3 shape of a CRT, centred between the two control panels.
Area picture_area(int width, int height)
{
    const int shown_width = std::min(width, height * 4 / 3), shown_height = std::min(height, width * 3 / 4);
    return {(width - shown_width) / 2, (height - shown_height) / 2, shown_width, shown_height};
}

class Screen {
public:
    Screen()
    {
        display = eglGetDisplay(EGL_DEFAULT_DISPLAY);
        check(eglInitialize(display, nullptr, nullptr), "eglInitialize");
        const EGLint wanted[] = {EGL_RENDERABLE_TYPE, EGL_OPENGL_ES3_BIT, EGL_SURFACE_TYPE, EGL_WINDOW_BIT,
                                 EGL_RED_SIZE, 8, EGL_GREEN_SIZE, 8, EGL_BLUE_SIZE, 8, EGL_NONE};
        EGLint found = 0;
        check(eglChooseConfig(display, wanted, &config, 1, &found) && found, "eglChooseConfig");
        const EGLint version[] = {EGL_CONTEXT_CLIENT_VERSION, 3, EGL_NONE};
        context = eglCreateContext(display, config, EGL_NO_CONTEXT, version);
        check(context != EGL_NO_CONTEXT, "eglCreateContext");
    }
    ~Screen()
    {
        close();
        eglDestroyContext(display, context);
        eglTerminate(display);
    }
    Screen(const Screen&) = delete;
    Screen& operator=(const Screen&) = delete;

    void open(ANativeWindow* window)
    {
        close();
        surface = eglCreateWindowSurface(display, config, window, nullptr);
        check(surface != EGL_NO_SURFACE, "eglCreateWindowSurface");
        check(eglMakeCurrent(display, surface, surface, context), "eglMakeCurrent");
        if (__builtin_available(android 30, *))
            ANativeWindow_setFrameRate(window, drawn_frames_per_second, ANATIVEWINDOW_FRAME_RATE_COMPATIBILITY_DEFAULT);
    }
    void close()
    {
        eglMakeCurrent(display, EGL_NO_SURFACE, EGL_NO_SURFACE, EGL_NO_CONTEXT);
        if (surface != EGL_NO_SURFACE) eglDestroySurface(display, surface);
        surface = EGL_NO_SURFACE;
    }
    bool is_open() const { return surface != EGL_NO_SURFACE; }
    int width() const { return measure(EGL_WIDTH); }
    int height() const { return measure(EGL_HEIGHT); }

    void fill(const Area& area, const Color& color) const
    {
        glEnable(GL_SCISSOR_TEST);
        glScissor(area.x, height() - area.y - area.height, area.width, area.height);
        glClearColor(color.red, color.green, color.blue, 1);
        glClear(GL_COLOR_BUFFER_BIT);
    }
    void show()
    {
        // The window can disappear between two callbacks. Its close command follows.
        if (!eglSwapBuffers(display, surface))
            __android_log_print(ANDROID_LOG_WARN, "rally", "eglSwapBuffers: 0x%x", eglGetError());
    }

private:
    EGLDisplay display = EGL_NO_DISPLAY;
    EGLConfig config = nullptr;
    EGLContext context = EGL_NO_CONTEXT;
    EGLSurface surface = EGL_NO_SURFACE;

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

struct App {
    android_app* android;
    Screen screen;
    std::map<std::int32_t, Point> fingers;
    bool resumed = false, frame_requested = false, failed = false;

    explicit App(android_app* android) : android(android) {}

    void request_frame()
    {
        if (frame_requested || !can_draw()) return;
        frame_requested = true;
        AChoreographer_postFrameCallback64(AChoreographer_getInstance(), [](std::int64_t, void* self) {
            auto& app = *static_cast<App*>(self);
            app.frame_requested = false;
            if (!app.can_draw()) return;
            app.guard([&] {
                app.read_touches();
                app.draw();
            });
            app.request_frame();
        }, this);
    }
    bool can_draw() const { return resumed && !failed && screen.is_open(); }

    // Android calls these through C code that exceptions must not cross.
    template <class Work> void guard(Work work)
    {
        try {
            work();
        } catch (const std::exception& error) {
            failed = true;
            show_error(android, error.what());
        }
    }

    void read_touches()
    {
        auto* input = android_app_swap_input_buffers(android);
        if (!input) return;
        for (std::uint64_t i = 0; i < input->motionEventsCount; ++i) {
            const auto& event = input->motionEvents[i];
            const int action = event.action & AMOTION_EVENT_ACTION_MASK;
            const auto changed = static_cast<std::uint32_t>(event.action & AMOTION_EVENT_ACTION_POINTER_INDEX_MASK)
                >> AMOTION_EVENT_ACTION_POINTER_INDEX_SHIFT;
            if (action == AMOTION_EVENT_ACTION_CANCEL || action == AMOTION_EVENT_ACTION_UP) {
                fingers.clear();
                continue;
            }
            for (std::uint32_t p = 0; p < event.pointerCount; ++p) {
                const auto& pointer = event.pointers[p];
                if (action == AMOTION_EVENT_ACTION_POINTER_UP && p == changed) fingers.erase(pointer.id);
                else fingers[pointer.id] = {GameActivityPointerAxes_getX(&pointer), GameActivityPointerAxes_getY(&pointer)};
            }
        }
        android_app_clear_motion_events(input);
        android_app_clear_key_events(input);
    }

    void draw()
    {
        const int width = screen.width(), height = screen.height();
        const float dp = static_cast<float>(AConfiguration_getDensity(android->config)) / ACONFIGURATION_DENSITY_MEDIUM;
        ARect cutout{};
        GameActivity_getWindowInsets(android->activity, GAMECOMMON_INSETS_TYPE_DISPLAY_CUTOUT, &cutout);
        const auto picture = picture_area(width, height);
        // Panels: red where the camera takes room, brown where controls may go.
        screen.fill({0, 0, width, height}, {.85f, .14f, .11f});
        screen.fill({cutout.left, cutout.top, width - cutout.left - cutout.right, height - cutout.top - cutout.bottom},
                    {.16f, .11f, .09f});
        screen.fill(picture, {.14f, .22f, .78f});
        const int size = static_cast<int>(std::lround(64 * dp));
        for (const auto& [id, at] : fingers)
            screen.fill({static_cast<int>(at.x) - size / 2, static_cast<int>(at.y) - size / 2, size, size}, {1, .85f, .29f});
        screen.show();
    }

    void command(std::int32_t code)
    {
        switch (code) {
        case APP_CMD_INIT_WINDOW: screen.open(android->window); break;
        case APP_CMD_TERM_WINDOW: screen.close(); break;
        case APP_CMD_RESUME: resumed = true; break;
        case APP_CMD_PAUSE:
            resumed = false;
            fingers.clear();
            break;
        default: return;
        }
        request_frame();
    }
};

} // namespace

void android_main(android_app* android)
{
    std::unique_ptr<App> app;
    try {
        app = std::make_unique<App>(android);
        android->userData = app.get();
        android->onAppCmd = [](android_app* android, std::int32_t code) {
            auto& app = *static_cast<App*>(android->userData);
            app.guard([&] { app.command(code); });
        };
    } catch (const std::exception& error) {
        show_error(android, error.what());
    }
    // Keep answering after an error, because the Java side waits for some commands to finish.
    while (!android->destroyRequested) {
        android_poll_source* source = nullptr;
        ALooper_pollOnce(-1, nullptr, nullptr, reinterpret_cast<void**>(&source));
        if (source) source->process(android, source);
    }
}
