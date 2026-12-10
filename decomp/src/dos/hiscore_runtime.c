#include "hiscore_scene.h"

#include "dos_le.h"

enum {
    FREE_MEMORY_INFO = 0x461, ARENA_LAST_DWORD = 0x495,
    ARENA_HANDLE = 0x499, MEMORY_ERROR = 0x4a1,
    NO_ARENA_MESSAGE = 0x4bc, EXIT_MESSAGES = 0x227bc,
    ARENA_FALLBACK_SIZE = 0x380000, ARENA_MINIMUM_SIZE = 0x2e3800,
};

extern void hiscore_le_close_input_driver(void);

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
    hiscore_le_close_input_driver();

    const uint32_t handle = *word(image, ARENA_HANDLE);
    uint16_t si = handle >> 16, di = handle;
    uint16_t ax = 0x0502;
    __asm__ volatile ("int $0x31" : "+a"(ax), "+S"(si), "+D"(di) : : "cc", "memory");

    const uint32_t status = *word(image, EXIT_STATUS);
    if (status) {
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
