/* BOINK's Sound Blaster DMA and Gravis UltraSound output. */
#include "boink_audio.h"
#include "boink_tracker.h"
#include "dos_le.h"
#include "wav_playback.h"

void wav_mix(void *buffer, unsigned frames, unsigned card, unsigned rate);

enum {
    GRAVIS_ULTRASOUND = 0x10,
    SOUND_BLASTER = 0x20,
    SOUND_BLASTER_PRO = 0x21,
    SOUND_BLASTER_16 = 0x22,
    AUDIO_OK = 0,
    AUDIO_OPEN_ERROR = 2,
    AUDIO_BAD_TUNE = 3,
    AUDIO_EFFECT_MEMORY = 4,
    AUDIO_BAD_EFFECT = 6,
    AUDIO_START_ERROR = 9,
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
    VECTOR_BASE = 8,
    GF1_VOICE = 0,
    GF1_SAMPLE = 0x100,
    GF1_DRAM_MINIMUM = 0x40000,
    GF1_SELECT_VOICE = 0x102,
    GF1_SELECT_REGISTER = 0x103,
    GF1_DATA_WORD = 0x104,
    GF1_DATA_HIGH = 0x105,
    GF1_DRAM_DATA = 0x107
};

static struct {
    unsigned rate, block_size, limit, step, effect_volume, music_volume, shift, channels;
    unsigned card, base, irq, dma, dma_selector, dma_offset, dma_half;
    unsigned saved_irq_mask, saved_cascade, previous_selector, previous_offset;
    uint8_t saved_dma_map;
    unsigned gus_frequency, gus_volume, gus_rate;
    bool owns_irq, standalone, gus_active, tracker;
    volatile unsigned effect_position;
    volatile bool effect_started, effect_playing, gus_effect_pending;
} sound;

static unsigned gus_sample_address[BOINK_TUNE_INSTRUMENTS + 1];
static unsigned gus_voice_revision[BOINK_TUNE_CHANNELS];
static uint8_t loaded_effect[MAX_EFFECT];
static union {
    uint8_t bytes[MAX_BLOCK * 2];
    uint16_t words[MAX_BLOCK];
} mixed_block;
static uint16_t tracker_block[MAX_BLOCK];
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

