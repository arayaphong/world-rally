/* BOINK's 8-bit Sound Blaster mixer. The music and effect are game files. */
#include "boink_audio.h"
#include "dos_le.h"
#include "wav_playback.h"

void wav_mix8(uint8_t *buffer, unsigned frames, unsigned rate);

enum {
    SOUND_BLASTER = 0x20,
    SOUND_BLASTER_PRO = 0x21,
    TRACK = 15,
    BLOCKS_PER_SECOND = 70,
    MAX_BLOCK = 640,
    EFFECT_MOD_SLOT = 7,
    MOD_HEADER = 1084,
    MOD_INSTRUMENTS = 20,
    MOD_INSTRUMENT_BYTES = 30,
    MOD_PATTERN_TABLE = 952,
    MOD_PATTERN_BYTES = 1024,
    MAX_EFFECT = 65535,
    EFFECT_PERIOD = 0x1ac,
    MOD_CLOCK = 0x372c00,
    VECTOR_BASE = 8
};

static struct {
    unsigned rate, block_size, limit, step, effect_volume, shift;
    unsigned base, irq, dma, dma_selector, dma_offset, dma_half;
    unsigned saved_irq_mask, previous_selector, previous_offset;
    bool owns_irq, standalone;
    volatile unsigned effect_position;
    volatile bool effect_started, effect_playing;
} sound;

static uint8_t loaded_effect[MAX_EFFECT];
static uint8_t mixed_block[MAX_BLOCK];
static uint8_t effect_loudness[256];
static uint16_t audio_data_selector __attribute__((used));

/* round(2^17 * sin(pi * index / 256)). Multiplication and rounding reproduce
   all 65 rows of the original gain curve using one 129-element quadrant. */
static const uint32_t quarter_sine[] = {
    0, 1608, 3217, 4824, 6431, 8037, 9642, 11246, 12847,
    14447, 16045, 17640, 19232, 20822, 22408, 23991, 25571, 27147,
    28718, 30285, 31848, 33406, 34959, 36506, 38048, 39585, 41115,
    42639, 44157, 45668, 47172, 48669, 50159, 51641, 53116, 54582,
    56041, 57490, 58931, 60364, 61787, 63201, 64605, 66000, 67384,
    68759, 70123, 71477, 72820, 74152, 75472, 76782, 78079, 79366,
    80640, 81902, 83151, 84388, 85613, 86824, 88023, 89208, 90379,
    91538, 92682, 93812, 94929, 96030, 97118, 98191, 99249, 100292,
    101320, 102333, 103330, 104312, 105278, 106228, 107162, 108081, 108982,
    109868, 110737, 111589, 112424, 113243, 114044, 114828, 115595, 116345,
    117077, 117791, 118488, 119166, 119827, 120470, 121095, 121701, 122289,
    122859, 123410, 123943, 124457, 124952, 125428, 125886, 126324, 126744,
    127144, 127525, 127887, 128230, 128553, 128858, 129142, 129408, 129653,
    129880, 130086, 130273, 130441, 130589, 130717, 130825, 130914, 130983,
    131033, 131062, 131072,
};

static unsigned read_port(uint16_t port)
{
    uint8_t value;
    __asm__ volatile ("inb %w1, %b0" : "=a"(value) : "Nd"(port));
    return value;
}

static void write_port(uint16_t port, uint8_t value)
{
    __asm__ volatile ("outb %b0, %w1" : : "a"(value), "Nd"(port) : "memory");
}

static bool dsp_write(uint8_t value)
{
    for (unsigned i = 0; i < 12000; ++i) {
        if (!(read_port(sound.base + 0xc) & 0x80)) {
            write_port(sound.base + 0xc, value);
            return true;
        }
    }
    return false;
}

static bool dsp_reset(void)
{
    write_port(sound.base + 6, 1);
    for (unsigned i = 0; i < 4; ++i)
        (void)read_port(sound.base + 6);
    write_port(sound.base + 6, 0);
    for (unsigned i = 0; i < 12000; ++i) {
        if ((read_port(sound.base + 0xe) & 0x80) && read_port(sound.base + 0xa) == 0xaa)
            return true;
    }
    return false;
}

static void mixer_write(uint8_t index, uint8_t value)
{
    write_port(sound.base + 4, index);
    write_port(sound.base + 5, value);
}

static unsigned read_be16(const uint8_t *bytes)
{
    return ((unsigned)bytes[0] << 8) | bytes[1];
}

