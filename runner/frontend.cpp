#include "frontend.h"

#include <X11/XKBlib.h>
#include <X11/Xutil.h>
#include <X11/keysym.h>

#include <algorithm>
#include <chrono>
#include <cstdlib>
#include <deque>
#include <iostream>
#include <set>
#include <thread>

namespace {

RgbFrame indexed_rgb(const std::uint8_t* pixels, const std::uint8_t* palette, unsigned mask)
{
    RgbFrame rgb{};
    for (unsigned i = 0; i < screen_width * screen_height; ++i) {
        std::copy_n(palette + (pixels[i] & mask) * 3, 3, rgb.data() + i * 3);
    }
    return rgb;
}

} // namespace

RgbFrame vga_rgb(const RealMode& machine, const VideoBios& video)
{
    if (video.mode != 0x13) {
        return {};
    }
    std::array<std::uint8_t, 768> colors{};
    std::transform(video.palette.begin(), video.palette.end(), colors.begin(),
                   [](unsigned dac) { return (dac << 2) | (dac >> 4); });
    return indexed_rgb(machine.memory.data() + 0xa0000, colors.data(), video.pixel_mask);
}

namespace {

constexpr auto frame_duration = std::chrono::microseconds(14'285); // VGA retrace cadence.

unsigned scan_code(KeySym key)
{
    switch (key) {
    case XK_Up: return 0xe048;
    case XK_Down: return 0xe050;
    case XK_Left: return 0xe04b;
    case XK_Right: return 0xe04d;
    case XK_Return: return 0x1c;
    case XK_space: return 0x39;
    case XK_Escape: return 0x01;
    default: return 0;
    }
}

unsigned long visual_component(unsigned value, unsigned long mask)
{
    auto unit = mask & (0ul - mask);
    return ((value * (mask / unit) + 127) / 255) * unit;
}

struct ImageDeleter {
    void operator()(XImage* image) const { XDestroyImage(image); }
};

} // namespace

struct Frontend::Window {
    std::unique_ptr<Display, decltype(&XCloseDisplay)> display{XOpenDisplay(nullptr), &XCloseDisplay};
    ::Window id = 0;
    Atom protocols = 0;
    Atom delete_window = 0;
    std::unique_ptr<XImage, ImageDeleter> image;
    RgbFrame last_frame{};
    bool painted = false;
    bool redraw = false;
    bool detectable_repeat = false;
    std::set<unsigned> held;
    std::deque<std::uint8_t> scan_codes;
    std::chrono::steady_clock::time_point next_refresh{};

    explicit Window(bool trace)
    {
        if (!display) {
            throw std::runtime_error("cannot connect to an X11 display");
        }
        auto* x = display.get();
        const int screen = DefaultScreen(x);
        auto* visual = DefaultVisual(x, screen);
        if (visual->c_class != TrueColor) {
            throw std::runtime_error("the X11 window requires a TrueColor visual");
        }
        id = XCreateSimpleWindow(x, RootWindow(x, screen), 0, 0, screen_width, screen_height,
                                 0, BlackPixel(x, screen), BlackPixel(x, screen));
        XStoreName(x, id, "World Rally Fever");
        XSizeHints sizing{};
        sizing.flags = PMinSize | PMaxSize;
        sizing.min_width = sizing.max_width = screen_width;
        sizing.min_height = sizing.max_height = screen_height;
        XSetWMNormalHints(x, id, &sizing);
        protocols = XInternAtom(x, "WM_PROTOCOLS", False);
        delete_window = XInternAtom(x, "WM_DELETE_WINDOW", False);
        XSetWMProtocols(x, id, &delete_window, 1);
        XSelectInput(x, id, ExposureMask | KeyPressMask | KeyReleaseMask |
                            FocusChangeMask | StructureNotifyMask);
        Bool supported = False;
        XkbSetDetectableAutoRepeat(x, True, &supported);
        detectable_repeat = supported;

        image.reset(XCreateImage(x, visual, DefaultDepth(x, screen), ZPixmap, 0, nullptr,
                                 screen_width, screen_height, 32, 0));
        if (!image) {
            throw std::runtime_error("cannot create the X11 frame buffer");
        }
        image->data = static_cast<char*>(std::calloc(image->bytes_per_line, screen_height));
        if (!image->data) {
            throw std::bad_alloc();
        }
        XMapWindow(x, id);
        XFlush(x);
        if (trace) {
            std::cout << "x11_window=" << std::hex << id << std::dec << std::endl;
        }
    }

