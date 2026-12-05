/* CX and EDX carry the byte count and buffer from SETUP's original caller. */
#include <stdint.h>

enum { DOS_WRITE = 0x4000, HANDLE_OFFSET = 0x10110 };

void setup_write_config(void)
{
    unsigned service = DOS_WRITE;
    /* This operand receives the original LE fixup to the open DOS handle. */
    const volatile uint32_t *handle = (const volatile uint32_t *)HANDLE_OFFSET;
    __asm__ volatile ("pushl %%ebx\n\t"
                      "movl %1, %%ebx\n\t"
                      "int $0x21\n\t"
                      "popl %%ebx"
                      : "+a"(service) : "m"(*handle) : "cc", "memory");
}