static bool load_effect(void)
{
    uint8_t header[MOD_HEADER];
    int file = dos_call(0x3d00, 0, 0, "spl\\extra.mod");
    if (file < 0)
        return false;

    bool loaded = false;
    if (dos_call(0x3f00, file, sizeof(header), header) == sizeof(header)
        && header[1080] == 'M' && header[1081] == '.'
        && header[1082] == 'K' && header[1083] == '.') {
        unsigned max_pattern = 0;
        for (unsigned i = 0; i < 128; ++i) {
            if (header[MOD_PATTERN_TABLE + i] > max_pattern)
                max_pattern = header[MOD_PATTERN_TABLE + i];
        }
        unsigned offset = sizeof(header) + (max_pattern + 1) * MOD_PATTERN_BYTES;
        for (unsigned slot = 1; slot < EFFECT_MOD_SLOT; ++slot)
            offset += 2 * read_be16(&header[MOD_INSTRUMENTS + (slot - 1) * MOD_INSTRUMENT_BYTES + 22]);
        const uint8_t *instrument = &header[MOD_INSTRUMENTS + (EFFECT_MOD_SLOT - 1) * MOD_INSTRUMENT_BYTES];
        unsigned size = 2 * read_be16(instrument + 22);
        unsigned loop_length = 2 * read_be16(instrument + 28);
        if (size && size <= MAX_EFFECT && loop_length <= 2 && instrument[25] <= 64
            && dos_call(0x4200, file, offset >> 16, (void *)(uintptr_t)(offset & 0xffff)) >= 0
            && dos_call(0x3f00, file, size, loaded_effect) == (int)size) {
            sound.limit = size;
            sound.effect_volume = instrument[25];
            loaded = true;
        }
    }
    dos_call(0x3e00, file, 0, 0);
    return loaded;
}

static void write_dma_half(unsigned half)
{
    const uint8_t *source = mixed_block;
    unsigned dst = sound.dma_offset + half * sound.block_size;
    unsigned count = sound.block_size;
    __asm__ volatile ("push %%es; mov %w3,%%es; cld; rep movsb; pop %%es"
                      : "+S"(source), "+D"(dst), "+c"(count)
                      : "r"(sound.dma_selector) : "memory", "cc");
}

static void mix_effect(void)
{
    const unsigned count = sound.block_size;
    unsigned position = sound.effect_position;
    unsigned i = 0;
    uint8_t fill = sound.effect_started ? 128 >> sound.shift : 0;

    if (sound.effect_playing) {
        /* The original carries the integer source position between interrupts
           and resets the fractional counter at the start of each block. */
        unsigned remaining = ((sound.limit - position) << 16) / sound.step;
        unsigned length = remaining < count ? remaining : count;
        unsigned phase = 0;
        for (; i < length; ++i) {
            mixed_block[i] = effect_loudness[loaded_effect[position]];
            phase += sound.step;
            position += phase >> 16;
            phase &= 0xffff;
        }
        sound.effect_position = position;
        if (length < count) {
            sound.effect_playing = false;
            /* The original holds its last source value for this partial block. */
            if (position < sound.limit && position >= (sound.step >> 16))
                fill = effect_loudness[loaded_effect[position - (sound.step >> 16)]];
        }
    }
    for (; i < count; ++i)
        mixed_block[i] = fill;
}

__attribute__((used)) static void mix_dma_interrupt(void)
{
    (void)read_port(sound.base + 0xe);
    write_port(0x20, 0x20);
    mix_effect();
    wav_mix8(mixed_block, sound.block_size, sound.rate);
    write_dma_half(sound.dma_half);
    sound.dma_half ^= 1;
}

__attribute__((naked, noinline)) static void boink_audio_irq(void)
{
    __asm__ volatile ("pushal; push %ds; push %es;"
                      "mov %cs:audio_data_selector,%ax; mov %ax,%ds; mov %ax,%es; cld;"
                      "call mix_dma_interrupt; pop %es; pop %ds; popal;"
                      ".globl boink_audio_iret; boink_audio_iret: iret");
}

static bool irq_vector(unsigned function, unsigned *selector, unsigned *offset)
{
    const unsigned vector = VECTOR_BASE + sound.irq;
    unsigned failed;
    __asm__ volatile ("int $0x31"
                      : "+a"(function), "+c"(*selector), "+d"(*offset), "=@ccc"(failed)
                      : "b"(vector) : "memory");
    return !failed;
}

static bool allocate_dma(unsigned *physical)
{
    const unsigned ring = 2 * sound.block_size;
    unsigned ax = 0x100, bx = (ring * 2 + 15) / 16, dx, failed;
    __asm__ volatile ("int $0x31" : "+a"(ax), "+b"(bx), "=d"(dx), "=@ccc"(failed)
                      : : "memory");
    if (failed)
        return false;
    sound.dma_selector = (uint16_t)dx;
    unsigned start = (uint16_t)ax << 4;
    if ((start & 0xffff) + ring > 0x10000)
        sound.dma_offset = 0x10000 - (start & 0xffff);
    *physical = start + sound.dma_offset;
    return true;
}

static void prepare_dma(unsigned physical)
{
    static const uint8_t page_ports[] = {0x87, 0x83, 0x81, 0x82};
    const unsigned count = sound.block_size * 2 - 1;
    const unsigned addr = sound.dma * 2;
    write_port(0x0a, 4 | sound.dma);
    write_port(0x0c, 0);
    write_port(0x0b, 0x58 | sound.dma);
    write_port(addr, physical);
    write_port(addr, physical >> 8);
    write_port(page_ports[sound.dma], physical >> 16);
    write_port(addr + 1, count);
    write_port(addr + 1, count >> 8);
    write_port(0x0a, sound.dma);
}

