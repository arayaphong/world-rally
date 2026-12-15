#include "native_frontend.h"
#include "module_abi.h"
#include "simd_blit.h"

#include <X11/XKBlib.h>
#include <X11/Xutil.h>
#include <X11/keysym.h>
#include <poll.h>
#include <sys/eventfd.h>
#include <unistd.h>

#include <algorithm>
#include <array>
#include <cerrno>
#include <condition_variable>
#include <cstdlib>
#include <deque>
#include <exception>
#include <iostream>
#include <mutex>
#include <set>
#include <stdexcept>
#include <system_error>
#include <thread>

namespace {
constexpr unsigned width = WRF_FRAME_WIDTH, height = WRF_FRAME_HEIGHT;

struct IndexedFrame {
    std::array<std::uint8_t, width * height> pixels;
    std::array<std::uint8_t, WRF_PALETTE_BYTES> palette;
};

wrf_key native_key(KeySym key)
{
    switch (key) {
    case XK_Up: return WRF_KEY_UP;
    case XK_Down: return WRF_KEY_DOWN;
    case XK_Left: return WRF_KEY_LEFT;
    case XK_Right: return WRF_KEY_RIGHT;
    case XK_Return: return WRF_KEY_ENTER;
    case XK_space: return WRF_KEY_SPACE;
    case XK_Escape: return WRF_KEY_ESCAPE;
    case XK_Shift_R: return WRF_KEY_RSHIFT;
    default: return WRF_KEY_NONE;
    }
}

unsigned long pixel_component(unsigned value, unsigned long mask)
{
    const auto unit = mask & (0ul - mask);
    return ((value * (mask / unit) + 127) / 255) * unit;
}

struct ImageDeleter {
    void operator()(XImage* image) const { XDestroyImage(image); }
};

struct DrawWindow {
    std::unique_ptr<Display, decltype(&XCloseDisplay)> display{XOpenDisplay(nullptr), &XCloseDisplay};
    ::Window id{};
    Atom protocols{}, delete_window{};
    std::unique_ptr<XImage, ImageDeleter> image;
    bool painted{}, redraw{}, detectable_repeat{};
    std::set<wrf_key> held;

    DrawWindow()
    {
        if (!display) throw std::runtime_error("cannot connect to an X11 display");
        auto* x = display.get();
        const int screen = DefaultScreen(x);
        auto* visual = DefaultVisual(x, screen);
        if (visual->c_class != TrueColor)
            throw std::runtime_error("the X11 window requires a TrueColor visual");
        id = XCreateSimpleWindow(x, RootWindow(x, screen), 0, 0, width, height,
                                 0, BlackPixel(x, screen), BlackPixel(x, screen));
        XStoreName(x, id, "World Rally Fever");
        XSizeHints sizing{};
        sizing.flags = PMinSize | PMaxSize;
        sizing.min_width = sizing.max_width = width;
        sizing.min_height = sizing.max_height = height;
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
                                 width, height, 32, 0));
        if (!image) throw std::runtime_error("cannot create the X11 frame buffer");
        image->data = static_cast<char*>(std::calloc(image->bytes_per_line, height));
        if (!image->data) throw std::bad_alloc();
        XMapWindow(x, id);
        XFlush(x);
    }

    template <class SendKey>
    void events(SendKey send)
    {
        auto* x = display.get();
        while (XPending(x)) {
            XEvent event{};
            XNextEvent(x, &event);
            if (event.type == DestroyNotify ||
                (event.type == ClientMessage && event.xclient.message_type == protocols &&
                 event.xclient.format == 32 && Atom(event.xclient.data.l[0]) == delete_window))
                throw NativeFrontend::Closed{};
            if (event.type == Expose) redraw = true;
            if (event.type == FocusOut) {
                for (auto key : held) send(wrf_key_event{key, false});
                held.clear();
            }
            if (event.type != KeyPress && event.type != KeyRelease) continue;
            auto key = native_key(XLookupKeysym(&event.xkey, 0));
            if (key == WRF_KEY_NONE) continue;
            const bool pressed = event.type == KeyPress;
            if (!pressed && !detectable_repeat && XPending(x)) {
                XEvent next{};
                XPeekEvent(x, &next);
                if (next.type == KeyPress && next.xkey.keycode == event.xkey.keycode &&
                    next.xkey.time == event.xkey.time)
                    continue;
            }
            if (pressed ? held.insert(key).second : held.erase(key) != 0)
                send(wrf_key_event{key, pressed});
        }
    }

    void paint(const IndexedFrame& frame)
    {
        std::array<unsigned long, 256> colors;
        for (unsigned i = 0; i < colors.size(); ++i) {
            const auto* rgb = frame.palette.data() + i * 3;
            colors[i] = pixel_component(rgb[0], image->red_mask) |
                        pixel_component(rgb[1], image->green_mask) |
                        pixel_component(rgb[2], image->blue_mask);
        }
        const std::uint16_t endian = 1;
        const int native_order = (*reinterpret_cast<const std::uint8_t*>(&endian) == 1) ? LSBFirst : MSBFirst;
        if (image->format == ZPixmap && image->bits_per_pixel == 32 &&
            image->byte_order == native_order && (image->bytes_per_line % 4) == 0) {
            std::array<std::uint32_t, 256> lut;
            for (unsigned i = 0; i < lut.size(); ++i) lut[i] = static_cast<std::uint32_t>(colors[i]);
            for (unsigned y = 0; y < height; ++y) {
                auto* dst = reinterpret_cast<std::uint32_t*>(
                    image->data + static_cast<std::size_t>(y) * image->bytes_per_line);
                wrf_simd_palette_u8_to_u32(
                    dst, frame.pixels.data() + static_cast<std::size_t>(y) * width, lut.data(), width);
            }
        } else {
            for (unsigned y = 0; y < height; ++y)
                for (unsigned x = 0; x < width; ++x)
                    XPutPixel(image.get(), x, y, colors[frame.pixels[y * width + x]]);
        }
        painted = redraw = true;
    }

    void repaint()
    {
        if (!redraw || !painted) return;
        auto* x = display.get();
        XPutImage(x, id, DefaultGC(x, DefaultScreen(x)), image.get(), 0, 0, 0, 0, width, height);
        XFlush(x);
        redraw = false;
    }
};

