/* BIGI scene for a prepared World Rally installation, under PMODE/W. */
#include <stdbool.h>
#include <stdint.h>

#include "dos_le.h"
#include "indexed_media.h"
#include "wav_playback.h"

enum {
    WIDTH = 320, HEIGHT = 200, SCREEN = WIDTH * HEIGHT, DAC_MAX = 63,
    MAX_PAR_HEIGHT = 460, MAX_SOURCE_AXIS = 640,
    ASSET_CAPACITY = 1024 * 1024,
    VGA = 0xa0000, SHARED = VGA + SCREEN, HANDOFF = 0xcb,
    DMA_RING = 16384, SOUND_RATE = 22222, VGA_RATE = 70
};

enum raw_asset { INTRO, STREET, BACKDROP, TITLE, DANCER, RAW_COUNT };
enum par_asset {
    INTRO_FRONT, INTRO_MIDDLE, DANCE_1, DANCE_2, DANCE_3, DANCE_4,
    DANCE_5, DANCE_6, DANCE_7, LEFT_FACE, RIGHT_FACE, SMILE_1, SMILE_2, PAR_COUNT
};

struct sprite {
    unsigned height;
    struct indexed_par_row rows[MAX_PAR_HEIGHT];
};

static uint8_t asset_data[ASSET_CAPACITY];
static size_t asset_used;
static struct indexed_raw raws[RAW_COUNT];
static struct sprite sprites[PAR_COUNT];
/* The initial zoom is packed linearly during resource preparation. */
static uint8_t screen[SCREEN];
static uint16_t dma_before;
static unsigned tick_fraction;

void __attribute__((regparm(1))) vga_wait_retrace(uint16_t crtc_base);

static uint8_t in_port(uint16_t port)
{
    uint8_t value;
    __asm__ volatile ("inb %w1, %b0" : "=a"(value) : "Nd"(port));
    return value;
}

static void out_port(uint16_t port, uint8_t value)
{
    __asm__ volatile ("outb %b0, %w1" : : "a"(value), "Nd"(port) : "memory");
}

static bool enter_resource_directory(void)
{
    char path[513];
    int file = dos_call(0x3d00, 0, 0, "roots.dir");
    if (file < 0)
        return false;
    int size = dos_call(0x3f00, file, sizeof(path) - 1, path);
    dos_call(0x3e00, file, 0, 0);
    if (size < 0)
        return false;
    path[size] = 0;
    char *line = path;
    while (*line && *line != '\r')
        ++line;
    if (*line != '\r' || line[1] != '\n')
        return false;
    char *resources = line + 2;
    line = resources;
    while (*line && *line != '\r')
        ++line;
    *line = 0;
    if (resources[0] && resources[1] == ':') {
        unsigned drive = ((unsigned)resources[0] & ~0x20u) - 'A';
        dos_call(0x0e00, 0, 0, (const void *)(uintptr_t)drive);
    }
    return *resources && dos_call(0x3b00, 0, 0, resources) >= 0;
}

static bool read_asset(const char *path, size_t *size)
{
    int file = dos_call(0x3d00, 0, 0, path);
    if (file < 0)
        return false;
    size_t start = asset_used;
    bool complete = false;
    while (asset_used < sizeof(asset_data)) {
        size_t remaining = sizeof(asset_data) - asset_used;
        unsigned count = remaining < 4096 ? remaining : 4096;
        int received = dos_call(0x3f00, file, count, asset_data + asset_used);
        if (received < 0 || (unsigned)received > count)
            break;
        asset_used += (unsigned)received;
        if ((unsigned)received < count) {
            complete = true;
            break;
        }
    }
    dos_call(0x3e00, file, 0, 0);
    *size = asset_used - start;
    return complete;
}

static bool load_raw(enum raw_asset id, const char *path, unsigned width, unsigned height)
{
    const uint8_t *data = asset_data + asset_used;
    size_t size;
    return read_asset(path, &size) && indexed_raw_read(data, size, &raws[id])
        && raws[id].width == width && raws[id].height == height;
}

static bool load_sprite(enum par_asset id, const char *path)
{
    const uint8_t *data = asset_data + asset_used;
    size_t size;
    if (!read_asset(path, &size))
        return false;
    size_t offset = 0;
    struct sprite *sprite = &sprites[id];
    while (offset < size && sprite->height < MAX_PAR_HEIGHT) {
        struct indexed_par_row *row = &sprite->rows[sprite->height];
        if (!indexed_par_row_read(data, size, offset, row) || row->width > MAX_SOURCE_AXIS)
            return false;
        if (sprite->height && row->width != sprite->rows[0].width)
            return false;
        ++sprite->height;
        offset = row->next_offset;
    }
    return offset == size && sprite->height > 0;
}

