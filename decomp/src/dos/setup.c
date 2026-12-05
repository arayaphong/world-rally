/* Binary SETUP.CFG compatibility for the automatic DOS startup path. */
#include <stdbool.h>
#include <stdint.h>

enum {
    CONFIG_SIZE = 68,
    CONFIG_VERSION = 11,
    CALIBRATION_REQUEST = 0x13,
    CALIBRATION_VALID = 0x14,
    TIMING_OPTION = 0x3b
};

static const char config_path[] = "setup\\setup.cfg";

/* Version 11 defaults fill the unread suffix of a short configuration file.
   Bytes without fields interpreted at startup retain their stored values. */
static uint8_t config[CONFIG_SIZE] = {
    0x0b, 0x00, 0x20, 0x02, 0x07, 0x01, 0x22, 0x56,
    0x00, 0x40, 0xff, 0x04, 0x64, 0x48, 0x50, 0x4b,
    0x4d, 0x1c, 0x36,
    [0x2d] = 0x04, [0x2f] = 0x08, [0x31] = 0x01,
    [0x33] = 0x02, [0x35] = 0x10, [0x37] = 0x20,
    [0x3c] = 0x02, [0x3d] = 0x03, [0x3e] = 0x01, [0x3f] = 0x01,
    [0x40] = 0x01, [0x41] = 0x01,
};

static int dos_call(unsigned ax, unsigned bx, unsigned cx, const void *dx)
{
    unsigned carry;
    __asm__ volatile ("int $0x21" : "+a"(ax), "+b"(bx), "+c"(cx), "+d"(dx), "=@ccc"(carry)
                      : : "memory");
    const unsigned result = ax & 0xffff;
    return carry ? -(int)result : (int)result;
}

static bool load_config(void)
{
    /* The read/write probe distinguishes a stored config from factory defaults. */
    int handle = dos_call(0x3d02, 0, 0, config_path);
    if (handle < 0)
        return false;
    dos_call(0x3e00, handle, 0, 0);
    handle = dos_call(0x3d00, 0, 0, config_path);
    if (handle >= 0) {
        dos_call(0x3f00, handle, sizeof(config), config);
        dos_call(0x3e00, handle, 0, 0);
    }
    return true;
}

static void save_config(void)
{
    const unsigned archive_attribute = 0x20;
    int handle = dos_call(0x3c00, 0, archive_attribute, config_path);
    if (handle >= 0) {
        dos_call(0x4000, handle, sizeof(config), config);
        dos_call(0x3e00, handle, 0, 0);
    }
}

int setup_main(void)
{
    unsigned video_mode = 0x0f00;
    __asm__ volatile ("int $0x10" : "+a"(video_mode) : : "ebx", "cc", "memory");
    if ((uint8_t)video_mode != 0x13) {
        static const char message[] = "setup error : run \"loader.exe\" to execute this program.\r\n$";
        dos_call(0x0900, 0, 0, message);
        return 2;
    }

    bool existing = load_config();
    if (config[0] != CONFIG_VERSION) {
        static const char message[] = "setup error : bad setup.cfg version\r\n$";
        __asm__ volatile ("int $0x10" : : "a"(3) : "cc", "memory");
        dos_call(0x0900, 0, 0, message);
        return 1;
    }

    /* Automatic startup with keyboard controls has no active calibration. */
    config[CALIBRATION_REQUEST] = 0;
    config[CALIBRATION_VALID] = 0;
    if (!existing)
        config[TIMING_OPTION] = 1;
    save_config();
    return 0;
}
