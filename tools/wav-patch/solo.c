/* Sound Blaster Pro playback for scenes without a game-owned DMA mixer.
   Fixed hardware matches dosbox-world-rally.conf: 220h, IRQ 7, DMA 1.
   Only foreground hooks call these routines. No file I/O in an IRQ. */
typedef unsigned char u8;
typedef unsigned short u16;
typedef unsigned int u32;

extern void wav_mix8(u8 *dest, unsigned frames, unsigned rate);

enum {
    CHUNK = 1024, CHUNKS = 16, RING = CHUNK * CHUNKS,
    BASE = 0x220, TIME_CONSTANT = 211, RATE = 1000000 / (256 - TIME_CONSTANT)
};
static u16 selector;
static u32 ring_offset, next_chunk;
static u8 saved_irq, saved_stereo, saved_index, saved_dac;
static u8 requested_volume = 255;
static int owned;
static u8 scratch[CHUNK];

static inline u8 in8(u16 port)
{
    u8 value;
    __asm__ volatile ("inb %w1,%0" : "=a"(value) : "Nd"(port));
    return value;
}

static inline void out8(u16 port, u8 value)
{
    __asm__ volatile ("outb %0,%w1" :: "a"(value), "Nd"(port));
}

static int dsp(u8 command)
{
    for (unsigned i = 0; i < 32768; ++i) {
        if (!(in8(BASE + 0xc) & 128)) {
            out8(BASE + 0xc, command);
            return 1;
        }
    }
    return 0;
}

/* The DMA ring can hold 0.74 s of premixed audio. Apply the game's fades
   after the ring, on the DAC, so even its blocking fade sequence is audible.
   The SB Pro has eight logarithmic attenuation steps per channel. */
static void set_dac_volume(void)
{
    static const u8 threshold[] = {216, 146, 92, 56, 32, 17, 8};
    unsigned cut = 0;
    while (cut < sizeof(threshold) && requested_volume < threshold[cut]) ++cut;
    unsigned left = saved_dac >> 5;
    unsigned right = (saved_dac >> 1) & 7;
    left = left > cut ? left - cut : 0;
    right = right > cut ? right - cut : 0;
    out8(BASE + 4, 0x04);
    out8(BASE + 5, (left << 5) | (right << 1) | 0x11);
}

void solo_set_volume(unsigned volume)
{
    u8 before = requested_volume;
    requested_volume = volume & 255;
    if (!owned || requested_volume == before) return;
    set_dac_volume();
    if (!requested_volume) (void)dsp(0xd3);   /* minimum DAC volume is audible */
    else if (!before) (void)dsp(0xd1);
}

static int reset_dsp(void)
{
    out8(BASE + 6, 1);
    for (int i = 0; i < 8; ++i) (void)in8(BASE + 6);
    out8(BASE + 6, 0);
    for (unsigned i = 0; i < 32768; ++i) {
        if ((in8(BASE + 0xe) & 128) && in8(BASE + 0xa) == 0xaa) return 1;
    }
    return 0;
}

static void fill_chunk(unsigned chunk)
{
    for (unsigned i = 0; i < CHUNK; ++i) scratch[i] = 128;
    wav_mix8(scratch, CHUNK, RATE);
    u8 *src = scratch;
    unsigned dst = ring_offset + chunk * CHUNK;
    unsigned count = CHUNK;
    /* The DMA chip uses physical addresses. The CPU uses the DPMI DOS
       allocation's selector, independent of the extender's DS base. */
    __asm__ volatile ("push %%es; mov %w3,%%es; cld; rep movsb; pop %%es"
                      : "+S"(src), "+D"(dst), "+c"(count) : "r"(selector) : "memory", "cc");
}

void solo_stop(void)
{
    if (!selector) return;
    if (owned) {
        (void)dsp(0xd0);
        out8(0x0a, 5);
        (void)reset_dsp();
        (void)in8(BASE + 0xe);
        out8(BASE + 4, 0x04);
        out8(BASE + 5, saved_dac);
        out8(BASE + 4, 0xe);
        out8(BASE + 5, saved_stereo);
        out8(BASE + 4, saved_index);
        out8(0x21, (in8(0x21) & 0x7f) | saved_irq);
        owned = 0;
    }
    u32 ax = 0x101, dx = selector;
    __asm__ volatile ("int $0x31" : "+a"(ax), "+d"(dx) :: "cc", "memory");
    selector = 0;
}

int solo_start(void)
{
    solo_stop();
    u32 ax = 0x100, bx = RING * 2 / 16, dx;
    unsigned char carry;
    __asm__ volatile ("int $0x31; setc %0" : "=qm"(carry), "+a"(ax), "+b"(bx), "=d"(dx)
                      :: "memory", "cc");
    if (carry) return 0;
    selector = dx;
    u32 physical = (ax & 0xffff) << 4;
    /* The ISA DMA low word wraps at 64 KiB. The allocation allows a
       second placement past the boundary without increasing the ring. */
    ring_offset = 0;
    if ((physical & 65535) + RING > 65536) ring_offset = 65536 - (physical & 65535);
    physical += ring_offset;
    next_chunk = 0;
    saved_irq = in8(0x21) & 0x80;
    saved_index = in8(BASE + 4);
    out8(BASE + 4, 0x04);
    saved_dac = in8(BASE + 5);
    out8(BASE + 4, 0xe);
    saved_stereo = in8(BASE + 5);
    out8(0x21, in8(0x21) | 0x80);
    owned = 1;
    if (!reset_dsp()) goto fail;
    out8(BASE + 4, 0xe);
    out8(BASE + 5, saved_stereo & ~2); /* Mono at DSP sample rate. */
    for (unsigned i = 0; i < CHUNKS; ++i) fill_chunk(i);

    out8(0x0a, 5);
    out8(0x0c, 0);
    out8(0x0b, 0x59); /* Single-transfer, auto-init, memory -> device, channel 1 */
    out8(0x02, physical);
    out8(0x02, physical >> 8);
    out8(0x83, physical >> 16);
    out8(0x03, (RING - 1) & 255);
    out8(0x03, (RING - 1) >> 8);
    out8(0x0a, 1);
    set_dac_volume();
    if (!dsp(requested_volume ? 0xd1 : 0xd3) || !dsp(0x40) || !dsp(TIME_CONSTANT) ||
        !dsp(0x48) || !dsp((RING - 1) & 255) || !dsp((RING - 1) >> 8) ||
        !dsp(0x1c)) goto fail;
    return 1;
fail:
    solo_stop();
    return 0;
}

void solo_poll(void)
{
    if (!owned) return;
    (void)in8(BASE + 0xe);
    /* Read the current countdown twice. Retry if the low byte wrapped
       between reads, rather than deciding a writable block on a torn count. */
    unsigned remaining, last;
    do {
        out8(0x0c, 0);
        last = in8(3);
        last |= (unsigned)in8(3) << 8;
        remaining = in8(3);
        remaining |= (unsigned)in8(3) << 8;
    } while (((last - remaining) & (RING - 1)) > 8);
    unsigned playing = ((RING - 1 - remaining) & (RING - 1)) / CHUNK;
    while (next_chunk != playing) {
        fill_chunk(next_chunk);
        next_chunk = (next_chunk + 1) % CHUNKS;
    }
}
