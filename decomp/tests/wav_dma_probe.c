/* Diagnostic for the project's stand-alone Sound Blaster path under DOS.
   Snapshot the bytes the DMA controller has transferred before any refill. */
#include <stdint.h>

#include "../src/dos/dos_le.h"
#include "../src/dos/wav_playback.h"

enum { RING_SIZE = 16384, SAMPLE_COUNT = 1024 };
static struct {
    uint32_t page;
    uint32_t current_address;
    uint32_t remaining_minus_one;
    uint8_t samples[SAMPLE_COUNT];
} snapshot;

static void output_byte(unsigned short port, unsigned char value)
{
    __asm__ volatile ("outb %0,%w1" : : "a"(value), "Nd"(port));
}

static uint8_t input_byte(unsigned short port)
{
    uint8_t value;
    __asm__ volatile ("inb %w1,%0" : "=a"(value) : "Nd"(port));
    return value;
}

static unsigned dma_word(unsigned short port)
{
    output_byte(0x0c, 0); /* Reset the ISA DMA controller's low/high flip-flop. */
    unsigned low = input_byte(port);
    return low | (unsigned)input_byte(port) << 8;
}

int probe_main(void)
{
    __asm__ volatile ("push %%ds; pop %%es" : : : "memory");
    wav_start(19, 0, 0, 255);
    /* Wait for slightly more than the requested prefix. A rollover of the
       low byte during a live read can move that estimate by 256 bytes. */
    for (unsigned i = 0; i < 2000000; ++i) {
        if (dma_word(3) < RING_SIZE - SAMPLE_COUNT - 256)
            break;
    }
    output_byte(0x0a, 5); /* Mask channel 1 so the next observations are atomic. */
    snapshot.page = input_byte(0x83);
    snapshot.current_address = dma_word(2);
    snapshot.remaining_minus_one = dma_word(3);
    unsigned transferred = RING_SIZE - 1 - snapshot.remaining_minus_one;
    if (transferred < SAMPLE_COUNT || transferred >= RING_SIZE) {
        wav_stop();
        return 1;
    }
    uint16_t start = (uint16_t)(snapshot.current_address - transferred);
    const volatile uint8_t *buffer = (const volatile uint8_t *)((snapshot.page << 16) | start);
    for (unsigned i = 0; i < SAMPLE_COUNT; ++i)
        snapshot.samples[i] = buffer[i];
    output_byte(0x0a, 1);
    wav_poll();
    wav_stop();

    int file = dos_call(0x3c00, 0, 0, "DMA.BIN");
    if (file < 0)
        return 2;
    int bytes = dos_call(0x4000, (unsigned)file, sizeof(snapshot), &snapshot);
    int closed = dos_call(0x3e00, (unsigned)file, 0, 0);
    return bytes == (int)sizeof(snapshot) && closed >= 0 ? 0 : 3;
}
