// Android entry point: owns the window, runs the game once per display refresh and shows its picture.
#include "android_audio.h"
#include "android_frontend.h"
#include "android_gamepad.h"
#include "android_world.h"
#include "asset_files.h"
#include "frame_stats.h"
#include "gl_renderer.h"
#include "module_services.h"
#include "scene_ids.h"
#include "scene_runner.h"
#include "setup_config.h"
#include "touch_layout.h"

#include <EGL/egl.h>
#include <android/choreographer.h>
#include <android/log.h>
#include <android/native_window.h>
#include <game-activity/GameActivity.h>
#include <game-activity/native_app_glue/android_native_app_glue.h>

#include <csignal>
#include <execinfo.h>
#include <fcntl.h>
#include <unistd.h>
#include <atomic>
#include <chrono>
#include <cstdint>
#include <memory>
#include <stdexcept>
#include <string>
#include <fstream>

extern "C" {
const wrf_scene_v3* front_get_scene(void);
const wrf_scene_v3* selection_get_scene(void);
const wrf_scene_v3* road_get_scene(void);
}

namespace {

constexpr float drawn_frames_per_second = 60;
constexpr std::int64_t report_hold_ns = 3'000'000'000; // on the pause button
char crash_path[512]{};

void record_crash(int signal, siginfo_t* info, void*) noexcept
{
    const int fd = open(crash_path, O_WRONLY | O_CREAT | O_TRUNC, 0600);
    if (fd >= 0) {
        char text[128];
        const int length = std::snprintf(text, sizeof(text), "signal=%d address=%p\n", signal, info ? info->si_addr : nullptr);
        if (length > 0) write(fd, text, std::min<int>(length, sizeof(text) - 1));
        close(fd);
    }
    std::signal(signal, SIG_DFL);
    std::_Exit(128 + signal);
}

// Set by the user interface thread.
std::atomic<int> back_presses{0};
std::atomic<bool> device_removed{false};

// The clock of Choreographer.
std::int64_t now_ns()
{
    return std::chrono::nanoseconds(std::chrono::steady_clock::now().time_since_epoch()).count();
}

// Calls RallyActivity.java from the game thread.
class Java {
public:
    explicit Java(const GameActivity* activity) : vm(activity->vm), object(activity->javaGameActivity)
    {
        vm->AttachCurrentThread(&env, nullptr);
    }
    ~Java() { vm->DetachCurrentThread(); }
    Java(const Java&) = delete;
    Java& operator=(const Java&) = delete;

    // Show why the game cannot go on. The phone has no other place to read it.
    void show_error(const char* message)
    {
        __android_log_print(ANDROID_LOG_ERROR, "rally", "%s", message);
        env->ExceptionClear();
        show("showError", message);
    }
    void show_report(const std::string& text) { show("showReport", text.c_str()); }
    // Shake this gamepad, or the phone for AndroidGamepad::none.
    void rumble(int percent, int device)
    {
        env->PushLocalFrame(8);
        env->CallVoidMethod(object, method("rumble", "(II)V"), percent, device);
        env->PopLocalFrame(nullptr);
    }
    bool connected(int device)
    {
        env->PushLocalFrame(8);
        const bool found = env->CallBooleanMethod(object, method("connected", "(I)Z"), device);
        env->PopLocalFrame(nullptr);
        return found;
    }
    // Pass the pixels of a control to use(), see GlRenderer::set_control.
    template <class Use> void draw_control(int control, const Area& area, float dp, Use use)
    {
        env->PushLocalFrame(8);
        const auto pixels = env->CallObjectMethod(object, method("drawControl", "(IIIF)Ljava/nio/ByteBuffer;"),
                                                  control, area.width, area.height, static_cast<jdouble>(dp));
        if (env->ExceptionCheck()) {
            env->ExceptionDescribe();
            throw std::runtime_error("cannot draw the controls");
        }
        use(env->GetDirectBufferAddress(pixels));
        env->PopLocalFrame(nullptr);
    }

private:
    JavaVM* vm;
    jobject object;
    JNIEnv* env = nullptr;

    void show(const char* dialog, const char* text)
    {
        env->PushLocalFrame(8);
        env->CallVoidMethod(object, method(dialog, "(Ljava/lang/String;)V"), env->NewStringUTF(text));
        env->PopLocalFrame(nullptr);
    }