static bool load_assets(void)
{
    static const char *const dance_paths[] = {
        "bigi\\asiz1.par", "bigi\\asiz2.par", "bigi\\asiz3.par", "bigi\\asiz4.par",
        "bigi\\asiz5.par", "bigi\\asiz6.par", "bigi\\asiz7.par"
    };
    if (!load_sprite(INTRO_FRONT, "bigi\\introp1.par")
            || !load_sprite(INTRO_MIDDLE, "bigi\\introp2.par")
            || !load_raw(INTRO, "bigi\\introp3.raw", 320, 460)
            || !load_raw(STREET, "bigi\\introbck.raw", 640, 200)
            || !load_raw(BACKDROP, "bigi\\bi_bg1.raw", 320, 200)
            || !load_raw(TITLE, "bigi\\title.raw", 300, 112))
        return false;
    for (unsigned i = 0; i < sizeof(dance_paths) / sizeof(*dance_paths); ++i) {
        if (!load_sprite(DANCE_1 + i, dance_paths[i]))
            return false;
    }
    return load_raw(DANCER, "bigi\\asiz9.raw", 260, 420)
        && load_sprite(LEFT_FACE, "bigi\\koshf.par")
        && load_sprite(RIGHT_FACE, "bigi\\matf.par")
        && load_sprite(SMILE_1, "bigi\\smilsz1.par")
        && load_sprite(SMILE_2, "bigi\\smilsz2.par");
}

static void copy_pixels(uint8_t *destination, const uint8_t *source, unsigned bytes)
{
    unsigned count = bytes / 4;
    __asm__ volatile ("rep movsl" : "+D"(destination), "+S"(source), "+c"(count) : : "memory");
}

static void clear_pixels(uint8_t *destination, unsigned bytes)
{
    unsigned count = bytes / 4;
    __asm__ volatile ("rep stosl" : "+D"(destination), "+c"(count) : "a"(0) : "memory");
}

static void palette(const uint8_t *rgb, unsigned level)
{
    unsigned darkness = DAC_MAX - level;
    out_port(0x3c8, 0);
    for (unsigned i = 0; i < INDEXED_PALETTE_BYTES; ++i) {
        unsigned component = rgb ? rgb[i] >> 2 : 0;
        out_port(0x3c9, component > darkness ? component - darkness : 0);
    }
}

/* Convert the original alternating copy/skip runs to source coordinates.
   The ratio is accumulated in 16.16 fixed point, starting at half a step. */
static void scale_axis(unsigned source, unsigned target, uint16_t *map)
{
    if (target > source) {
        for (unsigned i = 0; i < target; ++i)
            map[i] = (i * source) / target;
        return;
    }
    if (source == target || source / 2 == target) {
        unsigned stride = source == target ? 1 : 2;
        for (unsigned i = 0; i < target; ++i)
            map[i] = i * stride;
        return;
    }
    unsigned step = (source << 16) / target - 0x10000;
    bool shallow = target > source / 2;
    if (shallow)
        step = (UINT32_MAX - step + 1) / step + 1;
    unsigned fraction = step / 2;
    unsigned count = 0;
    for (unsigned from = 0; from < source && count < target;) {
        unsigned run = fraction >> 16;
        fraction = (fraction & 0xffff) + step;
        if (!run)
            continue;
        if (shallow) {
            for (unsigned i = 0; i < run && from < source && count < target; ++i)
                map[count++] = from++;
            ++from;
        } else {
            from += run;
            if (from < source)
                map[count++] = from++;
        }
    }
    /* Scaling can round down one sample at the end of the source. */
    unsigned sample = count ? map[count - 1] : source / 2;
    while (count < target)
        map[count++] = sample;
}

static void prepare_zoom(void)
{
    const struct indexed_raw *image = &raws[DANCER];
    uint16_t columns[MAX_SOURCE_AXIS], rows[MAX_SOURCE_AXIS];
    for (unsigned divisor = 64; divisor <= 96; divisor += 32) {
        unsigned width = image->width * 64 / divisor;
        unsigned height = image->height * 64 / divisor;
        int y = 100 - (int)(height / 2) + (int)(height / 8);
        unsigned crop = y < 0 ? -y : 0;
        scale_axis(image->width, width, columns);
        scale_axis(image->height, height, rows);
        /* The original zoom preparation publishes the first 640 packed bytes
           at A000:0140 while the DAC is dark. */
        for (unsigned i = 0; i < WIDTH * 2; ++i) {
            unsigned row = rows[i / width] + crop;
            screen[i] = image->pixels[row * image->width + columns[i % width]];
        }
        copy_pixels((uint8_t *)(VGA + WIDTH), screen, WIDTH * 2);
        vga_wait_retrace(0x3d4);
    }
    vga_wait_retrace(0x3d4);
}