class Wake {
public:
    Wake() : fd(eventfd(0, EFD_CLOEXEC | EFD_NONBLOCK))
    {
        if (fd == -1) throw std::system_error(errno, std::generic_category(), "create X11 wakeup");
    }

    ~Wake() { close(fd); }

    void notify() const noexcept
    {
        while (eventfd_write(fd, 1) == -1 && errno == EINTR) {}
    }

    void wait(int x11) const
    {
        pollfd sources[] = {{fd, POLLIN, 0}, {x11, POLLIN, 0}};
        int result;
        do {
            result = ::poll(sources, 2, -1);
        } while (result < 0 && errno == EINTR);
        if (result < 0) throw std::system_error(errno, std::generic_category(), "poll X11 window");
        if (sources[1].revents & (POLLERR | POLLHUP | POLLNVAL))
            throw std::runtime_error("lost the X11 connection");
        if (sources[0].revents & POLLIN) {
            eventfd_t value;
            while (eventfd_read(fd, &value) == -1 && errno == EINTR) {}
        }
    }

private:
    int fd;
};
}

struct NativeFrontend::Window {
    Wake wake;
    mutable std::mutex mutex;
    std::condition_variable started;
    std::exception_ptr failure;
    std::deque<wrf_key_event> keys;
    IndexedFrame pending{};
    ::Window id{};
    bool has_frame{}, stopping{};
    std::thread worker;

    Window() : worker([this] { run(); })
    {
        std::unique_lock lock(mutex);
        started.wait(lock, [&] { return id || failure; });
        if (failure) {
            lock.unlock();
            worker.join();
            std::rethrow_exception(failure);
        }
    }

    ~Window()
    {
        {
            std::lock_guard lock(mutex);
            stopping = true;
        }
        wake.notify();
        worker.join();
    }

    void throw_on_failure() const
    {
        if (failure) std::rethrow_exception(failure);
    }

    void run() noexcept
    {
        try {
            DrawWindow x11;
            {
                std::lock_guard lock(mutex);
                id = x11.id;
            }
            started.notify_one();
            IndexedFrame frame;
            for (;;) {
                x11.events([this](wrf_key_event event) {
                    std::lock_guard lock(mutex);
                    keys.push_back(event);
                });
                bool paint;
                {
                    std::lock_guard lock(mutex);
                    paint = has_frame && (!x11.painted || frame.pixels != pending.pixels ||
                                          frame.palette != pending.palette);
                    if (!paint && stopping) return;
                    if (paint) frame = pending;
                    has_frame = false;
                }
                if (paint) {
                    x11.paint(frame);
                    x11.repaint();
                    continue;
                }
                x11.repaint();
                if (!XPending(x11.display.get())) wake.wait(ConnectionNumber(x11.display.get()));
            }
        } catch (...) {
            {
                std::lock_guard lock(mutex);
                failure = std::current_exception();
            }
            started.notify_one();
        }
    }
};

NativeFrontend::NativeFrontend(bool trace) : window(std::make_unique<Window>())
{
    if (trace) std::cout << "x11_window=" << std::hex << window->id << std::dec << std::endl;
}

NativeFrontend::~NativeFrontend() = default;

void NativeFrontend::present(const std::uint8_t* indices, const std::uint8_t* palette)
{
    {
        std::lock_guard lock(window->mutex);
        window->throw_on_failure();
        std::copy_n(indices, window->pending.pixels.size(), window->pending.pixels.begin());
        std::copy_n(palette, window->pending.palette.size(), window->pending.palette.begin());
        window->has_frame = true;
    }
    window->wake.notify();
}

bool NativeFrontend::poll(wrf_key_event& event)
{
    std::lock_guard lock(window->mutex);
    window->throw_on_failure();
    if (window->keys.empty()) return false;
    event = window->keys.front();
    window->keys.pop_front();
    return true;
}

void NativeFrontend::check() const
{
    std::lock_guard lock(window->mutex);
    window->throw_on_failure();
}
