// Browser implementation of NativeFrontend: Canvas 2D output, keyboard, touch actions and gamepad.
#include "native_frontend.h"
#include "setup_keys.h"
#include "simd_blit.h"
#include "web_input.h"

#include <emscripten/html5.h>
#include <emscripten/val.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <cstring>
#include <deque>
#include <string>
#include <string_view>
#include <vector>

using emscripten::val;

namespace {

constexpr unsigned width = WRF_FRAME_WIDTH, height = WRF_FRAME_HEIGHT;

std::deque<wrf_key_event> events;
std::array<bool, WRF_KEY_COUNT> held{};
std::array<std::vector<wrf_key>, WEB_ACTION_COUNT> action_keys;
std::array<std::uint8_t, 6> bindings{};
bool driving = false;
double slider = 0, stick = 0; // -1 to 1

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
        if (!event->repeat) web_send_key(entry.key, type == EMSCRIPTEN_EVENT_KEYDOWN);
        // Leave browser shortcuts such as Ctrl+R alone.
        return !event->ctrlKey && !event->metaKey && !event->altKey;
    }
    return false;
}

bool on_blur(int, const EmscriptenFocusEvent*, void*)
{
    web_release_keys();
    return false;
}

} // namespace

void web_send_key(wrf_key key, bool pressed)
{
    if (key == WRF_KEY_NONE || key >= WRF_KEY_COUNT || held[key] == pressed) return;
    held[key] = pressed;
    events.push_back({key, pressed});
}

void web_release_keys()
{
    slider = 0;
    for (auto& keys : action_keys) keys.clear();
    for (unsigned key = 0; key < WRF_KEY_COUNT; ++key) web_send_key(static_cast<wrf_key>(key), false);
}

void web_set_slider(double position)
{
    slider = std::clamp(position, -1., 1.);
}

std::int32_t web_steering()
{
    return static_cast<std::int32_t>(std::lround((slider != 0 ? slider : stick) * WRF_STEERING_FULL));
}

void web_use_bindings(const std::uint8_t* setup_bindings)
{
    driving = setup_bindings != nullptr;
    if (driving) std::copy_n(setup_bindings, bindings.size(), bindings.begin());
}

void web_set_action(int action, bool pressed)
{
    if (action < 0 || action >= WEB_ACTION_COUNT) return;
    auto& keys = action_keys[action];
    if (!pressed) {
        // Release what this button pressed, even if the scene changed meanwhile.
        for (const auto key : keys) web_send_key(key, false);
        keys.clear();
        return;
    }
    if (!keys.empty()) return;
    static constexpr wrf_key menu_keys[] = {
        WRF_KEY_UP, WRF_KEY_DOWN, WRF_KEY_LEFT, WRF_KEY_RIGHT, WRF_KEY_ENTER, WRF_KEY_RSHIFT, WRF_KEY_ESCAPE
    };
    const auto menu = menu_keys[action];
    bool menu_is_bound = false;
    if (driving && action < static_cast<int>(bindings.size())) {
        for (const auto byte : bindings) menu_is_bound |= setup_key(byte) == menu;
        if (const auto bound = setup_key(bindings[action]); bound != WRF_KEY_NONE) keys.push_back(bound);
    }
    // The pause menu inside a race still reads the arrows and Enter.
    if (!menu_is_bound) keys.push_back(menu);
    for (const auto key : keys) web_send_key(key, true);
}

void web_poll_gamepad()
{
    static std::array<bool, WEB_ACTION_COUNT> previous{};
    std::array<bool, WEB_ACTION_COUNT> now{};
    stick = 0;
    if (emscripten_sample_gamepad_data() == EMSCRIPTEN_RESULT_SUCCESS) {
        const int count = emscripten_get_num_gamepads();
        for (int i = 0; i < count; ++i) {
            EmscriptenGamepadEvent pad;
            if (emscripten_get_gamepad_status(i, &pad) != EMSCRIPTEN_RESULT_SUCCESS || !pad.connected) continue;
            const auto down = [&](int button) { return button < pad.numButtons && pad.digitalButton[button]; };
            const auto axis = [&](int index) { return index < pad.numAxes ? pad.axis[index] : 0.; };
            // Standard mapping. The right trigger and A accelerate; the left trigger and X brake.
            const bool menu = !driving;
            now[WEB_UP] = down(12) || (menu ? axis(1) < -.5 : down(0) || down(7));
            now[WEB_DOWN] = down(13) || (menu ? axis(1) > .5 : down(2) || down(6));
            now[WEB_LEFT] = down(14) || (menu && axis(0) < -.5);
            now[WEB_RIGHT] = down(15) || (menu && axis(0) > .5);
            // Ignore a stick that does not rest at zero, and reach full lock before its rim.
            const double lean = axis(0), travel = (std::abs(lean) - .12) / (.95 - .12);
            if (!menu && travel > 0) stick = std::copysign(std::min(travel, 1.), lean);
            now[WEB_CONFIRM] = menu ? down(0) : down(1) || down(5);
            now[WEB_WEAPON] = !menu && (down(3) || down(4));
            now[WEB_PAUSE] = down(9) || (menu && down(1));
            break;
        }
    }
    for (int action = 0; action < WEB_ACTION_COUNT; ++action)
        if (now[action] != previous[action]) web_set_action(action, now[action]);
    previous = now;
}

void web_install_keyboard()
{
    emscripten_set_keydown_callback(EMSCRIPTEN_EVENT_TARGET_WINDOW, nullptr, true, on_key);
    emscripten_set_keyup_callback(EMSCRIPTEN_EVENT_TARGET_WINDOW, nullptr, true, on_key);
    emscripten_set_blur_callback(EMSCRIPTEN_EVENT_TARGET_WINDOW, nullptr, false, on_blur);
}

struct NativeFrontend::Window {
    val screen = val::null(), screen_context = val::null();
    val frame = val::null(), frame_context = val::null(), image = val::null(), pixels = val::null();
    int scale = 0;
    std::array<std::uint32_t, width * height> rgba{};

    Window()
    {
        const val document = val::global("document");
        screen = document.call<val>("getElementById", std::string("screen"));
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
    wrf_simd_palette_u8_to_u32(w.rgba.data(), indices, colors.data(), w.rgba.size());
    w.pixels.call<void>("set", val(emscripten::typed_memory_view(
        w.rgba.size() * 4, reinterpret_cast<const std::uint8_t*>(w.rgba.data()))));
    w.frame_context.call<void>("putImageData", w.image, 0, 0);
    w.resize();
    w.screen_context.call<void>("drawImage", w.frame, 0, 0, width * w.scale, height * w.scale);
}

bool NativeFrontend::poll(wrf_key_event& event)
{
    if (events.empty()) return false;
    event = events.front();
    events.pop_front();
    return true;
}

void NativeFrontend::check() const {}
