/* START to RALLY shared-state writes, using the original DOS register ABI. */
#include <stddef.h>
#include <stdint.h>

struct __attribute__((packed)) start_handoff {
    uint8_t leading[11];
    volatile uint32_t destination;
    volatile uint32_t handoff_flag;
};

_Static_assert(offsetof(struct start_handoff, destination) == 0x0b, "START destination offset");
_Static_assert(offsetof(struct start_handoff, handoff_flag) == 0x0f, "START flag offset");

/* The original START handoff points EBX to offset C0h in its shared block. */
register struct start_handoff *start_state __asm__("ebx");

__attribute__((regparm(1)))
void start_handoff(uint32_t destination)
{
    start_state->handoff_flag = UINT32_C(0xfffffffe);
    start_state->destination = destination;
}