void boink_audio_stop(void)
{
    if (sound.owns_irq) {
        write_port(0x21, read_port(0x21) | (1u << sound.irq));
        (void)dsp_reset();
        write_port(0x0a, 4 | sound.dma);
        (void)irq_vector(0x205, &sound.previous_selector, &sound.previous_offset);
        write_port(0x21, (read_port(0x21) & ~(1u << sound.irq)) | sound.saved_irq_mask);
        sound.owns_irq = false;
    }
    if (sound.dma_selector) {
        unsigned ax = 0x101, dx = sound.dma_selector;
        __asm__ volatile ("int $0x31" : "+a"(ax), "+d"(dx) : : "cc", "memory");
        sound.dma_selector = 0;
    }
    wav_stop();
    sound.standalone = false;
}

bool boink_audio_start(const uint8_t settings[68])
{
    const unsigned card = settings[1];
    const unsigned channels = settings[11] + (settings[8] ? 4 : 0);
    if (card == 0 || channels == 0) {
        wav_start(TRACK, 0, 0, settings[10]);
        sound.standalone = true;
        return true;
    }
    if ((card != SOUND_BLASTER && card != SOUND_BLASTER_PRO) || settings[4] >= 8 || settings[5] > 3
        || settings[8] || (channels != 2 && channels != 4 && channels != 8))
        return false;
    sound.base = settings[2] | (unsigned)settings[3] << 8;
    sound.irq = settings[4];
    sound.dma = settings[5];
    const unsigned requested = settings[6] | (unsigned)settings[7] << 8;
    if (requested < 4000 || requested > 44100 || !load_effect())
        return false;

    const unsigned divisor = 1000000 / requested;
    sound.rate = 1000000 / divisor;
    sound.block_size = sound.rate / BLOCKS_PER_SECOND;
    sound.shift = channels == 8 ? 3 : channels == 4 ? 2 : 1;
    /* Compute floor(floor(2^16 * MOD clock / rate) / period) on i386. */
    unsigned clock = (MOD_CLOCK / sound.rate) << 16;
    clock += ((MOD_CLOCK % sound.rate) << 16) / sound.rate;
    sound.step = clock / EFFECT_PERIOD;
    unsigned volume = sound.effect_volume * settings[12] / 100;
    if (volume > 63)
        volume = 63;
    for (unsigned i = 0; i < 256; ++i) {
        int sample = (int8_t)i;
        unsigned distance = sample < 0 ? -sample : sample;
        int scaled = (2 * volume * quarter_sine[distance] + (1 << 16)) >> 17;
        effect_loudness[i] = (128 + (sample < 0 ? -scaled : scaled)) >> sound.shift;
    }

    unsigned physical;
    if (!dsp_reset() || !allocate_dma(&physical))
        return false;
    for (unsigned i = 0; i < sound.block_size; ++i)
        mixed_block[i] = 0x80;
    write_dma_half(0);
    write_dma_half(1);
    if (!irq_vector(0x204, &sound.previous_selector, &sound.previous_offset))
        goto fail;
    unsigned selector, offset = (uintptr_t)boink_audio_irq;
    __asm__ volatile ("xor %0,%0; mov %%cs,%w0; mov %%ds,%1"
                      : "=&r"(selector), "=m"(audio_data_selector) : : "cc");
    if (!irq_vector(0x205, &selector, &offset))
        goto fail;
    sound.saved_irq_mask = read_port(0x21) & (1u << sound.irq);
    sound.owns_irq = true;
    if (card == SOUND_BLASTER_PRO) {
        mixer_write(0x22, 0xff);
        mixer_write(0x04, 0xff);
        mixer_write(0x28, 0xff);
        mixer_write(0x0e, 0x11);
    }
    wav_start(TRACK, card, sound.rate, settings[10]);
    prepare_dma(physical);
    (void)read_port(sound.base + 0xe);
    write_port(0x21, read_port(0x21) & ~(1u << sound.irq));
    unsigned last = sound.block_size - 1;
    if (!dsp_write(0x40) || !dsp_write(256 - divisor) || !dsp_write(0xd1)
        || !dsp_write(0x48) || !dsp_write(last) || !dsp_write(last >> 8))
        goto fail;
    return true;

fail:
    boink_audio_stop();
    return false;
}

bool boink_audio_play(void)
{
    /* The foreground synchronizes the final DSP command with the scene PIT. */
    return !sound.owns_irq || dsp_write(0x1c);
}

void boink_audio_bounce(void)
{
    if (!sound.owns_irq)
        return;
    unsigned flags;
    __asm__ volatile ("pushf; pop %0; cli" : "=r"(flags) : : "cc", "memory");
    sound.effect_position = 0;
    sound.effect_started = true;
    sound.effect_playing = true;
    __asm__ volatile ("push %0; popf" : : "r"(flags) : "cc", "memory");
}

void boink_audio_poll(void)
{
    if (sound.owns_irq || sound.standalone)
        wav_poll();
}
