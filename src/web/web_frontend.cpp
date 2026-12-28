// Browser implementation of NativeFrontend: Canvas 2D output, keyboard, touch actions and gamepad.
#include "native_frontend.h"
#include "simd_blit.h"
#include "web_input.h"
#include "web_world.h"

#include <emscripten/html5.h>
#include <emscripten/val.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <string>
#include <string_view>

using emscripten::val;

namespace {

constexpr unsigned width = WRF_FRAME_WIDTH, height = WRF_FRAME_HEIGHT;

struct CodeKey {
    std::string_view code;
    wrf_key key;
};

// Physical key positions, so a Thai or other layout does not change the controls.
constexpr CodeKey code_keys[] = {
    {"ArrowUp", WRF_KEY_UP}, {"Numpad8", WRF_KEY_UP}, {"ArrowDown", WRF_KEY_DOWN}, {"Numpad2", WRF_KEY_DOWN},
    {"ArrowLeft", WRF_KEY_LEFT}, {"Numpad4", WRF_KEY_LEFT}, {"ArrowRight", WRF_KEY_RIGHT}, {"Numpad6", WRF_KEY_RIGHT},
    {"Enter", WRF_KEY_ENTER}, {"NumpadEnter", WRF_KEY_ENTER}, {"Space", WRF_KEY_SPACE}, {"Escape", WRF_KEY_ESCAPE},
    {"ShiftRight", WRF_KEY_RSHIFT}, {"ShiftLeft", WRF_KEY_LSHIFT}, {"Tab", WRF_KEY_TAB},
    {"ControlLeft", WRF_KEY_CTRL}, {"ControlRight", WRF_KEY_CTRL}, {"AltLeft", WRF_KEY_ALT}, {"AltRight", WRF_KEY_ALT},
    {"CapsLock", WRF_KEY_CAPSLOCK},
    {"KeyA", WRF_KEY_A}, {"KeyB", WRF_KEY_B}, {"KeyC", WRF_KEY_C}, {"KeyD", WRF_KEY_D}, {"KeyE", WRF_KEY_E},
    {"KeyF", WRF_KEY_F}, {"KeyG", WRF_KEY_G}, {"KeyH", WRF_KEY_H}, {"KeyI", WRF_KEY_I}, {"KeyJ", WRF_KEY_J},
    {"KeyK", WRF_KEY_K}, {"KeyL", WRF_KEY_L}, {"KeyM", WRF_KEY_M}, {"KeyN", WRF_KEY_N}, {"KeyO", WRF_KEY_O},
    {"KeyP", WRF_KEY_P}, {"KeyQ", WRF_KEY_Q}, {"KeyR", WRF_KEY_R}, {"KeyS", WRF_KEY_S}, {"KeyT", WRF_KEY_T},
    {"KeyU", WRF_KEY_U}, {"KeyV", WRF_KEY_V}, {"KeyW", WRF_KEY_W}, {"KeyX", WRF_KEY_X}, {"KeyY", WRF_KEY_Y},
    {"KeyZ", WRF_KEY_Z},
    {"BracketLeft", WRF_KEY_LBRACKET}, {"BracketRight", WRF_KEY_RBRACKET}, {"Semicolon", WRF_KEY_SEMICOLON},
    {"Quote", WRF_KEY_APOSTROPHE}, {"Backquote", WRF_KEY_GRAVE}, {"Comma", WRF_KEY_COMMA},
    {"Period", WRF_KEY_PERIOD}, {"Slash", WRF_KEY_SLASH}, {"Backslash", WRF_KEY_BACKSLASH},
    {"IntlBackslash", WRF_KEY_BACKSLASH}, {"Home", WRF_KEY_HOME}, {"PageUp", WRF_KEY_PAGEUP},
    {"End", WRF_KEY_END}, {"PageDown", WRF_KEY_PAGEDOWN}, {"Insert", WRF_KEY_INSERT}, {"Delete", WRF_KEY_DELETE},
};

bool on_key(int type, const EmscriptenKeyboardEvent* event, void*)
{
    for (const auto& entry : code_keys) {
        if (entry.code != event->code) continue;
        if (!event->repeat) web_controls.key(entry.key, type == EMSCRIPTEN_EVENT_KEYDOWN);
        // Leave browser shortcuts such as Ctrl+R alone.
        return !event->ctrlKey && !event->metaKey && !event->altKey;
    }
    return false;
}

bool on_blur(int, const EmscriptenFocusEvent*, void*)
{
    web_controls.release_keys();
    return false;
}

int played_pad = -1;     // the gamepad in the hands of the player
int wanted_rumble = -1; // percent, or -1 for no change

} // namespace

ControllerInput web_controls;

void web_touch_used() { played_pad = -1; }

void web_play_rumble()
{
    if (wanted_rumble >= 0) val::module_property("rumble")(wanted_rumble, played_pad);
    wanted_rumble = -1;
}

