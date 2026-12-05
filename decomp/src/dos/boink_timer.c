/* The scene advances on PIT interrupts synchronized to VGA retrace. */
#include "boink_timer.h"

#include <stdint.h>

#include "boink_audio.h"

enum {
    TIMER_VECTOR = 8,
    RETRACE = 8,
    RETRACE_MARGIN = 0xc0
};

static struct {
    uint32_t offset;
    uint16_t selector;
} __attribute__((packed)) saved_timer __attribute__((used));
static uint16_t data_selector __attribute__((used));
static uint8_t saved_mask;
static uint16_t period;
static uint16_t bios_ticks;
static volatile uint16_t scene_ticks;
static bool advance_ultrasound_music;

static uint8_t read_port(uint16_t port)
{
    uint8_t value;
    __asm__ volatile ("inb %w1,%0" : "=a"(value) : "Nd"(port));
    return value;
}

static void write_port(uint16_t port, uint8_t value)
{
    __asm__ volatile ("outb %0,%w1" : : "a"(value), "Nd"(port) : "memory");
}

static void write_count(uint16_t count)
{
    write_port(0x40, count);
    write_port(0x40, count >> 8);
}

static void wait_retrace(void)
{
    while (read_port(0x3da) & RETRACE)
        ;
    while (!(read_port(0x3da) & RETRACE))
        ;
}

static unsigned irq_disable(void)
{
    unsigned ax = 0x900;
    __asm__ volatile ("int $0x31" : "+a"(ax) : : "cc", "memory");
    return 0x900 | (ax & 1);
}

static void irq_restore(unsigned state)
{
    __asm__ volatile ("int $0x31" : "+a"(state) : : "cc", "memory");
}

static bool timer_vector(unsigned ax, unsigned *selector, uint32_t *offset)
{
    unsigned bx = TIMER_VECTOR;
    bool success;
    __asm__ volatile ("int $0x31" : "+a"(ax), "+b"(bx), "+c"(*selector),
                      "+d"(*offset), "=@ccnc"(success) : : "memory");
    return success;
}

static bool __attribute__((used, noinline)) timer_irq(void)
{
    uint8_t status = read_port(0x3da);
    period += status & RETRACE ? 1 - RETRACE : 1;
    while (!(read_port(0x3da) & RETRACE))
        ;
    write_count(period);
    ++scene_ticks;
    if (advance_ultrasound_music)
        boink_audio_tick();

    /* Preserve the slower BIOS clock when the accumulated PIT count wraps. */
    bios_ticks += period;
    if (bios_ticks < period)
        return true;
    write_port(0x20, 0x20);
    return false;
}

static void __attribute__((naked)) timer_entry(void)
{
    __asm__ volatile ("pushal\n\tpushfl\n\tpush %ds\n\tpush %es\n\t"
                      "mov %cs:data_selector,%ax\n\tmov %ax,%ds\n\tmov %ax,%es\n\t"
                      "cld\n\tcall timer_irq\n\t"
                      "pop %es\n\tpop %ds\n\ttestb %al,%al\n\tjnz 1f\n\t"
                      "popfl\n\tpopal\n\tiret\n"
                      "1:\tpopfl\n\tpopal\n\tljmp *%cs:saved_timer");
}

bool boink_timer_start(bool advance_ultrasound)
{
    unsigned selector = 0;
    uint32_t offset = 0;
    unsigned interrupts = irq_disable();
    advance_ultrasound_music = advance_ultrasound;
    if (!timer_vector(0x204, &selector, &offset)) {
        irq_restore(interrupts);
        return false;
    }
    saved_timer.offset = offset;
    saved_timer.selector = selector;
    saved_mask = read_port(0x21);
    __asm__ volatile ("mov %%ds,%w0" : "=r"(data_selector));
    __asm__ volatile ("mov %%cs,%w0" : "=r"(selector));
    offset = (uintptr_t)timer_entry;
    if (!timer_vector(0x205, &selector, &offset)) {
        irq_restore(interrupts);
        return false;
    }

    write_port(0x43, 0x30);
    wait_retrace();
    write_count(0);
    wait_retrace();
    unsigned low = read_port(0x40);
    unsigned high = read_port(0x40);
    period = 0u - (low | high << 8) - RETRACE_MARGIN;
    while (read_port(0x3da) & RETRACE)
        ;
    write_count(period);
    scene_ticks = bios_ticks = 0;
    write_port(0x21, saved_mask & ~1u);
    irq_restore(interrupts);
    return true;
}

unsigned boink_timer_wait_next(unsigned minimum_ticks)
{
    /* 10B81h waits for a new IRQ before applying SETUP's minimum. */
    const unsigned previous = scene_ticks;
    while (scene_ticks == previous)
        ;
    while (scene_ticks < minimum_ticks)
        ;
    unsigned elapsed = scene_ticks;
    scene_ticks = 0;
    return elapsed;
}

void boink_timer_stop(void)
{
    unsigned interrupts = irq_disable();
    unsigned selector = saved_timer.selector;
    uint32_t offset = saved_timer.offset;
    timer_vector(0x205, &selector, &offset);
    write_port(0x43, 0x36);
    write_count(0);
    write_port(0x21, saved_mask);
    irq_restore(interrupts);
}