    jmethodID method(const char* name, const char* signature)
    {
        return env->GetMethodID(env->GetObjectClass(object), name, signature);
    }
};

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
    // handover_ns gets the time that the display took to accept the picture.
    bool show(const std::vector<ControlSprite>& controls, std::int64_t& handover_ns, bool over_world = false)
    {
        auto& frontend = android_frontend;
        if (frontend.changed) renderer->set_picture(frontend.indices.data(), frontend.palette.data());
        frontend.changed = false;
        if (over_world) renderer->draw_overlay(width(), height(), android_world_clear_color, controls);
        else renderer->draw(width(), height(), controls);
        const auto drawn = now_ns();
        const bool shown = eglSwapBuffers(display, surface);
        handover_ns = now_ns() - drawn;
        if (shown) return true;
        const EGLint error = eglGetError();
        // The window can disappear between two callbacks. Its close command follows.
        __android_log_print(ANDROID_LOG_WARN, "rally", "eglSwapBuffers: 0x%x", error);
        return error != EGL_CONTEXT_LOST;
    }

    int width() const { return measure(EGL_WIDTH); }
    int height() const { return measure(EGL_HEIGHT); }
    GlRenderer& gl() { return *renderer; }
    AndroidWorld& world_screen() { return *world; }

private:
    EGLDisplay display = EGL_NO_DISPLAY;
    EGLContext context = EGL_NO_CONTEXT;
    EGLSurface surface = EGL_NO_SURFACE;
    std::unique_ptr<GlRenderer> renderer;
    std::unique_ptr<AndroidWorld> world;

    void open(ANativeWindow* window)
    {
        display = eglGetDisplay(EGL_DEFAULT_DISPLAY);
        check(eglInitialize(display, nullptr, nullptr), "eglInitialize");
        const EGLint wanted[] = {EGL_RENDERABLE_TYPE, EGL_OPENGL_ES3_BIT, EGL_SURFACE_TYPE, EGL_WINDOW_BIT,
                                 EGL_RED_SIZE, 8, EGL_GREEN_SIZE, 8, EGL_BLUE_SIZE, 8, EGL_DEPTH_SIZE, 24, EGL_NONE};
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
        world = std::make_unique<AndroidWorld>([this] { return std::make_pair(width(), height()); });
        android_frontend.changed = true;
    }
    void close()
    {
        world.reset();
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
    bool driving = false;

    TouchLayout& touch;

    Game(const GameActivity* activity, TouchLayout& touch)
        : services(activity->internalDataPath,
                   std::make_unique<AssetFiles>(activity->assetManager, activity->internalDataPath)),
          touch(touch)
    {
    }

    // Returns false when the player quits.
    bool step()
    {
        auto& controls = android_frontend.controls;
        services.set_steering(controls.steering());
        if (!runner.step()) return false;
        if (scene != runner.scene_id()) {
            scene = runner.scene_id();
            __android_log_print(ANDROID_LOG_INFO, "rally", "scene %u", scene);
        }
        const bool now_driving = scene == WRF_SCENE_ROAD && !services.race_menu_open();
        if (driving == now_driving) return true;
        driving = now_driving;
        std::uint8_t cfg[SETUP_SIZE];
        const bool bound = driving && setup_load(&services.host(), cfg) == 0;
        controls.use_bindings(bound ? cfg + SETUP_BINDINGS : nullptr);
        touch.set_driving(driving);
        return true;
    }

    // The race waits in its pause menu when the player comes back.
    void pause_race()
    {
        // The same button would leave the pause menu again.
        if (scene == WRF_SCENE_ROAD && !services.race_menu_open()) press_pause();
    }
    static void press_pause()
    {
        android_frontend.controls.set_action(ACTION_PAUSE, true);
        android_frontend.controls.set_action(ACTION_PAUSE, false);
    }
};

struct App {
    android_app* android;
    Java java;
    TouchLayout touch{android_frontend.controls};
    AndroidGamepad pad;
    bool playing_with_pad = false; // or with the on-screen controls, which hide meanwhile
    std::unique_ptr<Screen> screen;
    std::unique_ptr<Game> game;
    bool resumed = false, frame_requested = false, stopped = false;
    FrameStats all_frames, race_frames; // the whole session, and the latest race
    unsigned underruns_before_race = 0, race_underruns = 0;
    std::int64_t handover = 0, pause_held_since = 0;
    bool report_shown = false;

