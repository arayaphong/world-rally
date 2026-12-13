/* A temporary two-axis Linux joystick for real DOSBox menu replay. */
#include <fcntl.h>
#include <linux/uinput.h>
#include <stdio.h>
#include <sys/ioctl.h>
#include <unistd.h>

static int emit(int fd, unsigned short type, unsigned short code, int value)
{
    const struct input_event event = {.type = type, .code = code, .value = value};
    return write(fd, &event, sizeof(event)) == sizeof(event) ? 0 : -1;
}

int main(void)
{
    int fd = open("/dev/uinput", O_WRONLY | O_CLOEXEC);
    if (fd < 0) {
        perror("/dev/uinput");
        return 1;
    }
    struct uinput_setup device = {
        .id = {.bustype = BUS_USB, .vendor = 0x1088, .product = 0x1001, .version = 1},
        .name = "World Rally DOSBox test gamepad",
    };
    struct uinput_abs_setup axis = {.absinfo = {.minimum = -32768, .maximum = 32767}};
    char system_name[64];
    int ok = ioctl(fd, UI_SET_EVBIT, EV_ABS) == 0 && ioctl(fd, UI_SET_EVBIT, EV_KEY) == 0;
    for (unsigned short code = ABS_X; code <= ABS_Y; ++code) {
        axis.code = code;
        ok = ok && ioctl(fd, UI_SET_ABSBIT, code) == 0 && ioctl(fd, UI_ABS_SETUP, &axis) == 0;
    }
    for (unsigned short button = BTN_GAMEPAD; button < BTN_GAMEPAD + 4; ++button)
        ok = ok && ioctl(fd, UI_SET_KEYBIT, button) == 0;
    ok = ok && ioctl(fd, UI_DEV_SETUP, &device) == 0 && ioctl(fd, UI_DEV_CREATE, 0) == 0;
    if (ok && ioctl(fd, UI_GET_SYSNAME(sizeof(system_name)), system_name) >= 0) {
        printf("%s\n", system_name);
        fflush(stdout);
        unsigned button, pressed;
        while (scanf("%u %u", &button, &pressed) == 2) {
            if (button >= 4 || pressed > 1 ||
                emit(fd, EV_KEY, BTN_GAMEPAD + button, (int)pressed) < 0 ||
                emit(fd, EV_SYN, SYN_REPORT, 0) < 0) {
                ok = 0;
                break;
            }
        }
        ioctl(fd, UI_DEV_DESTROY, 0);
    } else {
        perror("create test gamepad");
        ok = 0;
    }
    close(fd);
    return ok ? 0 : 1;
}
