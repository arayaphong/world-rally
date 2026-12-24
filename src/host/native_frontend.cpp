#include "native_frontend.h"
#include "native_gamepad.h"
#include "module_abi.h"
#include "scene_ticks.h"
#include "simd_blit.h"

#include <X11/XKBlib.h>
#include <X11/Xutil.h>
#include <X11/keysym.h>
#include <X11/extensions/XShm.h>
#include <fcntl.h>
#include <glob.h>
#include <poll.h>
#include <sys/eventfd.h>
#include <sys/ioctl.h>
#include <sys/ipc.h>
#include <sys/shm.h>
#include <sys/socket.h>
#include <sys/un.h>
#include <unistd.h>

#include <algorithm>
#include <array>
#include <cerrno>
#include <chrono>
#include <condition_variable>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <deque>
#include <exception>
#include <iostream>
#include <mutex>
#include <set>
#include <stdexcept>
#include <string>
#include <system_error>
#include <thread>
#include <vector>

namespace {
constexpr unsigned width = WRF_FRAME_WIDTH, height = WRF_FRAME_HEIGHT;

struct IndexedFrame {
    std::array<std::uint8_t, width * height> pixels;
    std::array<std::uint8_t, WRF_PALETTE_BYTES> palette;
};

wrf_key native_key(KeySym key)
{
    switch (key) {
    case XK_Up: case XK_KP_Up: return WRF_KEY_UP;
    case XK_Down: case XK_KP_Down: return WRF_KEY_DOWN;
    case XK_Left: case XK_KP_Left: return WRF_KEY_LEFT;
    case XK_Right: case XK_KP_Right: return WRF_KEY_RIGHT;
    case XK_Return: case XK_KP_Enter: return WRF_KEY_ENTER;
    case XK_space: return WRF_KEY_SPACE;
    case XK_Escape: return WRF_KEY_ESCAPE;
    case XK_Shift_R: return WRF_KEY_RSHIFT;
    case XK_Shift_L: return WRF_KEY_LSHIFT;
    case XK_Tab: case XK_ISO_Left_Tab: return WRF_KEY_TAB;
    case XK_Control_L: case XK_Control_R: return WRF_KEY_CTRL;
    case XK_Alt_L: case XK_Alt_R: case XK_Meta_L: case XK_Meta_R:
    case XK_ISO_Level3_Shift: return WRF_KEY_ALT;
    case XK_Caps_Lock: return WRF_KEY_CAPSLOCK;
    case XK_a: case XK_A: return WRF_KEY_A;
    case XK_b: case XK_B: return WRF_KEY_B;
    case XK_c: case XK_C: return WRF_KEY_C;
    case XK_d: case XK_D: return WRF_KEY_D;
    case XK_e: case XK_E: return WRF_KEY_E;
    case XK_f: case XK_F: return WRF_KEY_F;
    case XK_g: case XK_G: return WRF_KEY_G;
    case XK_h: case XK_H: return WRF_KEY_H;
    case XK_i: case XK_I: return WRF_KEY_I;
    case XK_j: case XK_J: return WRF_KEY_J;
    case XK_k: case XK_K: return WRF_KEY_K;
    case XK_l: case XK_L: return WRF_KEY_L;
    case XK_m: case XK_M: return WRF_KEY_M;
    case XK_n: case XK_N: return WRF_KEY_N;
    case XK_o: case XK_O: return WRF_KEY_O;
    case XK_p: case XK_P: return WRF_KEY_P;
    case XK_q: case XK_Q: return WRF_KEY_Q;
    case XK_r: case XK_R: return WRF_KEY_R;
    case XK_s: case XK_S: return WRF_KEY_S;
    case XK_t: case XK_T: return WRF_KEY_T;
    case XK_u: case XK_U: return WRF_KEY_U;
    case XK_v: case XK_V: return WRF_KEY_V;
    case XK_w: case XK_W: return WRF_KEY_W;
    case XK_x: case XK_X: return WRF_KEY_X;
    case XK_y: case XK_Y: return WRF_KEY_Y;
    case XK_z: case XK_Z: return WRF_KEY_Z;
    case XK_bracketleft: return WRF_KEY_LBRACKET;
    case XK_bracketright: return WRF_KEY_RBRACKET;
    case XK_semicolon: return WRF_KEY_SEMICOLON;
    case XK_apostrophe: return WRF_KEY_APOSTROPHE;
    case XK_grave: return WRF_KEY_GRAVE;
    case XK_comma: return WRF_KEY_COMMA;
    case XK_period: return WRF_KEY_PERIOD;
    case XK_slash: return WRF_KEY_SLASH;
    case XK_backslash: case XK_less: return WRF_KEY_BACKSLASH;
    case XK_Home: case XK_KP_Home: return WRF_KEY_HOME;
    case XK_Prior: case XK_KP_Prior: return WRF_KEY_PAGEUP;
    case XK_End: case XK_KP_End: return WRF_KEY_END;
    case XK_Next: case XK_KP_Next: return WRF_KEY_PAGEDOWN;
    case XK_Insert: case XK_KP_Insert: return WRF_KEY_INSERT;
    case XK_Delete: case XK_KP_Delete: return WRF_KEY_DELETE;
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

// Set while the window thread tries to share memory with the X server.
bool shm_refused;

int note_shm_error(Display*, XErrorEvent*)
{
    shm_refused = true;
    return 0;
}

struct DrawWindow {
    std::unique_ptr<Display, decltype(&XCloseDisplay)> display{XOpenDisplay(nullptr), &XCloseDisplay};
    ::Window id{};
    Atom protocols{}, delete_window{};
    XShmSegmentInfo shared{};
    bool uses_shm{};
    std::unique_ptr<XImage, ImageDeleter> image;
    bool painted{}, redraw{}, detectable_repeat{}, focused{};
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

        if (!share_image(visual, screen)) {
            image.reset(XCreateImage(x, visual, DefaultDepth(x, screen), ZPixmap, 0, nullptr,
                                     width, height, 32, 0));
            if (!image) throw std::runtime_error("cannot create the X11 frame buffer");
            image->data = static_cast<char*>(std::calloc(image->bytes_per_line, height));
            if (!image->data) throw std::bad_alloc();
        }
        XMapWindow(x, id);
        XFlush(x);
    }

    ~DrawWindow()
    {
        if (!uses_shm) return;
        XShmDetach(display.get(), &shared);
        image.reset();
        shmdt(shared.shmaddr);
    }

    // Let a local X server read the frame directly instead of copying it through the socket.
    // A remote server cannot attach the segment, so the caller then falls back.
    bool share_image(Visual* visual, int screen)
    {
        auto* x = display.get();
        if (!XShmQueryExtension(x)) return false;
        std::unique_ptr<XImage, ImageDeleter> candidate(
            XShmCreateImage(x, visual, DefaultDepth(x, screen), ZPixmap, nullptr, &shared, width, height));
        if (!candidate) return false;
        shared.shmid = shmget(IPC_PRIVATE, static_cast<std::size_t>(candidate->bytes_per_line) * height,
                              IPC_CREAT | 0600);
        if (shared.shmid < 0) return false;
        void* memory = shmat(shared.shmid, nullptr, 0);
        if (memory != reinterpret_cast<void*>(-1)) {
            shared.shmaddr = candidate->data = static_cast<char*>(memory);
            shared.readOnly = True;
            shm_refused = false;
            XSync(x, False);
            const auto previous = XSetErrorHandler(note_shm_error);
            uses_shm = XShmAttach(x, &shared) && XSync(x, False) && !shm_refused;
            XSetErrorHandler(previous);
            if (!uses_shm) shmdt(memory);
        }
        // Both sides hold it now. The system frees it once they have gone, even after a crash.
        shmctl(shared.shmid, IPC_RMID, nullptr);
        if (uses_shm) image = std::move(candidate);
        return uses_shm;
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
            if (event.type == FocusIn) focused = true;
            if (event.type == FocusOut) {
                focused = false;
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
        auto* gc = DefaultGC(x, DefaultScreen(x));
        if (uses_shm) {
            // Wait for the server to finish reading before the next frame overwrites the image.
            XShmPutImage(x, id, gc, image.get(), 0, 0, 0, 0, width, height, False);
            XSync(x, False);
        } else {
            XPutImage(x, id, gc, image.get(), 0, 0, 0, 0, width, height);
            XFlush(x);
        }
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
        if (sources[0].revents & POLLIN) consume();
    }

    int event_fd() const noexcept { return fd; }

    void consume() const noexcept
    {
        eventfd_t value;
        while (eventfd_read(fd, &value) == -1 && errno == EINTR) {}
    }

private:
    int fd;
};

bool is_headless()
{
    const char* v = std::getenv("WRF_HEADLESS");
    return v && *v && std::string(v) != "0";
}

bool write_all(int fd, const void* buf, std::size_t size)
{
    const auto* ptr = static_cast<const std::uint8_t*>(buf);
    std::size_t sent = 0;
    while (sent < size) {
        const ssize_t n = ::send(fd, ptr + sent, size - sent, MSG_NOSIGNAL);
        if (n > 0) {
            sent += static_cast<std::size_t>(n);
            continue;
        }
        if (n < 0 && errno == EINTR) continue;
        if (n < 0 && (errno == EAGAIN || errno == EWOULDBLOCK)) {
            pollfd pfd{fd, POLLOUT, 0};
            while (::poll(&pfd, 1, -1) < 0 && errno == EINTR) {}
            continue;
        }
        return false;
    }
    return true;
}

struct HeadlessSocket {
    std::string path;
    int listen_fd = -1;
    int client_fd = -1;
    std::string rx;
    bool painted = false;
    std::set<wrf_key> held;
    IndexedFrame current{};

    HeadlessSocket()
    {
        path = "/tmp/wrf-headless-" + std::to_string(static_cast<long>(getpid())) + ".sock";
        ::unlink(path.c_str());
        listen_fd = ::socket(AF_UNIX, SOCK_STREAM | SOCK_NONBLOCK | SOCK_CLOEXEC, 0);
        if (listen_fd < 0) throw std::system_error(errno, std::generic_category(), "create headless socket");
        sockaddr_un addr{};
        if (path.size() >= sizeof(addr.sun_path)) {
            ::close(listen_fd);
            throw std::runtime_error("headless socket path too long");
        }
        addr.sun_family = AF_UNIX;
        std::memcpy(addr.sun_path, path.c_str(), path.size() + 1);
        if (::bind(listen_fd, reinterpret_cast<const sockaddr*>(&addr), sizeof(addr)) < 0 ||
            ::listen(listen_fd, 4) < 0) {
            const int err = errno;
            ::close(listen_fd);
            ::unlink(path.c_str());
            throw std::system_error(err, std::generic_category(), "bind headless socket");
        }
    }

    ~HeadlessSocket()
    {
        if (client_fd >= 0) ::close(client_fd);
        if (listen_fd >= 0) ::close(listen_fd);
        ::unlink(path.c_str());
    }

    void close_client() noexcept
    {
        if (client_fd >= 0) {
            ::close(client_fd);
            client_fd = -1;
        }
        rx.clear();
    }
};

class LinuxRumble {
    using Clock = std::chrono::steady_clock;
    int fd = -1;
    bool attempted = false;
    ff_effect effect{};
    Clock::time_point start{};
    unsigned strength = 0, slice = 0;

    void fail(const char* operation, int error)
    {
        std::cerr << "joystick rumble: " << operation << ": " << std::strerror(error) << '\n';
        if (fd >= 0) close(fd);
        fd = -1;
        strength = 0;
    }

    void connect()
    {
        attempted = true;
        // jsN and eventN numbers are independent; only use js0's own evdev node.
        glob_t nodes{};
        const int result = glob("/sys/class/input/js0/device/event[0-9]*", 0, nullptr, &nodes);
        if (result || nodes.gl_pathc != 1) {
            globfree(&nodes);
            std::cerr << "joystick rumble: cannot identify the evdev node for js0\n";
            return;
        }
        const std::string path = std::string("/dev/input") + std::strrchr(nodes.gl_pathv[0], '/');
        globfree(&nodes);
        fd = open(path.c_str(), O_RDWR | O_NONBLOCK | O_CLOEXEC);
        if (fd < 0) return fail(path.c_str(), errno);
        constexpr unsigned bits = sizeof(unsigned long) * 8;
        unsigned long supported[(FF_CNT + bits - 1) / bits]{};
        if (ioctl(fd, EVIOCGBIT(EV_FF, sizeof(supported)), supported) < 0)
            return fail("EVIOCGBIT", errno);
        if (!(supported[FF_RUMBLE / bits] & (1ul << (FF_RUMBLE % bits))))
            return fail(path.c_str(), EOPNOTSUPP);
        effect.type = FF_RUMBLE;
        effect.id = -1;
        effect.replay.length = 45; // Self-stop even when the next 29 ms slice is delayed.
    }

    void play(bool on)
    {
        input_event event{};
        event.type = EV_FF;
        event.code = effect.id;
        event.value = on;
        const auto n = write(fd, &event, sizeof(event));
        if (n != sizeof(event)) fail("EV_FF", n < 0 ? errno : EIO);
    }

public:
    ~LinuxRumble() { reset(); }

    void reset()
    {
        if (fd >= 0) close(fd); // evdev also removes any effects owned by this fd.
        fd = -1;
        attempted = false;
        strength = 0;
    }

    void trigger(unsigned percent)
    {
        if (!percent) {
            if (strength) play(false);
            strength = 0;
            return;
        }
        if (!attempted) connect();
        if (fd < 0) return;
        strength = percent;
        start = Clock::now();
        slice = 0;
        update();
    }

    void update()
    {
        if (!strength) return;
        // Tapered RMS of skid_turn.wav, two game ticks per slice.
        constexpr std::array<unsigned, 7> envelope{100, 72, 56, 50, 31, 19, 13};
        const auto index = std::size_t((Clock::now() - start) / (2 * scene_tick_period));
        if (index < slice) return;
        if (index >= envelope.size()) return trigger(0);
        slice = index + 1;
        const unsigned level = strength * envelope[index] * 65535u / 10000;
        effect.u.rumble.strong_magnitude = level;
        effect.u.rumble.weak_magnitude = strength == 100 ? level : level / 2;
        if (ioctl(fd, EVIOCSFF, &effect) < 0) return fail("EVIOCSFF", errno);
        play(true);
    }
};

class LinuxGamepad {
    int fd = -1;
    std::chrono::steady_clock::time_point retry{};
    std::array<unsigned char, ABS_CNT> axes{};
    std::array<unsigned short, KEY_MAX - BTN_MISC + 1> buttons{};
    int last_error = 0;

    void disconnect(int error)
    {
        if (error != last_error && error != ENOENT && error != ENODEV)
            std::cerr << "/dev/input/js0: " << std::strerror(error) << '\n';
        last_error = error;
        rumble.reset();
        if (fd >= 0) close(fd);
        fd = -1;
        state = {};
        retry = std::chrono::steady_clock::now() + std::chrono::seconds(1);
    }

public:
    GamepadState state;
    LinuxRumble rumble;
    bool connected() const { return fd >= 0; }
    ~LinuxGamepad() { if (fd >= 0) close(fd); }

    template<class Changed>
    void read_events(Changed changed)
    {
        if (fd < 0) {
            if (std::chrono::steady_clock::now() < retry) return;
            fd = open("/dev/input/js0", O_RDONLY | O_NONBLOCK | O_CLOEXEC);
            if (fd < 0 || ioctl(fd, JSIOCGAXMAP, axes.data()) < 0 ||
                ioctl(fd, JSIOCGBTNMAP, buttons.data()) < 0) {
                disconnect(errno);
                return;
            }
            last_error = 0;
            if (std::getenv("WRF_TRACE")) std::cerr << "native_gamepad=/dev/input/js0\n";
        }
        for (;;) {
            js_event event{};
            const auto n = read(fd, &event, sizeof(event));
            if (n < 0 && errno == EINTR) continue;
            if (n < 0 && errno == EAGAIN) return;
            if (n != sizeof(event)) {
                disconnect(n < 0 ? errno : EIO);
                return;
            }
            const auto type = event.type & ~JS_EVENT_INIT;
            if (type == JS_EVENT_AXIS && event.number < axes.size() && axes[event.number] < ABS_CNT)
                state.axes[axes[event.number]] = event.value;
            if (type == JS_EVENT_BUTTON && buttons[event.number] < KEY_CNT)
                state.buttons[buttons[event.number]] = event.value;
            if (!(event.type & JS_EVENT_INIT)) changed();
        }
    }
};

} // namespace

struct NativeFrontend::Window {
    Wake wake;
    mutable std::mutex mutex;
    std::condition_variable started;
    std::exception_ptr failure;
    std::deque<wrf_key_event> keys;
    LinuxGamepad gamepad;
    GamepadState::Keys pad_keys{}, keyboard{}, blocked{};
    GamepadMode mode = GamepadMode::Menu;
    bool focused{}, was_focused{};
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
        if (is_headless()) {
            run_headless();
            return;
        }
        try {
            DrawWindow x11;
            if (std::getenv("WRF_TRACE")) std::cerr << "x11_shared_memory=" << x11.uses_shm << std::endl;
            {
                std::lock_guard lock(mutex);
                id = x11.id;
            }
            started.notify_one();
            IndexedFrame frame;
            for (;;) {
                x11.events([this](wrf_key_event event) {
                    std::lock_guard lock(mutex);
                    keyboard[event.key] = event.pressed;
                    if (!pad_keys[event.key]) keys.push_back(event);
                });
                bool paint;
                {
                    std::lock_guard lock(mutex);
                    focused = x11.focused;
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

    void run_headless() noexcept
    {
        try {
            HeadlessSocket hs;
            {
                std::lock_guard lock(mutex);
                id = static_cast<::Window>(getpid());
            }
            started.notify_one();

            std::vector<std::uint8_t> rgb(width * height * 3);
            for (;;) {
                bool should_stop = false;
                {
                    std::lock_guard lock(mutex);
                    if (has_frame) {
                        hs.current = pending;
                        hs.painted = true;
                        has_frame = false;
                    }
                    should_stop = stopping;
                }
                if (should_stop) return;

                for (;;) {
                    const int accepted = ::accept4(hs.listen_fd, nullptr, nullptr, SOCK_NONBLOCK | SOCK_CLOEXEC);
                    if (accepted < 0) {
                        if (errno == EINTR) continue;
                        break;
                    }
                    hs.close_client();
                    hs.client_fd = accepted;
                }

                pollfd pfds[3] = {
                    {wake.event_fd(), POLLIN, 0},
                    {hs.listen_fd, POLLIN, 0},
                    {hs.client_fd, POLLIN, 0},
                };
                const nfds_t nfds = hs.client_fd >= 0 ? 3 : 2;
                int rc;
                do {
                    rc = ::poll(pfds, nfds, -1);
                } while (rc < 0 && errno == EINTR);
                if (rc < 0) throw std::system_error(errno, std::generic_category(), "poll headless frontend");

                if (pfds[0].revents & POLLIN) wake.consume();

                if (hs.client_fd >= 0 && (pfds[2].revents & (POLLIN | POLLERR | POLLHUP | POLLNVAL))) {
                    char buf[1024];
                    for (;;) {
                        const ssize_t n = ::recv(hs.client_fd, buf, sizeof(buf), 0);
                        if (n > 0) {
                            hs.rx.append(buf, static_cast<std::size_t>(n));
                            continue;
                        }
                        if (n == 0) {
                            hs.close_client();
                        } else if (errno == EINTR) {
                            continue;
                        } else if (errno != EAGAIN && errno != EWOULDBLOCK) {
                            hs.close_client();
                        }
                        break;
                    }
                    std::size_t pos;
                    while (hs.client_fd >= 0 && (pos = hs.rx.find('\n')) != std::string::npos) {
                        const std::string cmd = hs.rx.substr(0, pos);
                        hs.rx.erase(0, pos + 1);
                        if (cmd.empty()) continue;

                        {
                            std::lock_guard lock(mutex);
                            if (has_frame) {
                                hs.current = pending;
                                hs.painted = true;
                                has_frame = false;
                            }
                        }

                        if (cmd[0] == 'C') {
                            throw NativeFrontend::Closed{};
                        } else if (cmd[0] == 'M') {
                            const char reply[2] = {hs.painted ? '1' : '0', '\n'};
                            if (!write_all(hs.client_fd, reply, 2)) hs.close_client();
                        } else if (cmd[0] == 'R') {
                            for (std::size_t i = 0; i < width * height; ++i) {
                                const std::uint8_t idx = hs.current.pixels[i];
                                rgb[i * 3 + 0] = hs.current.palette[idx * 3 + 0];
                                rgb[i * 3 + 1] = hs.current.palette[idx * 3 + 1];
                                rgb[i * 3 + 2] = hs.current.palette[idx * 3 + 2];
                            }
                            if (!write_all(hs.client_fd, rgb.data(), rgb.size())) hs.close_client();
                        } else if (cmd[0] == 'F') {
                            std::lock_guard lock(mutex);
                            for (auto k : hs.held) keys.push_back(wrf_key_event{k, false});
                            hs.held.clear();
                        } else if (cmd[0] == 'K') {
                            unsigned code = 0, pressed_val = 0;
                            if (std::sscanf(cmd.c_str(), "K %u %u", &code, &pressed_val) == 2 &&
                                ((code > WRF_KEY_NONE && code < WRF_KEY_COUNT) || wrf_is_pad_key(code))) {
                                const auto k = static_cast<wrf_key>(code);
                                const bool pressed = pressed_val != 0;
                                if (pressed ? hs.held.insert(k).second : hs.held.erase(k) != 0) {
                                    std::lock_guard lock(mutex);
                                    keys.push_back(wrf_key_event{k, pressed});
                                }
                            }
                        }
                    }
                }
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

std::int32_t NativeFrontend::update_gamepad(GamepadMode mode)
{
    auto& w = *window;
    std::lock_guard lock(w.mutex);
    if (!w.focused && !w.was_focused) return 0;
    const auto sync = [&](bool entering = false) {
        auto now = w.focused ? w.gamepad.state.keys(mode) : GamepadState::Keys{};
        if (entering)
            w.blocked = mode == GamepadMode::Race ? GamepadState::Keys{} : now;
        for (wrf_key key = 1; key < WRF_PAD_END; ++key) {
            if (!now[key]) w.blocked[key] = false;
            if (w.blocked[key]) now[key] = false;
            if (now[key] == w.pad_keys[key] || w.keyboard[key]) continue;
            if (key >= WRF_PAD_UP && mode == GamepadMode::Menu) continue;
            wrf_key_event event{key, now[key]};
            if (entering && now[key]) event.pressed = WRF_PAD_HELD;
            w.keys.push_back(event);
        }
        w.pad_keys = now;
    };
    if (!w.was_focused || mode != w.mode) {
        // Do not replay menu presses across a mode or focus change. ROAD alone
        // knows which held buttons are now bound to the throttle and brake.
        if (mode == GamepadMode::Menu)
            w.keys.erase(std::remove_if(w.keys.begin(), w.keys.end(),
                [](wrf_key_event e) { return wrf_is_pad_key(e.key); }), w.keys.end());
        w.gamepad.read_events([] {});
        sync(true);
    } else {
        w.gamepad.read_events(sync);
        sync();
    }
    w.mode = mode;
    w.was_focused = w.focused;
    if (w.focused && mode == GamepadMode::Race)
        w.gamepad.rumble.update();
    else
        w.gamepad.rumble.trigger(0);
    return w.focused && mode == GamepadMode::Race ? w.gamepad.state.steering() : 0;
}

void NativeFrontend::rumble(unsigned percent)
{
    auto& w = *window;
    std::lock_guard lock(w.mutex);
    if (w.focused && w.mode == GamepadMode::Race && w.gamepad.connected())
        w.gamepad.rumble.trigger(percent);
}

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