    explicit App(android_app* android) : android(android), java(android->activity)
    {
        // The process can outlive the previous game.
        android_frontend = {};
        back_presses = 0;
        device_removed = false;
        std::snprintf(crash_path, sizeof(crash_path), "%s/last-crash.txt", android->activity->internalDataPath);
        for (const int signal : {SIGSEGV, SIGABRT, SIGBUS, SIGILL, SIGFPE}) {
            struct sigaction action{};
            action.sa_sigaction = record_crash;
            action.sa_flags = SA_SIGINFO;
            sigaction(signal, &action, nullptr);
        }
        std::ifstream previous(crash_path);
        std::string report((std::istreambuf_iterator<char>(previous)), std::istreambuf_iterator<char>());
        if (!report.empty()) {
            std::remove(crash_path);
            java.show_error(("Crash ก่อนหน้านี้ (แคปหน้านี้ส่งให้ผู้พัฒนา):\n" + report).c_str());
        }
        AndroidGamepad::enable_axes();
        android_app_set_key_event_filter(android, [](const GameActivityKeyEvent* event) {
            return AndroidGamepad::reads(*event);
        });
        android_app_set_motion_event_filter(android, [](const GameActivityMotionEvent* event) {
            return event->source == AINPUT_SOURCE_TOUCHSCREEN || AndroidGamepad::reads(*event);
        });
    }

