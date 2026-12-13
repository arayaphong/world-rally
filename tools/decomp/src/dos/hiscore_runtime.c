#include "hiscore_scene.h"

#include "dos_le.h"

enum {
    FREE_MEMORY_INFO = SCENE_OFFSET(0x461, 0x45c, 0x821), ARENA_LAST_DWORD = SCENE_OFFSET(0x495, 0x490, 0x855),
    ARENA_HANDLE = SCENE_OFFSET(0x499, 0x494, 0x859), MEMORY_ERROR = SCENE_OFFSET(0x4a1, 0x49c, 0x861),
    NO_ARENA_MESSAGE = SCENE_OFFSET(0x4bc, 0x4b7, 0x87c), EXIT_MESSAGES = SCENE_OFFSET(0x227bc, 0x227b8, 0x22bbc),
    ARENA_FALLBACK_SIZE = 0x380000, ARENA_MINIMUM_SIZE = 0x2e3800,
};
enum {
    LEGACY_FILE_HANDLE = SCENE_OFFSET(0x4e8, 0x4e3, 0x8a8),
    SETUP_BUFFER = SCENE_OFFSET(0x230d9, 0x230d5, 0x23631),
    SETUP_SIZE = 0x44,
    SETUP_PATH = SCENE_OFFSET(0x2311d, 0x23119, 0x23675),
    ROOTS_BUFFER = SCENE_OFFSET(0x2312d, 0x23129, 0x23685),
    ROOTS_SIZE = 0x200,
    ROOTS_PATH = SCENE_OFFSET(0x2332d, 0x23329, 0x23885),
    EXTERNAL_INPUT_SETTINGS = SCENE_OFFSET(0x21cfc, 0x21cf8, 0x220fc),
    SOUND_SETTINGS = SCENE_OFFSET(0x3d, 0x3d, 0x3a), JOYSTICK_CALIBRATION = SCENE_OFFSET(0x21397, 0x21393, 0x21757),
};

extern const uint8_t hiscore_timer_error_message[];

int hiscore_directory(const uint8_t *path, int32_t setup_status)
{
    uint8_t drive = path[0] - 'A';
    if ((int8_t)drive > 26)
        drive -= 'a' - 'A';
    dos_call(0x0e00, 0, 0, (const void *)(uintptr_t)drive);

    /* Errors from the old audio setup skipped CHDIR after selecting the drive. */
    return setup_status < 20 && dos_call(0x3b00, 0, 0, path) >= 0;
}

static uint8_t *root_line_end(uint8_t *start, const uint8_t *limit)
{
    while (start < limit && *start && *start != '\r')
        ++start;
    return start;
}

static int invalid_roots(uint8_t *image, const uint8_t *path)
{
#if defined(WRF_BIGI_RUNTIME) || defined(WRF_START_RUNTIME)
    /* An existing file without a usable asset directory takes the early
       return path. Keep the root pointers inside the 512-byte DOS buffer. */
    uint8_t *empty = image + ROOTS_BUFFER + ROOTS_SIZE - 1;
    *empty = 0;
    *word(image, PROGRAM_ROOT) = (uintptr_t)(image + ROOTS_BUFFER);
    *word(image, ASSET_ROOT) = (uintptr_t)empty;
    (void)path;
    return 0;
#else
    hiscore_asset_error(image, path);
#endif
}

static int read_roots(uint8_t *image)
{
    const uint8_t *path = image + ROOTS_PATH;
    uint8_t *program = image + ROOTS_BUFFER;
    const int handle = dos_call(0x3d00, 0, 0, path);
    if (handle < 0)
        hiscore_asset_error(image, path);
    *word(image, LEGACY_FILE_HANDLE) = handle;
    const int count = dos_call(0x3f00, handle, ROOTS_SIZE, program);
    dos_call(0x3e00, handle, 0, 0);
    if (count < 4)
        return invalid_roots(image, path);

    uint8_t *limit = program + count;
    uint8_t *separator = root_line_end(program, limit);
    /* As in the other DOS scenes, skip two bytes at the first line break. */
    if (separator == program || limit - separator < 3 || *separator != '\r')
        return invalid_roots(image, path);
    uint8_t *assets = separator + 2;
    uint8_t *end = root_line_end(assets, limit);
    if (end == assets || end == program + ROOTS_SIZE)
        return invalid_roots(image, path);
    *separator = 0;
    *end = 0;
    *word(image, PROGRAM_ROOT) = (uintptr_t)program;
    *word(image, ASSET_ROOT) = (uintptr_t)assets;
    return 1;
}

static void read_setup_file(uint8_t *image, uint8_t *setup)
{
    const uint8_t *path = image + SETUP_PATH;
    const int writable = dos_call(0x3d02, 0, 0, path);
    if (writable < 0)
        return;
    *word(image, LEGACY_FILE_HANDLE) = writable;
    if (dos_call(0x3e00, writable, 0, 0) < 0)
        return;

    const int handle = dos_call(0x3d00, 0, 0, path);
    if (handle < 0)
        hiscore_asset_error(image, path);
    *word(image, LEGACY_FILE_HANDLE) = handle;
    /* Short files replace only the prefix of the built-in setup buffer. */
    dos_call(0x3f00, handle, SETUP_SIZE, setup);
    dos_call(0x3e00, handle, 0, 0);
}

