// An Xbox One gamepad for verify_gamepad.py. It runs on the phone as root.
// Reads "TYPE CODE VALUE" lines and writes "MILLISECONDS STRONG WEAK" for every rumble, "ready" first.
// The pad is unplugged when the input ends.
#include <linux/uinput.h>
#include <poll.h>
#include <sys/ioctl.h>
#include <unistd.h>
#include <fcntl.h>

#include <cstdio>
#include <cstring>
#include <ctime>
#include <map>

namespace {

int fd;

void send(int type, int code, int value)
{
    input_event event{};
    event.type = type;
    event.code = code;
    event.value = value;
    if (write(fd, &event, sizeof(event)) != sizeof(event)) std::perror("write");
}

void add_axis(int code, int low, int high)
{
    uinput_abs_setup axis{};
    axis.code = code;
    axis.absinfo.minimum = low;
    axis.absinfo.maximum = high;
    ioctl(fd, UI_SET_ABSBIT, code);
    ioctl(fd, UI_ABS_SETUP, &axis);
}

long long now_ms()
{
    timespec now{};
    clock_gettime(CLOCK_MONOTONIC, &now);
    return now.tv_sec * 1000ll + now.tv_nsec / 1000000;
}

} // namespace

int main()
{
    fd = open("/dev/uinput", O_RDWR | O_NONBLOCK);
    if (fd < 0) return std::perror("/dev/uinput"), 1;
    for (const int type : {EV_KEY, EV_ABS, EV_FF}) ioctl(fd, UI_SET_EVBIT, type);
    for (const int key : {BTN_A, BTN_B, BTN_X, BTN_Y, BTN_TL, BTN_TR, BTN_SELECT, BTN_START, BTN_MODE, BTN_THUMBL, BTN_THUMBR})
        ioctl(fd, UI_SET_KEYBIT, key);
    ioctl(fd, UI_SET_FFBIT, FF_RUMBLE);
    for (const int stick : {ABS_X, ABS_Y, ABS_RX, ABS_RY}) add_axis(stick, -32768, 32767);
    for (const int trigger : {ABS_Z, ABS_RZ}) add_axis(trigger, 0, 1023);
    for (const int hat : {ABS_HAT0X, ABS_HAT0Y}) add_axis(hat, -1, 1);
    uinput_setup setup{};
    setup.id = {BUS_USB, 0x045e, 0x02ea, 1};
    setup.ff_effects_max = 16;
    std::strcpy(setup.name, "Test pad");
    if (ioctl(fd, UI_DEV_SETUP, &setup) < 0 || ioctl(fd, UI_DEV_CREATE) < 0) return std::perror("uinput"), 1;
    std::setvbuf(stdin, nullptr, _IONBF, 0);
    std::setvbuf(stdout, nullptr, _IOLBF, 0);
    std::puts("ready");

    std::map<int, ff_rumble_effect> effects;
    pollfd sources[] = {{STDIN_FILENO, POLLIN, 0}, {fd, POLLIN, 0}};
    while (poll(sources, 2, -1) > 0) {
        if (sources[0].revents) {
            int type, code, value;
            if (std::scanf("%d %d %d", &type, &code, &value) != 3) break;
            send(type, code, value);
            send(EV_SYN, SYN_REPORT, 0);
        }
        input_event event{};
        while (read(fd, &event, sizeof(event)) == sizeof(event)) {
            if (event.type == EV_UINPUT && event.code == UI_FF_UPLOAD) {
                uinput_ff_upload upload{};
                upload.request_id = event.value;
                ioctl(fd, UI_BEGIN_FF_UPLOAD, &upload);
                effects[upload.effect.id] = upload.effect.u.rumble;
                upload.retval = 0;
                ioctl(fd, UI_END_FF_UPLOAD, &upload);
            } else if (event.type == EV_UINPUT && event.code == UI_FF_ERASE) {
                uinput_ff_erase erase{};
                erase.request_id = event.value;
                ioctl(fd, UI_BEGIN_FF_ERASE, &erase);
                erase.retval = 0;
                ioctl(fd, UI_END_FF_ERASE, &erase);
            } else if (event.type == EV_FF) {
                const auto effect = event.value ? effects[event.code] : ff_rumble_effect{};
                std::printf("%lld %d %d\n", now_ms(), effect.strong_magnitude, effect.weak_magnitude);
            }
        }
    }
    ioctl(fd, UI_DEV_DESTROY);
}