    void queue_key(unsigned code, bool pressed)
    {
        if (code > 0xff) {
            scan_codes.push_back(0xe0);
        }
        scan_codes.push_back(static_cast<std::uint8_t>(code | (pressed ? 0 : 0x80)));
    }

    void events(bool input_enabled)
    {
        auto* x = display.get();
        while (XPending(x)) {
            XEvent event{};
            XNextEvent(x, &event);
            if (event.type == DestroyNotify ||
                (event.type == ClientMessage && event.xclient.message_type == protocols &&
                 event.xclient.format == 32 && Atom(event.xclient.data.l[0]) == delete_window)) {
                throw Closed{};
            }
            if (event.type == Expose) {
                redraw = true;
            }
            if (event.type == FocusOut) {
                if (input_enabled) {
                    for (const auto code : held) {
                        queue_key(code, false);
                    }
                }
                held.clear();
            }
            if (event.type != KeyPress && event.type != KeyRelease) {
                continue;
            }
            const auto code = scan_code(XLookupKeysym(&event.xkey, 0));
            if (!code) {
                continue;
            }
            const bool pressed = event.type == KeyPress;
            if (!pressed && !detectable_repeat && XPending(x)) {
                XEvent next{};
                XPeekEvent(x, &next);
                if (next.type == KeyPress && next.xkey.keycode == event.xkey.keycode &&
                    next.xkey.time == event.xkey.time) {
                    continue; // A server-generated release/press repeat pair.
                }
            }
            const bool changed = pressed ? held.insert(code).second : held.erase(code) != 0;
            if (changed && input_enabled) {
                queue_key(code, pressed);
            }
        }
    }

    void present(const RgbFrame& rgb)
    {
        if (!painted || rgb != last_frame) {
            for (unsigned y = 0; y < screen_height; ++y) {
                for (unsigned x = 0; x < screen_width; ++x) {
                    const auto* color = rgb.data() + (y * screen_width + x) * 3;
                    const auto pixel = visual_component(color[0], image->red_mask) |
                                       visual_component(color[1], image->green_mask) |
                                       visual_component(color[2], image->blue_mask);
                    XPutPixel(image.get(), x, y, pixel);
                }
            }
            last_frame = rgb;
            painted = redraw = true;
        }
        if (redraw) {
            auto* x = display.get();
            XPutImage(x, id, DefaultGC(x, DefaultScreen(x)), image.get(), 0, 0, 0, 0,
                      screen_width, screen_height);
            XFlush(x);
            redraw = false;
        }
    }
};

Frontend::Frontend(bool show_window, bool trace) : trace(trace)
{
    if (show_window) {
        window = std::make_unique<Window>(trace);
    }
}

Frontend::~Frontend() = default;

void Frontend::refresh(const RealMode& machine, const VideoBios& video, bool pace)
{
    window->events(input_enabled);
    const auto now = std::chrono::steady_clock::now();
    const auto paced = input_enabled || pace;
    if (!paced && !window->redraw && now < window->next_refresh) {
        return;
    }
    window->present(vga_rgb(machine, video));
    if (!pending_scene.empty()) {
        if (trace) {
            XSync(window->display.get(), False);
            std::cout << "x11_" << pending_scene << "_presented=1" << std::endl;
        }
        pending_scene = {};
    }
    // Pace retraces during input or playback so keyboard and PCM keep real time.
    if (paced) {
        std::this_thread::sleep_until(window->next_refresh);
    }
    window->next_refresh = std::max(now, window->next_refresh) + frame_duration;
}

void Frontend::present_indexed(const std::uint8_t* indices, const std::uint8_t* palette_rgb)
{
    window->events(input_enabled);
    window->present(indexed_rgb(indices, palette_rgb, 0xff));
}

void Frontend::pump_events()
{
    window->events(input_enabled);
    if (window->redraw && window->painted) {
        window->present(window->last_frame);
    }
}

void Frontend::pause_input()
{
    input_enabled = false;
    pending_scene = {};
    if (window) {
        window->scan_codes.clear();
    }
}

bool Frontend::keyboard_pending() const
{
    return input_enabled && window && !window->scan_codes.empty();
}

std::uint8_t Frontend::read_keyboard()
{
    if (!keyboard_pending()) {
        return 0;
    }
    const auto scan = window->scan_codes.front();
    window->scan_codes.pop_front();
    if (trace) {
        std::cout << "keyboard_scan=" << std::hex << unsigned(scan) << std::endl;
    }
    return scan;
}