int hiscore_read_setup(uint8_t *image)
{
    int valid_roots = read_roots(image);
    uint8_t *setup = image + SETUP_BUFFER;
    read_setup_file(image, setup);

    *word(image, INPUT_DRIVER) = 0;
    if (setup[0x13] == 1) {
        const uint8_t mask = in8(PIC_MASK);
        hiscore_grip_start(image, setup + 0x14);
        out8(PIC_MASK, mask);
    }
    if (!valid_roots || !hiscore_directory((const uint8_t *)(uintptr_t)*word(image, ASSET_ROOT),
                           (int32_t)*word(image, EXIT_STATUS)))
        return 0;

    image[MUSIC_VOLUME] = setup[0x0a];
#ifdef WRF_START_RUNTIME
    extern void start_sound_setup(uint8_t *image, const uint8_t *setup);
    start_sound_setup(image, setup);
#endif
    for (unsigned i = 0; i < 6; ++i)
        image[SOUND_SETTINGS + i] = setup[0x0d + i];

    if (*word(image, INPUT_DRIVER) == 1) {
        image[JOYSTICK_ENABLED] = 0;
        for (unsigned i = 0; i < 12; ++i)
            image[EXTERNAL_INPUT_SETTINGS + i] = setup[0x15 + i];
    } else {
        for (unsigned i = 0; i < 9; ++i)
            image[JOYSTICK_ENABLED + 2 * i] = setup[0x14 + i];
        /* The file interleaves the two joystick axes. The LE groups them. */
        for (unsigned axis = 0; axis < 2; ++axis) {
            for (unsigned i = 0; i < 3; ++i) {
                const unsigned field = 0x21 + 4 * i + 2 * axis;
                const unsigned slot = JOYSTICK_CALIBRATION + 6 * axis + 2 * i;
                image[slot] = setup[field];
                image[slot + 1] = setup[field + 1];
            }
        }
    }

    image[RETRACE_SPLIT + 0] = setup[0x3b];
    image[RETRACE_SPLIT + 1] = setup[0x3c];
    *word(image, RETRACE_SPLIT + 2) = setup[0x3d];
    image[RETRACE_SPLIT + 6] = setup[0x3e];
    *word(image, RETRACE_SPLIT + 7) = setup[0x3f];
    *word(image, RETRACE_SPLIT + 11) = setup[0x40];
    *word(image, SCENE_OFFSET(0x14520, 0x1451c, 0x148e0)) = setup[0x41];
    return 1;
}

static uint32_t registers_to_dword(uint16_t high, uint16_t low)
{
    return (uint32_t)high << 16 | low;
}

static int allocate_arena(uint32_t size, uint32_t *base, uint32_t *handle)
{
    uint16_t ax = 0x0501, bx = size >> 16, cx = size;
    uint16_t si, di;
    uint8_t allocated;
    __asm__ volatile ("int $0x31; setnc %0"
                      : "=qm"(allocated), "+a"(ax), "+b"(bx), "+c"(cx), "=S"(si), "=D"(di)
                      : : "cc", "memory");
    if (allocated) {
        *base = registers_to_dword(bx, cx);
        *handle = registers_to_dword(si, di);
    }
    return allocated;
}

static void text_mode(void)
{
    uint16_t ax = 3;
    __asm__ volatile ("int $0x10" : "+a"(ax) : : "cc", "memory");
}

static void __attribute__((noreturn)) dos_exit(uint8_t status)
{
    dos_call(0x4c00 | status, 0, 0, 0);
    __builtin_unreachable();
}

void hiscore_start_runtime(uint8_t *image)
{
    uint16_t ax = 0x0500;
    uint8_t *info = image + FREE_MEMORY_INFO;
    *word(image, MEMORY_ERROR) = 0;
    __asm__ volatile ("int $0x31" : "+a"(ax), "+D"(info) : : "cc", "memory");

    const uint32_t largest_block = *word(image, FREE_MEMORY_INFO);
    uint32_t base, handle;
    if (!allocate_arena(largest_block, &base, &handle) &&
        !allocate_arena(ARENA_FALLBACK_SIZE, &base, &handle) &&
        !allocate_arena(ARENA_MINIMUM_SIZE, &base, &handle)) {
        *word(image, MEMORY_ERROR) = 2;
        text_mode();
        dos_call(0x0900, 0, 0, image + NO_ARENA_MESSAGE);
        dos_exit(12);
    }
    *word(image, ARENA_START) = base;
    /* The LE code used the reported size even after a smaller allocation. */
    *word(image, ARENA_LAST_DWORD) = base + largest_block - 4;
    *word(image, ARENA_HANDLE) = handle;

    uint16_t selector, high, low;
    __asm__ volatile ("mov %%cs, %0" : "=r"(selector));
    ax = 0x0006;
    __asm__ volatile ("int $0x31" : "+a"(ax), "+b"(selector), "=c"(high), "=d"(low)
                      : : "cc", "memory");
    *word(image, VGA_BASE_ADJUSTMENT) = registers_to_dword(high, low);
}

void __attribute__((noreturn)) hiscore_exit_runtime(uint8_t *image)
{
    out8(PIC_MASK, 0);
    dos_call(0x0cff, 0, 0, 0);
    hiscore_grip_stop(image);

    const uint32_t handle = *word(image, ARENA_HANDLE);
    uint16_t si = handle >> 16, di = handle;
    uint16_t ax = 0x0502;
    __asm__ volatile ("int $0x31" : "+a"(ax), "+S"(si), "+D"(di) : : "cc", "memory");

    const uint32_t status = *word(image, EXIT_STATUS);
    if (status == TIMER_START_FAILED) {
        text_mode();
        dos_call(0x0900, 0, 0, image + (uintptr_t)hiscore_timer_error_message);
    } else if (status) {
        uint8_t *message = (uint8_t *)(uintptr_t)*word(image, EXIT_MESSAGES + 4 * status);
        text_mode();
        uint8_t *end = message;
        while (*end)
            ++end;
        *end = '$';
        dos_call(0x0900, 0, 0, message);
        *end = 0;
    }
    dos_exit(status);
}