/* GF1's logarithmic gain curve used by the original tracker mixer at 6874Ch. */
static const uint16_t gus_gain[] = {
    0, 0x4e20, 0x98d0, 0xa1a0, 0xa6a0, 0xaba0, 0xb010, 0xb280,
    0xb4a0, 0xb700, 0xb930, 0xbb50, 0xbd90, 0xbfb0, 0xc0d0, 0xc1e0,
    0xc300, 0xc3f0, 0xc500, 0xc610, 0xc6f0, 0xc7e0, 0xc8e0, 0xc9e0,
    0xcaf0, 0xcbc0, 0xcce0, 0xcdc0, 0xceb0, 0xcfa0, 0xd040, 0xd0c0,
    0xd150, 0xd1a0, 0xd230, 0xd2c0, 0xd320, 0xd380, 0xd410, 0xd480,
    0xd4e0, 0xd550, 0xd5c0, 0xd630, 0xd6a0, 0xd720, 0xd790, 0xd810,
    0xd890, 0xd900, 0xd990, 0xd9d0, 0xda50, 0xdad0, 0xdb20, 0xdbb0,
    0xdbf0, 0xdc80, 0xdcd0, 0xdd60, 0xddb0, 0xde40, 0xde90, 0xdf30,
    0xdf80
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

static void gus_write8(uint8_t reg, uint8_t data)
{
    write_port(sound.base + GF1_SELECT_REGISTER, reg);
    write_port(sound.base + GF1_DATA_HIGH, data);
}

static void gus_write16(uint8_t reg, uint16_t data)
{
    uint16_t port = sound.base + GF1_DATA_WORD;
    write_port(sound.base + GF1_SELECT_REGISTER, reg);
    __asm__ volatile ("outw %w0, %w1" : : "a"(data), "d"(port) : "memory");
}

static void gus_dram_address(unsigned address)
{
    gus_write16(0x43, address);
    gus_write8(0x44, address >> 16);
}

static void gus_delay(void)
{
    for (unsigned i = 0; i < 7; ++i)
        (void)read_port(0x300);
}

static bool gus_probe(void)
{
    gus_write8(0x4c, 0);
    gus_delay();
    gus_delay();
    gus_write8(0x4c, 1);
    gus_dram_address(0);
    write_port(sound.base + GF1_DRAM_DATA, 0xaa);
    gus_dram_address(1);
    write_port(sound.base + GF1_DRAM_DATA, 0x55);
    gus_dram_address(0);
    bool present = read_port(sound.base + GF1_DRAM_DATA) == 0xaa;
    write_port(sound.base + GF1_DRAM_DATA, 0);
    gus_write8(0x4c, 0);
    return present;
}

static void gus_stop_voice(unsigned voice)
{
    write_port(sound.base + GF1_SELECT_VOICE, voice);
    gus_write8(0x00, 3);
    gus_delay();
    gus_write8(0x00, 3);
}

static void gus_play_effect(void)
{
    gus_stop_voice(sound.tracker ? BOINK_TUNE_CHANNELS : GF1_VOICE);
    gus_write16(0x01, sound.gus_frequency);
    gus_write16(0x02, GF1_SAMPLE >> 7);
    gus_write16(0x03, (uint16_t)(GF1_SAMPLE << 9));
    unsigned end = GF1_SAMPLE + sound.limit - 1;
    gus_write16(0x04, end >> 7);
    gus_write16(0x05, end << 9);
    gus_write16(0x09, sound.gus_volume);
    gus_write16(0x0a, GF1_SAMPLE >> 7);
    gus_write16(0x0b, (uint16_t)(GF1_SAMPLE << 9));
    gus_write8(0x00, 0);
}

static void gus_upload(const uint8_t *sample, unsigned address, unsigned length)
{
    for (unsigned i = 0; i < length; ++i) {
        gus_dram_address(address + i);
        write_port(sound.base + GF1_DRAM_DATA, sample[i]);
    }
}

static bool gus_upload_tune(void)
{
    unsigned address = GF1_SAMPLE + sound.limit;
    for (unsigned i = 1; i <= BOINK_TUNE_INSTRUMENTS; ++i) {
        struct boink_tune_sample sample = boink_tracker_sample(i);
        if (sample.length > GF1_DRAM_MINIMUM - address)
            return false;
        gus_sample_address[i] = address;
        gus_upload(sample.data, address, sample.length);
        address += sample.length;
    }
    return true;
}

static void gus_update_tune(void)
{
    for (unsigned i = 0; i < BOINK_TUNE_CHANNELS; ++i) {
        struct boink_tune_voice voice = boink_tracker_voice(i);
        struct boink_tune_sample sample = boink_tracker_sample(voice.instrument);
        if (!voice.period || !sample.length)
            continue;
        write_port(sound.base + GF1_SELECT_VOICE, i);
        gus_write16(0x01, MOD_CLOCK / voice.period / sound.gus_rate);
        gus_write16(0x09, gus_gain[voice.volume] + 0x2070);
        if (gus_voice_revision[i] == voice.revision)
            continue;
        gus_voice_revision[i] = voice.revision;

        unsigned base = gus_sample_address[voice.instrument];
        unsigned end = sample.loop_end ? sample.loop_end : sample.length;
        gus_stop_voice(i);
        if (voice.position >= end)
            continue;
        unsigned current = base + voice.position;
        unsigned loop_start = base + sample.loop_start;
        unsigned last = base + end - 1;
        gus_write16(0x0a, current >> 7);
        gus_write16(0x0b, current << 9);
        gus_write16(0x02, loop_start >> 7);
        gus_write16(0x03, loop_start << 9);
        gus_write16(0x04, last >> 7);
        gus_write16(0x05, last << 9);
        gus_write8(0, sample.loop_end ? 8 : 0);
    }
}

static void gus_stop_playback(void)
{
    unsigned voices = sound.tracker ? BOINK_TUNE_CHANNELS + 1 : 1;
    for (unsigned i = 0; i < voices; ++i)
        gus_stop_voice(i);
    sound.gus_active = false;
}

static void gus_start(unsigned volume, unsigned channels)
{
    unsigned voices = channels < 14 ? 14 : channels;
    if (voices > 32)
        voices = 32;
    static const uint8_t rates_by_voice_count[] = {
        43, 40, 37, 35, 33, 31, 30, 28, 27, 26, 25, 24, 23, 22, 21, 20, 19, 18, 18
    };
    sound.gus_rate = rates_by_voice_count[voices - 14];
    sound.gus_frequency = MOD_CLOCK / EFFECT_PERIOD / sound.gus_rate;
    sound.gus_volume = gus_gain[volume] + 0x2070;
    gus_write8(0x4c, 1);
    gus_delay();
    gus_write8(0x4c, 7);
    gus_write8(0x0e, 0xc0 | (voices - 1));
    for (unsigned i = 0; i < 32; ++i) {
        gus_stop_voice(i);
        gus_write8(0x0d, 3);
        gus_write8(0x0c, 8);
    }
    write_port(sound.base, 4);
    gus_upload(loaded_effect, GF1_SAMPLE, sound.limit);
    sound.gus_active = true;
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

static uint8_t mixer_read(uint8_t index)
{
    write_port(sound.base + 4, index);
    return read_port(sound.base + 5);
}

static int audio_error(int status, const char *message)
{
    unsigned ax = 3;
    __asm__ volatile ("int $0x10" : "+a"(ax) : : "ebx", "cc", "memory");
    dos_call(0x0900, 0, 0, message);
    return status;
}

static int missing_card(void)
{
    return audio_error(AUDIO_OPEN_ERROR, "init32_r error #2 : soundcard not found\r\n$");
}

static int open_tracker_tune(void)
{
    enum boink_tune_status status = boink_tracker_open();
    if (status == BOINK_TUNE_MISSING)
        return audio_error(AUDIO_OPEN_ERROR, "Could not open file \"..\\spl\\coffee2.mod\"\r\n$");
    if (status == BOINK_TUNE_INVALID)
        return audio_error(AUDIO_BAD_TUNE, "init32_r error #3 : tune module not found\r\n$");
    return AUDIO_OK;
}

static unsigned read_be16(const uint8_t *bytes)
{
    return ((unsigned)bytes[0] << 8) | bytes[1];
}

static bool effect_bank_fits(int file)
{
    unsigned ax = 0x4202, dx = 0, cx = 0, failed;
    __asm__ volatile ("int $0x21" : "+a"(ax), "+b"(file), "+c"(cx), "+d"(dx), "=@ccc"(failed)
                      : : "memory");
    if (failed || dos_call(0x4200, file, 0, 0) < 0)
        return false;
    const unsigned size = (dx & 0xffff) << 16 | (ax & 0xffff);
    unsigned memory[12];
    unsigned function = 0x0500;
    __asm__ volatile ("push %%es; push %%ds; pop %%es; int $0x31; pop %%es"
                      : "+a"(function), "=@ccc"(failed) : "D"(memory) : "memory");
    /* The original MOD loader reserves 0xf800 bytes beyond the bank. */
    return failed || (memory[0] >= 0xf800 && size <= memory[0] - 0xf800);
}

static int load_effect(void)
{
    uint8_t header[MOD_HEADER];
    int file = dos_call(0x3d00, 0, 0, "spl\\extra.mod");
    if (file < 0)
        return audio_error(AUDIO_OPEN_ERROR, "Could not open file \"spl\\extra.mod\"\r\n$");
    if (!effect_bank_fits(file)) {
        dos_call(0x3e00, file, 0, 0);
        return audio_error(AUDIO_EFFECT_MEMORY, "init32_r error #4 : not enough mem for sound fx\r\n$");
    }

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
    if (!loaded)
        return audio_error(AUDIO_BAD_EFFECT, "init32_r error #6 : bad sound fx module\r\n$");
    return AUDIO_OK;
}

static unsigned sample_bytes(void)
{
    return sound.card == SOUND_BLASTER_16 ? 2 : 1;
}

static void write_dma_half(unsigned half)
{
    const uint8_t *source = mixed_block.bytes;
    unsigned count = sound.block_size * sample_bytes();
    unsigned dst = sound.dma_offset + half * count;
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
    if ((sound.tracker || sound.card == SOUND_BLASTER_16) && sound.effect_started)
        fill = 128;

    if (sound.effect_playing) {
        /* The original carries the integer source position between interrupts
           and resets the fractional counter at the start of each block. */
        unsigned remaining = ((sound.limit - position) << 16) / sound.step;
        unsigned length = remaining < count ? remaining : count;
        unsigned phase = 0;
        for (; i < length; ++i) {
            mixed_block.bytes[i] = effect_loudness[loaded_effect[position]];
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
        mixed_block.bytes[i] = fill;

    if (sound.tracker) {
        for (unsigned i = 0; i < count; ++i)
            tracker_block[i] = mixed_block.bytes[i];
        boink_tracker_mix(tracker_block, count, quarter_sine);
        if (sound.card == SOUND_BLASTER_16) {
            unsigned shift = sound.channels == 2 || sound.channels == 4 || sound.channels == 8 ?
                             8 - sound.shift : sound.channels & 31;
            for (unsigned i = 0; i < count; ++i)
                mixed_block.words[i] = ((unsigned)tracker_block[i] << shift) - 0x8000u;
        } else {
            /* The original 8-bit converter replaces AX but retains the
               high half of its unrolled converter entry address in EAX.
               Shifts of more than eight bits carry it into the output. */
            unsigned accumulator = (0x65c82 - count * 5) & 0xffff0000u;
            for (unsigned i = 0; i < count; ++i) {
                accumulator = ((accumulator & 0xffff0000u) | tracker_block[i]) >> sound.shift;
                mixed_block.bytes[i] = accumulator;
            }
        }
    } else if (sound.card == SOUND_BLASTER_16) {
        /* 75CC8h scales the unsigned accumulator into signed 16-bit DMA. */
        for (unsigned i = count; i != 0; --i)
            mixed_block.words[i - 1] = ((unsigned)mixed_block.bytes[i - 1] << (8 - sound.shift)) - 0x8000u;
    }
}

__attribute__((used)) static void mix_dma_interrupt(void)
{
    (void)read_port(sound.base + (sound.card == SOUND_BLASTER_16 ? 0xf : 0xe));
    if (sound.irq >= 8)
        write_port(0xa0, 0x20);
    write_port(0x20, 0x20);
    /* The original IRQ handler enables interrupts after EOI so the
       VGA-synchronized PIT interrupt can run during each audio mix. */
    __asm__ volatile ("sti" : : : "memory");
    mix_effect();
    wav_mix(mixed_block.bytes, sound.block_size, sound.card, sound.rate);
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
    const unsigned ring = 2 * sound.block_size * sample_bytes();
    unsigned ax = 0x100, bx = (ring * 2 + 15) / 16, dx, failed;
    __asm__ volatile (".globl boink_dma_allocate_interrupt\n"
                      "boink_dma_allocate_interrupt:\n\tint $0x31"
                      : "+a"(ax), "+b"(bx), "=d"(dx), "=@ccc"(failed)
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
    static const uint8_t page_ports[] = {0x87, 0x83, 0x81, 0x82, 0, 0x8b, 0x89, 0x8a};
    bool wide_dma = sound.dma >= 5;
    unsigned channel = sound.dma & 3u;
    unsigned count = (sound.block_size * 2 * sample_bytes() >> wide_dma) - 1;
    unsigned addr = wide_dma ? 0xc0 + 4 * channel : 2 * channel;
    unsigned counter = addr + 1 + wide_dma;
    unsigned mask = wide_dma ? 0xd4 : 0x0a;
    unsigned page = physical >> 16;
    if (wide_dma)
        page &= ~1u;
    unsigned word_address = physical >> wide_dma;
    write_port(mask, 4 | channel);
    write_port(wide_dma ? 0xd8 : 0x0c, 0);
    write_port(wide_dma ? 0xd6 : 0x0b, 0x58 | channel);
    write_port(addr, word_address);
    write_port(addr, word_address >> 8);
    write_port(page_ports[sound.dma], page);
    write_port(counter, count);
    write_port(counter, count >> 8);
    write_port(mask, channel);
}

static unsigned irq_mask_port(void)
{
    return sound.irq >= 8 ? 0xa1 : 0x21;
}

void boink_audio_stop(void)
{
    if (sound.owns_irq) {
        unsigned port = irq_mask_port();
        unsigned irq_bit = 1u << (sound.irq & 7u);
        write_port(port, read_port(port) | irq_bit);
        (void)dsp_reset();
        write_port(sound.dma >= 5 ? 0xd4 : 0x0a, 4 | (sound.dma & 3u));
        (void)irq_vector(0x205, &sound.previous_selector, &sound.previous_offset);
        write_port(port, (read_port(port) & ~irq_bit) | sound.saved_irq_mask);
        if (sound.irq >= 8)
            write_port(0x21, (read_port(0x21) & ~4u) | sound.saved_cascade);
        if (sound.card == SOUND_BLASTER_16)
            mixer_write(0x81, sound.saved_dma_map);
        sound.owns_irq = false;
    }
    if (sound.dma_selector) {
        unsigned ax = 0x101, dx = sound.dma_selector;
        __asm__ volatile ("int $0x31" : "+a"(ax), "+d"(dx) : : "cc", "memory");
        sound.dma_selector = 0;
    }
    if (sound.gus_active)
        gus_stop_playback();
    wav_stop();
    sound.standalone = false;
}

int boink_audio_start(const uint8_t settings[68])
{
    const unsigned card = settings[1];
    const unsigned channels = settings[11] + (settings[8] ? 4 : 0);
    sound.music_volume = settings[10];
    if (channels == 0 || card == 0) {
        wav_start(TRACK, 0, 0, sound.music_volume);
        sound.standalone = true;
        return AUDIO_OK;
    }
    if (card != GRAVIS_ULTRASOUND && card != SOUND_BLASTER && card != SOUND_BLASTER_PRO &&
        card != SOUND_BLASTER_16)
        return missing_card();
    sound.card = card;
    sound.base = settings[2] | (unsigned)settings[3] << 8;
    sound.irq = settings[4];
    sound.dma = settings[5];
    const unsigned requested = settings[6] | (unsigned)settings[7] << 8;
    if (card == GRAVIS_ULTRASOUND) {
        if (!gus_probe())
            return missing_card();
    } else {
        if (requested < 4000 || requested > 44100 || sound.irq > 15 ||
            (sound.dma > 3 && (card != SOUND_BLASTER_16 || sound.dma < 5 || sound.dma > 7)) ||
            !dsp_reset())
            return missing_card();
    }
    if (settings[8]) {
        int tune_status = open_tracker_tune();
        if (tune_status != AUDIO_OK)
            return tune_status;
        sound.tracker = true;
    }
    if (settings[11]) {
        int effect_status = load_effect();
        if (effect_status != AUDIO_OK)
            return effect_status;
    }
    unsigned volume = sound.effect_volume * settings[12] / 100;
    if (card == GRAVIS_ULTRASOUND) {
        gus_start(volume <= 64 ? volume : 64, channels);
        if (sound.tracker) {
            if (requested < 4000 || requested > 44100 || !gus_upload_tune()) {
                gus_stop_playback();
                return audio_error(AUDIO_BAD_TUNE, "init32_r error #3 : tune module not found\r\n$");
            }
            sound.block_size = requested / BLOCKS_PER_SECOND;
            boink_tracker_start(requested, settings[9], settings[12]);
        }
        wav_start(TRACK, card, 0, sound.music_volume);
        sound.standalone = true;
        return AUDIO_OK;
    }

    const unsigned divisor = 1000000 / requested;
    sound.rate = card == SOUND_BLASTER_16 ? requested : 1000000 / divisor;
    sound.block_size = sound.rate / BLOCKS_PER_SECOND;
    sound.channels = channels;
    sound.shift = channels == 8 ? 3 : channels == 4 ? 2 : channels == 2 ? 1 : channels & 31;
    if (sound.tracker)
        boink_tracker_start(sound.rate, settings[9], settings[12]);
    /* Compute floor(floor(2^16 * MOD clock / rate) / period) on i386. */
    unsigned clock = (MOD_CLOCK / sound.rate) << 16;
    clock += ((MOD_CLOCK % sound.rate) << 16) / sound.rate;
    sound.step = clock / EFFECT_PERIOD;
    if (volume > 63)
        volume = 63;
    for (unsigned i = 0; i < 256; ++i) {
        int sample = (int8_t)i;
        unsigned distance = sample < 0 ? -sample : sample;
        int scaled = (2 * volume * quarter_sine[distance] + (1 << 16)) >> 17;
        unsigned raw = 128 + (sample < 0 ? -scaled : scaled);
        effect_loudness[i] = sound.tracker || card == SOUND_BLASTER_16 ? raw : raw >> sound.shift;
    }

    unsigned physical;
    if (!allocate_dma(&physical)) {
        wav_start(TRACK, card, sound.rate, sound.music_volume);
        wav_stop();
        return BOINK_DMA_ALLOCATION_FAILED;
    }
    for (unsigned i = 0; i < sound.block_size * sample_bytes(); ++i)
        mixed_block.bytes[i] = 0x80;
    write_dma_half(0);
    write_dma_half(1);
    if (!irq_vector(0x204, &sound.previous_selector, &sound.previous_offset))
        goto fail;
    unsigned selector, offset = (uintptr_t)boink_audio_irq;
    __asm__ volatile ("xor %0,%0; mov %%cs,%w0; mov %%ds,%1"
                      : "=&r"(selector), "=m"(audio_data_selector) : : "cc");
    if (!irq_vector(0x205, &selector, &offset))
        goto fail;
    unsigned port = irq_mask_port();
    unsigned irq_bit = 1u << (sound.irq & 7u);
    sound.saved_irq_mask = read_port(port) & irq_bit;
    sound.saved_cascade = read_port(0x21) & 4;
    sound.owns_irq = true;
    if (card != SOUND_BLASTER) {
        mixer_write(0x22, 0xff);
        mixer_write(0x04, 0xff);
        mixer_write(0x28, 0xff);
    }
    if (card == SOUND_BLASTER_PRO)
        mixer_write(0x0e, 0x11);
    if (card == SOUND_BLASTER_16) {
        sound.saved_dma_map = mixer_read(0x81);
        mixer_write(0x81, sound.dma >= 5 ? 0xe0 : 0x0b);
    }
    wav_start(TRACK, card, sound.rate, sound.music_volume);
    prepare_dma(physical);
    (void)read_port(sound.base + (card == SOUND_BLASTER_16 ? 0xf : 0xe));
    if (sound.irq >= 8)
        write_port(0x21, read_port(0x21) & ~4u);
    write_port(port, read_port(port) & ~irq_bit);
    unsigned last = sound.block_size - 1;
    if (card == SOUND_BLASTER_16) {
        if (!dsp_write(0x41) || !dsp_write(requested >> 8) || !dsp_write(requested) || !dsp_write(0xd1))
            goto fail;
    } else {
        if (!dsp_write(0x40) || !dsp_write(256 - divisor) || !dsp_write(0xd1)
            || !dsp_write(0x48) || !dsp_write(last) || !dsp_write(last >> 8))
            goto fail;
    }
    return AUDIO_OK;

fail:
    boink_audio_stop();
    return audio_error(AUDIO_START_ERROR, "init32_r error #9 : not enough mem for dma\r\n$");
}

bool boink_audio_play(void)
{
    /* The foreground synchronizes the final DSP command with the scene PIT. */
    if (!sound.owns_irq)
        return true;
    if (sound.card != SOUND_BLASTER_16)
        return dsp_write(0x1c);
    unsigned last = sound.block_size - 1;
    return dsp_write(0xb6) && dsp_write(0x10) && dsp_write(last) && dsp_write(last >> 8);
}

void boink_audio_bounce(void)
{
    if (!sound.limit)
        return;
    if (sound.gus_active) {
        /* 33BFAh queues the sample and IRQ0 programs the GF1 voice. */
        sound.gus_effect_pending = true;
        return;
    }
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

bool boink_audio_standalone(void)
{
    return sound.standalone;
}

bool boink_audio_ticks_needed(void)
{
    return sound.gus_active;
}

void boink_audio_tick(void)
{
    if (sound.tracker) {
        boink_tracker_advance(sound.block_size);
        gus_update_tune();
    }
    if (sound.gus_effect_pending) {
        sound.gus_effect_pending = false;
        gus_play_effect();
    }
}

void boink_audio_fade(void)
{
    if (!sound.standalone)
        return;
    if (sound.gus_active)
        gus_stop_playback();
    /* 32482h drops the DAC level by three per step. Each step waits for a
       retrace only if the VGA is currently outside its retrace interval. */
    for (int level = sound.music_volume; level >= 0; level -= 3) {
        while (!(read_port(0x3da) & 8))
            ;
        wav_volume(level);
    }
}
