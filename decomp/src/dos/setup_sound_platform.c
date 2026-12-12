#include <stdbool.h>
#include <stdint.h>

enum {
    CFG_CARD = 1,
    CFG_PORT = 2,
    CARD = 0x4d583,
    PORT = 0x4d585,
    LEAVE_MENU = 0x42f6,
    REDRAW_PARENT = 0x42fa,
    LAST_KEY = 0x2416c,
    KEY_RELEASE = 0x80,

    NO_CARD = 0,
    ULTRASOUND = 0x10,
    SOUND_BLASTER = 0x20,
    SOUND_BLASTER_PRO = 0x21,
    SOUND_BLASTER_16 = 0x22,
    DSP_RESET = 6,
    DSP_READ = 10,
    DSP_STATUS = 14,
    DSP_READY = 0x80,
    DSP_ACK = 0xaa,
    DSP_READY_POLLS = 12000,
    DSP_ACK_POLLS = 10000,
    GF1_SELECTOR = 0x103,
    GF1_WORD = 0x104,
    GF1_HIGH = 0x105,
    GF1_DRAM = 0x107,
    GF1_ADDR_LOW = 0x43,
    GF1_ADDR_HIGH = 0x44,
    GF1_RESET = 0x4c
};

typedef uint16_t LE16 __attribute__((aligned(1), may_alias));
typedef uint32_t LE32 __attribute__((aligned(1), may_alias));

extern void setup_sound_warning_frame(void);

static inline uint8_t in8(uint16_t port)
{
    uint8_t value;
    __asm__ volatile ("inb %w1, %b0" : "=a"(value) : "d"(port) : "memory");
    return value;
}

static inline void out8(uint16_t port, uint8_t value)
{
    __asm__ volatile ("outb %b0, %w1" : : "a"(value), "d"(port) : "memory");
}

static inline void out16(uint16_t port, uint16_t value)
{
    __asm__ volatile ("outw %w0, %w1" : : "a"(value), "d"(port) : "memory");
}

static bool dsp_probe(uint16_t port)
{
    out8(port + DSP_RESET, 1);
    for (unsigned read = 0; read < 4; ++read)
        (void)in8(port + DSP_RESET);
    out8(port + DSP_RESET, 0);

    /* The reference decrements its budget before accepting a response. */
    for (unsigned left = DSP_READY_POLLS; left; --left) {
        uint8_t status = in8(port + DSP_STATUS);
        if (left > 1 && (status & DSP_READY)) {
            for (unsigned polls = DSP_ACK_POLLS; polls; --polls) {
                uint8_t response = in8(port + DSP_READ);
                if (polls > 1 && response == DSP_ACK)
                    return true;
            }
            return false;
        }
    }
    return false;
}

static void gf1_write_high(uint16_t base, uint8_t reg, uint8_t value)
{
    out8(base + GF1_SELECTOR, reg);
    out8(base + GF1_HIGH, value);
}

static void gf1_address(uint16_t base, uint16_t address)
{
    out8(base + GF1_SELECTOR, GF1_ADDR_LOW);
    out16(base + GF1_WORD, address);
    gf1_write_high(base, GF1_ADDR_HIGH, 0);
}

static bool gf1_probe(uint16_t port)
{
    gf1_write_high(port, GF1_RESET, 0);
    for (unsigned read = 0; read < 14; ++read)
        (void)in8(0x300);
    gf1_write_high(port, GF1_RESET, 1);
    gf1_address(port, 0);
    out8(port + GF1_DRAM, 0xaa);
    gf1_address(port, 1);
    out8(port + GF1_DRAM, 0x55);
    gf1_address(port, 0);
    bool present = in8(port + GF1_DRAM) == 0xaa;
    gf1_address(port, 0);
    out8(port + GF1_DRAM, 0);
    gf1_write_high(port, GF1_RESET, 0);
    return present;
}

bool setup_accept_sound(uint8_t *image)
{
    const uint8_t card = image[CFG_CARD];
    const uint16_t port = *(LE16 *)(image + CFG_PORT);
    image[CARD] = card;
    *(LE16 *)(image + PORT) = port;

    switch (card) {
    case NO_CARD:
        break;
    case ULTRASOUND:
        if (!gf1_probe(port))
            return false;
        break;
    case SOUND_BLASTER:
    case SOUND_BLASTER_PRO:
    case SOUND_BLASTER_16:
        if (!dsp_probe(port))
            return false;
        break;
    default:
        return false;
    }

    *(LE32 *)(image + LEAVE_MENU) = 1;
    *(LE32 *)(image + REDRAW_PARENT) = 1;
    return true;
}

static void wait_for_key_state(const volatile uint8_t *last_key, bool released)
{
    do {
        setup_sound_warning_frame();
    } while (((*last_key & KEY_RELEASE) != 0) != released);
}

void setup_acknowledge_sound_warning(const uint8_t *image)
{
    const volatile uint8_t *last_key = image + LAST_KEY;
    wait_for_key_state(last_key, true);
    wait_for_key_state(last_key, false);
    wait_for_key_state(last_key, true);
}
