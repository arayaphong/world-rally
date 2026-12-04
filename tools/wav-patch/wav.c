/* Guest-side RIFF reader and single-producer/single-consumer PCM mixer.
   DOS file calls run only in the foreground. The Sound Blaster IRQ takes
   samples from committed ring entries and never waits for the filesystem. */
typedef unsigned char u8;
typedef unsigned short u16;
typedef unsigned int u32;
typedef signed short i16;

extern int solo_start(void);
extern void solo_poll(void);
extern void solo_stop(void);
extern void solo_set_volume(unsigned volume);

enum { SOURCE_RATE = 44100, CAPACITY = 262144, CHUNK = 4096, LAST_TRACK = 19 };
static struct { i16 left, right; } ring[CAPACITY];
static volatile u32 produced, consumed;
static volatile unsigned active, paused, level;
static unsigned phase, file_handle, have_file, remaining, standalone;
#define TRACK_PREFIX "C:\\wrf\\MUSIC\\TRACK"
static char path[] = TRACK_PREFIX "00.WAV";

static int dos(unsigned ax, unsigned bx, unsigned cx, const void *ptr)
{
    unsigned failed;
    __asm__ volatile("int $0x21; sbbl %1,%1"
        : "+a"(ax), "=&r"(failed), "+b"(bx), "+c"(cx), "+d"(ptr)
        : : "memory", "cc");
    return failed ? -1 : (int)(ax & 65535);
}

static void close_file(void)
{
    if (have_file) {
        dos(0x3e00, file_handle, 0, 0);
        have_file = 0;
    }
}

/* A DOS-visible diagnostic also works for fullscreen sessions. */
static void report(const char *message, unsigned bytes)
{
    int handle = dos(0x3c00, 0, 0, "C:\\WAVERROR.TXT");
    if (handle >= 0) {
        dos(0x4000, handle, bytes, message);
        dos(0x4000, handle, sizeof(path)-1, path);
        dos(0x3e00, handle, 0, 0);
    }
}

static int read_bytes(void *out, unsigned bytes)
{
    return dos(0x3f00, file_handle, bytes, out) == (int)bytes;
}

static int skip_bytes(u32 bytes)
{
    unsigned ax = 0x4201, bx = file_handle, cx = bytes >> 16, dx = bytes & 65535;
    u8 failed;
    __asm__ volatile("int $0x21; setc %0"
        : "=qm"(failed), "+a"(ax), "+b"(bx), "+c"(cx), "+d"(dx) :: "memory", "cc");
    return !failed;
}

static int read_header(unsigned track)
{
    static struct { u32 id, size, type; } riff;
    static struct { u32 id, size; } chunk;
    static struct { u16 encoding, channels; u32 rate, bytes_per_second; u16 stride, bits; } format;
    int pcm = 0;
    if (!read_bytes(&riff, sizeof(riff)) || riff.id != 0x46464952 ||
        riff.type != 0x45564157 || riff.size < 4)
        return 0;
    unsigned left = riff.size - 4;
    while (left >= sizeof(chunk) && read_bytes(&chunk, sizeof(chunk))) {
        left -= sizeof(chunk);
        if (chunk.size > left || (chunk.size & 1u) > left - chunk.size) return 0;
        unsigned skip = chunk.size + (chunk.size & 1u);
        left -= skip;
        if (chunk.id == 0x20746d66) { /* fmt */
            if (chunk.size < sizeof(format) || !read_bytes(&format, sizeof(format))) return 0;
            pcm = format.encoding == 1 && format.channels == 2 && format.rate == SOURCE_RATE &&
                  format.stride == 4 && format.bits == 16;
            skip -= sizeof(format);
        } else if (chunk.id == 0x61746164 && pcm) { /* data */
            unsigned trim = track == LAST_TRACK ? 0 : 150*588;
            if ((chunk.size & 3) || chunk.size / 4 <= trim) return 0;
            remaining = chunk.size / 4 - trim;
            return 1;
        }
        if (skip && !skip_bytes(skip)) return 0;
    }
    return 0;
}

static void fill_ring(void)
{
    while (have_file && remaining) {
        unsigned head = produced;
        unsigned free = CAPACITY - (head - consumed);
        if (free < CHUNK) return;
        unsigned slot = head & (CAPACITY-1);
        unsigned frames = CAPACITY - slot;
        if (frames > CHUNK) frames = CHUNK;
        if (frames > remaining) frames = remaining;
        if (!read_bytes(ring+slot, frames*4)) {
            remaining = 0;
            report("Error reading ", 14);
            break;
        }
        remaining -= frames;
        __asm__ volatile("" ::: "memory");
        produced = head + frames;
    }
    if (!remaining) close_file();
}

void wav_stop(void)
{
    active = 0;
    if (standalone) solo_stop();
    standalone = 0;
    close_file();
    produced = consumed = phase = remaining = 0;
    paused = 0;
}

void wav_start(unsigned track, unsigned card, unsigned rate, unsigned volume)
{
    (void)rate;
    wav_stop();
    if (track < 2 || track > LAST_TRACK) return;
    path[sizeof(TRACK_PREFIX)-1] = '0' + track/10;
    path[sizeof(TRACK_PREFIX)] = '0' + track%10;
    int handle = dos(0x3d00, 0, 0, path);
    if (handle < 0) {
        report("Cannot open ", 12);
        return;
    }
    have_file = 1;
    file_handle = handle;
    if (!read_header(track)) {
        close_file();
        report("Invalid WAV ", 12);
        return;
    }
    level = volume & 255;
    fill_ring();
    active = 1;
    if (card < 0x20 || card > 0x22) {
        /* Set the hardware gain before filling the device ring. A live fade
           must affect the samples already queued for playback as well. */
        standalone = 1;
        solo_set_volume(level);
        standalone = solo_start();
        if (!standalone) {
            wav_stop();
            report("Sound output unavailable for ", 29);
        }
    }
}

void wav_poll(void)
{
    if (!active) return;
    fill_ring();
    if (standalone) solo_poll();
}

void wav_pause(void) { paused = 1; }
void wav_resume(void) { paused = 0; }
void wav_volume(unsigned volume)
{
    level = volume & 255;
    if (standalone) solo_set_volume(level);
}

static void mix(void *buffer, unsigned count, unsigned rate, int bits16)
{
    if (!active || paused || !rate) return;
    unsigned pos = consumed, end = produced, fraction = phase;
    int gain = standalone ? 255 : level;
    for (unsigned i = 0; i < count && pos != end; ++i) {
        unsigned slot = pos & (CAPACITY-1);
        int sample = (ring[slot].left + ring[slot].right) * gain / 1024;
        if (bits16) {
            i16 *out = buffer;
            int value = out[i] + sample;
            out[i] = value < -32768 ? -32768 : value > 32767 ? 32767 : value;
        } else {
            u8 *out = buffer;
            int value = out[i] + (sample >> 8);
            out[i] = value < 0 ? 0 : value > 255 ? 255 : value;
        }
        fraction += SOURCE_RATE;
        while (fraction >= rate) {
            fraction -= rate;
            if (pos != end) ++pos;
        }
    }
    phase = fraction;
    __asm__ volatile("" ::: "memory");
    consumed = pos;
}

void wav_mix8(u8 *buffer, unsigned frames, unsigned rate)
{
    mix(buffer, frames, rate, 0);
}

void wav_mix(void *buffer, unsigned frames, unsigned card, unsigned rate)
{
    if (!standalone) mix(buffer, frames, rate, card == 0x22);
}