static void background(enum raw_asset id, unsigned left, unsigned top)
{
    const struct indexed_raw *raw = &raws[id];
    const uint8_t *row = raw->pixels + top * raw->width + left;
    for (unsigned y = 0; y < HEIGHT; ++y, row += raw->width)
        copy_pixels(screen + y * WIDTH, row, WIDTH);
}

static void sprite(enum par_asset id, int x, int y)
{
    const struct sprite *image = &sprites[id];
    unsigned first = y < 0 ? -y : 0;
    for (unsigned row = first; row < image->height && (int)row + y < HEIGHT; ++row)
        indexed_par_row_overlay(&image->rows[row], screen + ((int)row + y) * WIDTH, WIDTH, x);
}

static void zoom(enum raw_asset id, int x, int y, unsigned width, unsigned height)
{
    const struct indexed_raw *raw = &raws[id];
    uint16_t columns[MAX_SOURCE_AXIS], rows[MAX_SOURCE_AXIS];
    scale_axis(raw->width, width, columns);
    scale_axis(raw->height, height, rows);
    unsigned first_x = x < 0 ? -x : 0;
    unsigned first_y = y < 0 ? -y : 0;
    for (unsigned row = first_y; row < height && (int)row + y < HEIGHT; ++row) {
        const uint8_t *line = raw->pixels + rows[row] * raw->width;
        uint8_t *dest = screen + ((int)row + y) * WIDTH;
        for (unsigned column = first_x; column < width && (int)column + x < WIDTH; ++column) {
            uint8_t pixel = line[columns[column]];
            if (pixel)
                dest[(int)column + x] = pixel;
        }
    }
}

static unsigned smaller(unsigned a, unsigned b)
{
    return a < b ? a : b;
}

static unsigned edge_fade(unsigned tick, unsigned duration)
{
    return smaller(DAC_MAX, smaller(tick, duration - tick));
}

static void present(const uint8_t *rgb, unsigned level)
{
    wav_poll();
    vga_wait_retrace(0x3d4);
    palette(rgb, level);
    copy_pixels((uint8_t *)VGA, screen, SCREEN);
}

static bool pressed(void)
{
    return (in_port(0x60) & 0x80) == 0;
}

static uint16_t dma_count(void)
{
    out_port(0x0c, 0);
    unsigned low = in_port(3);
    return low | (unsigned)in_port(3) << 8;
}

static uint16_t dma_position(void)
{
    uint16_t first = dma_count();
    for (unsigned attempt = 0; attempt < 8; ++attempt) {
        uint16_t second = dma_count();
        if (((first - second) & (DMA_RING - 1)) <= 8)
            return second;
        first = second;
    }
    return first;
}

static unsigned elapsed_ticks(void)
{
    /* One draw is shorter than a full DMA revolution. The playback clock
       lets a slow guest advance through the scene without replaying old poses. */
    uint16_t now = dma_position();
    unsigned samples = (dma_before - now) & (DMA_RING - 1);
    dma_before = now;
    if (!samples)
        return 1;
    tick_fraction += samples * VGA_RATE;
    unsigned ticks = tick_fraction / SOUND_RATE;
    tick_fraction %= SOUND_RATE;
    return ticks ? ticks : 1;
}

static bool play_opening(void)
{
    /* One animation tick is a VGA retrace. Advance in 16.16 coordinates so
       each of the three opening layers retains its own scroll rate. */
    enum { INTRO_TICKS = 63 + 405 + 63 };
    for (unsigned tick = 0; tick < INTRO_TICKS; tick += elapsed_ticks()) {
        if (pressed())
            return false;
        unsigned top = (tick * 0x60c0 + 0xffff) >> 16;
        background(INTRO, 0, top);
        sprite(INTRO_MIDDLE, 0, (int)(0x50000 - tick * 0x7060) >> 16);
        sprite(INTRO_FRONT, 0, (int)(0xa0000 - tick * 0x8000) >> 16);
        unsigned level = smaller(DAC_MAX, smaller(tick + 9, INTRO_TICKS - tick));
        present(raws[INTRO].palette, level);
    }

    return true;
}

