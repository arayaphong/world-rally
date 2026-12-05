/* The original scene wrapper supplies flat DOS selectors and saves ESI, EDI and ECX. */
#include <stdint.h>

enum {
    CAR_COUNT = 8,
    CAR_RECORD_BYTES = 24,
    CONTROL_BYTES = 27,
    SHARED_BYTES = CAR_COUNT * CAR_RECORD_BYTES + CONTROL_BYTES
};

register const uint8_t *source __asm__("esi");
register uint8_t *destination __asm__("edi");

void copy_scene_state(void)
{
    unsigned count = SHARED_BYTES;
    /* Preserve the original instruction count and arithmetic flags at the copy. */
    __asm__ volatile ("shll $0, %%ecx\n\t"
                      "addl $0, %%ecx\n\t"
                      "rep movsb"
                      : "+S"(source), "+D"(destination), "+c"(count) : : "cc", "memory");
}