    bool can_run() const { return resumed && !stopped && screen; }
    void request_frame()
    {
        if (frame_requested || !can_run()) return;
        frame_requested = true;
        AChoreographer_postFrameCallback64(AChoreographer_getInstance(), [](std::int64_t vsync, void* self) {
            auto& app = *static_cast<App*>(self);
            app.frame_requested = false;
            if (!app.can_run()) return;
            app.guard([&] { app.run_frame(vsync); });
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
            java.show_error(error.what());
        }
    }

    void run_frame(std::int64_t vsync)
    {
        const auto start = now_ns();
        const bool raced = in_race();
        handover = 0;
        place_controls(false);
        read_input();
        android_world_frame = false;
        android_world_clear_color = -1;
        if (!game) {
            game = std::make_unique<Game>(android->activity, touch);
            attach_solid();
        }
        if (!game->step()) {
            stopped = true;
            game.reset();
            GameActivity_finish(android->activity);
            return;
        }
        if (android_frontend.rumble >= 0) java.rumble(android_frontend.rumble, playing_with_pad ? pad.device() : AndroidGamepad::none);
        android_frontend.rumble = -1;
        android_frontend.changed |= touch.take_changed();
        if (android_frontend.changed || android_world_frame) show(android_world_frame);
        measure(vsync, now_ns() - start - handover, raced);
        watch_pause_button(vsync);
    }

    bool in_race() const { return game && game->scene == WRF_SCENE_ROAD; }

    void measure(std::int64_t vsync, std::int64_t work, bool raced)
    {
        all_frames.add(vsync, work, handover);
        if (!in_race()) return;
        const auto underruns = audio_underruns();
        if (!raced) { // this frame loaded the course
            race_frames = {};
            underruns_before_race = underruns;
        } else {
            race_frames.add(vsync, work, handover);
        }
        race_underruns = underruns - underruns_before_race;
    }

    // A long press shows the measurements, which the player can send as a screenshot.
    void watch_pause_button(std::int64_t vsync)
    {
        if (!touch.holding(ACTION_PAUSE)) {
            pause_held_since = 0;
            report_shown = false;
            return;
        }
        if (!pause_held_since) pause_held_since = vsync;
        if (report_shown || vsync - pause_held_since < report_hold_ns) return;
        report_shown = true;
        java.show_report("สนามล่าสุด\n" + race_frames.text(race_underruns) + "\nตั้งแต่เปิดเกม\n" +
                         all_frames.text(audio_underruns()) + "\n" + describe_audio());
    }

    // The camera changes sides when the phone turns over.
    void place_controls(bool new_screen)
    {
        ScreenShape shape{screen->width(), screen->height()};
        ARect cutout{};
        GameActivity_getWindowInsets(android->activity, GAMECOMMON_INSETS_TYPE_DISPLAY_CUTOUT, &cutout);
        shape.left = cutout.left;
        shape.top = cutout.top;
        shape.right = cutout.right;
        shape.bottom = cutout.bottom;
        shape.dp = static_cast<float>(AConfiguration_getDensity(android->config)) / ACONFIGURATION_DENSITY_MEDIUM;
        if (!touch.set_screen(shape) && !new_screen) return;
        for (int control = 0; control < CONTROL_COUNT; ++control) {
            const auto& area = touch.area(control);
            java.draw_control(control, area, shape.dp, [&](const void* pixels) {
                screen->gl().set_control(control, area.width, area.height, pixels);
            });
        }
    }

    void read_input()
    {
        for (int count = back_presses.exchange(0); count > 0; --count) Game::press_pause();
        if (device_removed.exchange(false) && pad.device() != AndroidGamepad::none && !java.connected(pad.device()))
            unplug_pad();
        apply_pad(); // the scene may have changed
        auto* input = android_app_swap_input_buffers(android);
        if (!input) return;
        for (std::uint64_t i = 0; i < input->keyEventsCount; ++i) play_with_pad(pad.handle(input->keyEvents[i]));
        for (std::uint64_t i = 0; i < input->motionEventsCount; ++i) {
            const auto& event = input->motionEvents[i];
            if (AndroidGamepad::reads(event)) {
                play_with_pad(pad.handle(event));
                continue;
            }
            show_controls(true);
            const int action = event.action & AMOTION_EVENT_ACTION_MASK;
            const auto& changed = event.pointers[(event.action & AMOTION_EVENT_ACTION_POINTER_INDEX_MASK)
                                                 >> AMOTION_EVENT_ACTION_POINTER_INDEX_SHIFT];
            const auto x = [](const auto& p) { return GameActivityPointerAxes_getX(&p); };
            const auto y = [](const auto& p) { return GameActivityPointerAxes_getY(&p); };
            switch (action) {
            case AMOTION_EVENT_ACTION_DOWN: touch.release_all(); [[fallthrough]];
            case AMOTION_EVENT_ACTION_POINTER_DOWN: touch.down(changed.id, x(changed), y(changed), event.eventTime); break;
            case AMOTION_EVENT_ACTION_MOVE:
                for (std::uint32_t p = 0; p < event.pointerCount; ++p)
                    touch.move(event.pointers[p].id, x(event.pointers[p]), y(event.pointers[p]), event.eventTime);
                break;
            case AMOTION_EVENT_ACTION_POINTER_UP: touch.up(changed.id); break;
            case AMOTION_EVENT_ACTION_UP:
            case AMOTION_EVENT_ACTION_CANCEL: touch.release_all(); break;
            default: break;
            }
        }
        android_app_clear_motion_events(input);
        android_app_clear_key_events(input);
    }

    // Called for every event, so that a button pressed and released within one frame counts.
    void apply_pad()
    {
        const auto controls = pad.controls();
        android_frontend.controls.set_gamepad(&controls, gamepad_mode(game ? game->scene : WRF_SCENE_FADE));
    }
    void play_with_pad(bool used)
    {
        apply_pad();
        if (used) show_controls(false);
    }
    void show_controls(bool on)
    {
        if (playing_with_pad != on) return;
        playing_with_pad = !on;
        android_frontend.changed = true;
    }
    void unplug_pad()
    {
        pad.unplug();
        if (playing_with_pad && game) game->pause_race();
        show_controls(true);
    }

    void attach_solid()
    {
        if (game && screen) game->services.use_world_screen(screen->world_screen(), "3d/solid");
    }

    void show(bool over_world = false)
    {
        const auto controls = playing_with_pad ? std::vector<ControlSprite>{} : touch.sprites();
        if (screen->show(controls, handover, over_world)) return;
        open_screen();
        screen->show(controls, handover);
    }

    void open_screen()
    {
        screen.reset(); // its surface must go before the window can have another
        screen = std::make_unique<Screen>(android->window);
        attach_solid();
        place_controls(true);
    }

    void command(std::int32_t code)
    {
        switch (code) {
        case APP_CMD_INIT_WINDOW: open_screen(); break;
        case APP_CMD_TERM_WINDOW: screen.reset(); break;
        case APP_CMD_WINDOW_RESIZED:
        case APP_CMD_WINDOW_REDRAW_NEEDED: android_frontend.changed = true; break;
        case APP_CMD_RESUME: resumed = true; break;
        case APP_CMD_PAUSE:
            resumed = false;
            suspend_audio();
            all_frames.interrupt();
            race_frames.interrupt();
            touch.release_all();
            android_frontend.controls.release_keys();
            pad.release();
            apply_pad();
            if (game) game->pause_race();
            break;
        default: return;
        }
        request_frame();
    }
};

} // namespace

extern "C" JNIEXPORT void JNICALL Java_io_github_arayaphong_worldrally_RallyActivity_pressBack(JNIEnv*, jclass)
{
    ++back_presses;
}

extern "C" JNIEXPORT void JNICALL Java_io_github_arayaphong_worldrally_RallyActivity_deviceRemoved(JNIEnv*, jclass)
{
    device_removed = true;
}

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