static bool play_street(void)
{
    enum { ARRIVAL = 470, ZOOM_IN = 78, ZOOM_OUT = 143, TICKS = ARRIVAL + ZOOM_IN + ZOOM_OUT };
    static const unsigned pose_ticks[] = { 274, 10, 9, 8, 7, 6, 6 };
    for (unsigned tick = 0; tick < TICKS; tick += elapsed_ticks()) {
        if (pressed())
            return false;
        unsigned left = 80 + smaller(tick * 3 / 5, 240);
        background(STREET, left, 0);
        if (tick < ARRIVAL) {
            unsigned pose = 0, pose_time = tick;
            while (pose < DANCE_7 - DANCE_1 && pose_time >= pose_ticks[pose])
                pose_time -= pose_ticks[pose++];
            int x = 77 + (int)smaller(tick / 2, 100);
            sprite(DANCE_1 + pose, x, 0);
        } else {
            unsigned f = tick - ARRIVAL;
            unsigned scale = f < ZOOM_IN ? 96 - smaller(f * 32 / 8, 32)
                                         : 64 + (f - ZOOM_IN) * 14;
            unsigned w = raws[DANCER].width * 64 / scale;
            unsigned h = raws[DANCER].height * 64 / scale;
            zoom(DANCER, (WIDTH - (int)w) / 2, 100 - (int)(h / 2) + (int)(h / 8), w, h);
        }
        present(raws[STREET].palette, 33 + smaller(tick, 30));
    }
    return true;
}

static bool play_faces(void)
{
    enum { FACES = 236, SMILES = 233, TICKS = FACES + SMILES };
    for (unsigned tick = 0; tick < TICKS; tick += elapsed_ticks()) {
        if (pressed())
            return false;
        background(STREET, 320, 0);
        sprite(LEFT_FACE, -175 + (int)smaller(tick * 4, 185), 0);
        sprite(RIGHT_FACE, 320 - (int)smaller(tick * 4, 162), 0);
        if (tick >= FACES) {
            unsigned t = tick - FACES;
            int x = -360 + (int)smaller(t * 5, 360);
            int y = 360 - (int)smaller(t * 6, 400);
            sprite(t < 52 || (t - 52) / 9 % 2 == 0 ? SMILE_1 : SMILE_2, x, y);
        }
        present(raws[STREET].palette, DAC_MAX);
    }
    return true;
}

static bool play_title(void)
{
    enum { TICKS = 355 };
    for (unsigned tick = 0; tick < TICKS; tick += elapsed_ticks()) {
        if (pressed())
            return false;
        background(BACKDROP, 0, 0);
        unsigned scale = smaller(1 + tick / 2, 128);
        unsigned w = raws[TITLE].width * scale / 64;
        unsigned h = raws[TITLE].height * scale / 64;
        if (w && h)
            zoom(TITLE, (WIDTH - (int)w) / 2, 60 - (int)(h / 2), w, h);
        present(raws[TITLE].palette, edge_fade(tick, TICKS));
    }
    return true;
}

int bigi_main(void)
{
    __asm__ volatile ("push %%ds; pop %%es" : : : "memory");
    int config = dos_call(0x3d00, 0, 0, "setup\\setup.cfg");
    if (config < 0)
        return 1;
    dos_call(0x3e00, config, 0, 0);
    if (!enter_resource_directory() || !load_assets())
        return 2;

    unsigned mode = 0x0f00;
    __asm__ volatile ("int $0x10" : "+a"(mode) : : "ebx", "cc", "memory");
    if ((uint8_t)mode != 0x13)
        return 7;
    palette(0, 0);
    clear_pixels((uint8_t *)VGA, SCREEN);
    prepare_zoom();

    wav_start(19, 0, 0, 255);
    dma_before = dma_position();
    bool finished = play_opening() && play_street() && play_faces() && play_title();
    clear_pixels((uint8_t *)VGA, SCREEN);
    palette(0, 0);
    wav_poll();
    for (unsigned frame = 18; frame; --frame) {
        wav_volume((frame - 1) * 255 / 18);
        vga_wait_retrace(0x3d4);
    }
    wav_stop();

    volatile uint8_t *shared = (volatile uint8_t *)SHARED;
    shared[HANDOFF] = !finished;
    shared[HANDOFF + 1] = 0;
    shared[HANDOFF + 2] = 0;
    shared[HANDOFF + 3] = 0;
    dos_call(0x0cff, 0, 0, 0);
    return 0;
}