// Buttons in the order of the W3C standard gamepad.
constexpr wrf_key pad_buttons[] = {
    WRF_PAD_A, WRF_PAD_B, WRF_PAD_X, WRF_PAD_Y, WRF_PAD_LB, WRF_PAD_RB, WRF_PAD_LT, WRF_PAD_RT, WRF_PAD_BACK,
    WRF_PAD_START, WRF_KEY_NONE, WRF_KEY_NONE, WRF_PAD_UP, WRF_PAD_DOWN, WRF_PAD_LEFT, WRF_PAD_RIGHT
};

void web_poll_gamepad(GamepadMode mode)
{
    if (emscripten_sample_gamepad_data() == EMSCRIPTEN_RESULT_SUCCESS) {
        const int count = emscripten_get_num_gamepads();
        for (int i = 0; i < count; ++i) {
            EmscriptenGamepadEvent pad;
            if (emscripten_get_gamepad_status(i, &pad) != EMSCRIPTEN_RESULT_SUCCESS || !pad.connected) continue;
            GamepadControls state;
            for (int button = 0; button < std::min<int>(pad.numButtons, std::size(pad_buttons)); ++button) {
                const auto key = pad_buttons[button];
                const bool trigger = key == WRF_PAD_LT || key == WRF_PAD_RT;
                if (key != WRF_KEY_NONE)
                    state.buttons[key] = trigger ? pad.analogButton[button] > .5 : pad.digitalButton[button];
            }
            if (pad.numAxes > 0) state.x = pad.axis[0];
            if (pad.numAxes > 1) state.y = pad.axis[1];
            if (state.in_use()) played_pad = i;
            web_controls.set_gamepad(&state, mode);
            return;
        }
    }
    played_pad = -1;
    web_controls.set_gamepad(nullptr, mode);
}

void web_install_keyboard()
{
    emscripten_set_keydown_callback(EMSCRIPTEN_EVENT_TARGET_WINDOW, nullptr, true, on_key);
    emscripten_set_keyup_callback(EMSCRIPTEN_EVENT_TARGET_WINDOW, nullptr, true, on_key);
    emscripten_set_blur_callback(EMSCRIPTEN_EVENT_TARGET_WINDOW, nullptr, false, on_blur);
}

struct NativeFrontend::Window {
    val screen = val::null(), screen_context = val::null();
    val world = val::null(), frame = val::null(), frame_context = val::null(), image = val::null(), pixels = val::null();
    int scale = 0;
    std::array<std::uint32_t, width * height> rgba{};

    Window()
    {
        const val document = val::global("document");
        screen = document.call<val>("getElementById", std::string("screen"));
        world = document.call<val>("getElementById", std::string("world"));
        frame = document.call<val>("createElement", std::string("canvas"));
        frame.set("width", width);
        frame.set("height", height);
        frame_context = frame.call<val>("getContext", std::string("2d"));
        image = frame_context.call<val>("createImageData", width, height);
        pixels = image["data"];
        resize();
    }

    // Enlarge by a whole number with sharp pixels. CSS then fits the canvas to the page.
    void resize()
    {
        const double ratio = std::max(1., emscripten_get_device_pixel_ratio());
        const double shown = screen["clientWidth"].as<double>() * ratio;
        const int wanted = std::clamp(static_cast<int>(std::ceil(shown / width)), 1, 6);
        if (wanted == scale) return;
        scale = wanted;
        screen.set("width", width * scale);
        screen.set("height", height * scale);
        screen_context = screen.call<val>("getContext", std::string("2d"));
        screen_context.set("imageSmoothingEnabled", false);
    }
};

NativeFrontend::NativeFrontend(bool) : window(std::make_unique<Window>()) {}
NativeFrontend::~NativeFrontend() = default;

void NativeFrontend::present(const std::uint8_t* indices, const std::uint8_t* palette)
{
    auto& w = *window;
    std::array<std::uint32_t, 256> colors;
    for (unsigned i = 0; i < colors.size(); ++i)
        colors[i] = 0xff000000u | palette[i * 3] | palette[i * 3 + 1] << 8 | palette[i * 3 + 2] << 16;
    const int see_through = web_take_see_through();
    if (see_through >= 0) colors[static_cast<unsigned>(see_through)] = 0;
    wrf_simd_palette_u8_to_u32(w.rgba.data(), indices, colors.data(), w.rgba.size());
    w.pixels.call<void>("set", val(emscripten::typed_memory_view(
        w.rgba.size() * 4, reinterpret_cast<const std::uint8_t*>(w.rgba.data()))));
    w.frame_context.call<void>("putImageData", w.image, 0, 0);
    w.resize();
    if (see_through >= 0) {
        w.screen_context.call<void>("clearRect", 0, 0, width * w.scale, height * w.scale);
        w.screen_context.call<void>("drawImage", w.world, 0, 0, width * w.scale, height * w.scale);
    }
    w.screen_context.call<void>("drawImage", w.frame, 0, 0, width * w.scale, height * w.scale);
}

bool NativeFrontend::poll(wrf_key_event& event)
{
    return web_controls.next(event);
}

// Several ticks can run in one frame. The strongest pulse counts.
void NativeFrontend::rumble(unsigned percent)
{
    wanted_rumble = percent ? std::max(wanted_rumble, static_cast<int>(percent)) : 0;
}

void NativeFrontend::check() const {}
