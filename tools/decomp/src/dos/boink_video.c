/* BOINK's scrolling track caption, car bounce and dust animation in VGA mode 13h. */
#include "boink_video.h"
#include "boink_audio.h"
#include "dos_le.h"
#include "../../../../src/shared/indexed_media.h"

/* BIOS calls can leave ES unrelated to the flat PMODE/W data selector. */
#if defined(__i386__)
#define USE_FLAT_ES "push %%es\n\tpush %%ds\n\tpop %%es\n\t"
#define RESTORE_ES "\n\tpop %%es"
#else
#define USE_FLAT_ES ""
#define RESTORE_ES ""
#endif

enum {
    SCREEN_WIDTH = 320,
    SCREEN_HEIGHT = 200,
    FRAME_BYTES = SCREEN_WIDTH * SCREEN_HEIGHT,
    RAW_OVERHEAD = 32 + INDEXED_PALETTE_BYTES,
    CAR_WIDTH = 90,
    CAR_HEIGHT = 70,
    DUST_SIZE = 20,
    DUST_FRAMES = 4,
    CAR_FINISH = 400,
    TRACK_Y = 160,
    CAPTION_Y = 40,
    CAPTION_WIDTH = 16,
    CAPTION_HEIGHT = 16,
    CAPTION_BYTES = CAPTION_WIDTH * CAPTION_HEIGHT,
    CAPTION_MIN_X = 8,
    CAPTION_MAX_CHARS = 14,
    CAPTION_ROW_RUNS = CAPTION_WIDTH / 2,
    FONT_GLYPHS = 43,
    FONT_BYTES = 13748
};

static const struct circuit_art {
    const char *background;
    const char *place;
} circuits[4][4] = {
    {{"go\\intengl.raw", "scotland"}, {"go\\intbraz.raw", "rio"},
     {"go\\intfran.raw", "france"}, {"go\\intny.raw", "new york"}},
    {{"go\\inttoky.raw", "tokyo"}, {"go\\intutah.raw", "utah"},
     {"go\\intengl.raw", "scotland"}, {"go\\inthawa.raw", "hawaii"}},
    {{"go\\intutah.raw", "utah"}, {"go\\intkyot.raw", "kyoto"},
     {"go\\inthawa.raw", "hawaii"}, {"go\\intital.raw", "italy"}},
    {{"go\\intfran.raw", "france"}, {"go\\intkyot.raw", "kyoto"},
     {"go\\intny.raw", "new york"}, {"go\\inthima.raw", "himalayas"}}
};

static uint8_t background_bytes[RAW_OVERHEAD + FRAME_BYTES];
static uint8_t car_bytes[3][RAW_OVERHEAD + CAR_WIDTH * CAR_HEIGHT];
static uint8_t dust_bytes[DUST_FRAMES][RAW_OVERHEAD + DUST_SIZE * DUST_SIZE];
static uint8_t font[FONT_BYTES];
static struct caption_character {
    uint8_t pixels[CAPTION_BYTES];
    struct caption_run {
        uint8_t offset;
        uint8_t length;
    } runs[CAPTION_HEIGHT * CAPTION_ROW_RUNS];
    unsigned run_count;
} caption[CAPTION_MAX_CHARS];
static unsigned caption_count;

static struct indexed_raw background;
static struct indexed_raw cars[3];
static struct indexed_raw dust[DUST_FRAMES];
static struct sprite_profile {
    struct sprite_row {
        uint8_t count;
        struct sprite_run {
            uint8_t start;
            uint8_t end;
        } spans[(CAR_WIDTH + 1) / 2];
    } rows[CAR_HEIGHT];
} car_profiles[3], dust_profiles[DUST_FRAMES];
static uint8_t frame[FRAME_BYTES];
static const char *loading_asset;

static struct {
    int car_x;
    int car_y;
    int dust_x;
    int old_dust_x;
    unsigned dust_tick;
    int caption_x;
    int32_t bounce_peak;
    int32_t bounce_position;
} motion;

static int read_asset(const char *path, uint8_t *data, unsigned size)
{
    loading_asset = path;
    int handle = dos_call(0x3d00, 0, 0, path);
    if (handle < 0)
        return -1;
    unsigned offset = 0;
    int result = 0;
    while (offset < size) {
        unsigned count = size - offset < 4096 ? size - offset : 4096;
        result = dos_call(0x3f00, (unsigned)handle, count, data + offset);
        if (result > 0)
            offset += result;
        if (result != (int)count)
            break;
    }
    dos_call(0x3e00, (unsigned)handle, 0, 0);
    return result < 0 ? result : (int)offset;
}

static bool read_image(const char *path, uint8_t *data, unsigned width, unsigned height,
                       struct indexed_raw *image)
{
    unsigned size = RAW_OVERHEAD + width * height;
    int received = read_asset(path, data, size);
    if (received < RAW_OVERHEAD)
        return false;
    /* The original renders a fixed-size image after a short DOS read. The
       backing storage starts cleared, so keep missing pixels at index 0. */
    for (unsigned i = (unsigned)received; i < size; ++i)
        data[i] = 0;
    return indexed_raw_read(data, size, image)
        && image->width == width && image->height == height;
}

static unsigned read_le32(const uint8_t *bytes)
{
    return bytes[0] | (unsigned)bytes[1] << 8 | (unsigned)bytes[2] << 16
        | (unsigned)bytes[3] << 24;
}

static unsigned caption_glyph(char letter)
{
    if (letter >= '0' && letter <= '9')
        return (unsigned)(letter - '0');
    if (letter >= 'a' && letter <= 'z')
        return (unsigned)(letter - 'a' + 10);
    return letter == '.' ? 37 : 36;
}

/* FON16X16.COD stores a 43-entry table, literal pixels and row-copy commands.
   Read the supported commands as runs of pixels and gaps in a 16×16 cell. */
static bool decode_glyph(unsigned index, uint8_t *output)
{
    enum { TABLE_BYTES = FONT_GLYPHS * 8, FONT_BODY_BYTES = FONT_BYTES - TABLE_BYTES };
    const uint8_t *entry = font + index * 8;
    unsigned pixels = read_le32(entry);
    unsigned commands = read_le32(entry + 4);
    unsigned x = 0;
    unsigned y = 0;
    if (pixels > commands || commands >= FONT_BODY_BYTES)
        return false;
    const uint8_t *body = font + TABLE_BYTES;
    unsigned pixel_end = commands;
    while (commands < FONT_BODY_BYTES) {
        unsigned opcode = body[commands++];
        if (opcode == 0xc3)
            return y == CAPTION_HEIGHT && x == 0 && pixels == pixel_end;
        if (y >= CAPTION_HEIGHT)
            return false;
        switch (opcode) {
        case 0x47: /* Skip one transparent pixel. */
            ++x;
            break;
        case 0x83: /* Skip a run of transparent pixels. */
            if (FONT_BODY_BYTES - commands < 2 || body[commands++] != 0xc7)
                return false;
            x += body[commands++];
            break;
        case 0xa4:
        case 0xa5: {
            unsigned count = opcode == 0xa4 ? 1 : 4;
            if (x > CAPTION_WIDTH || count > CAPTION_WIDTH - x || count > pixel_end - pixels)
                return false;
            for (unsigned i = 0; i < count; ++i)
                output[y * CAPTION_WIDTH + x++] = body[pixels++];
            break;
        }
        case 0x03: /* End of a row, padded to the full glyph width. */
            if (x != CAPTION_WIDTH || commands == FONT_BODY_BYTES || body[commands++] != 0xfa)
                return false;
            x = 0;
            ++y;
            break;
        default:
            return false;
        }
        if (x > CAPTION_WIDTH)
            return false;
    }
    return false;
}

static bool load_caption(unsigned cup, unsigned circuit)
{
    const char *place = circuits[cup][circuit].place;
    char text[CAPTION_MAX_CHARS] = { (char)('1' + cup), '.', (char)('1' + circuit), ' ' };
    caption_count = 4;
    while (*place) {
        if (caption_count == sizeof(text))
            return false;
        text[caption_count++] = *place++;
    }
    if (read_asset("data\\fon16x16.cod", font, sizeof(font)) != sizeof(font))
        return false;
    for (unsigned ch = 0; ch < caption_count; ++ch) {
        struct caption_character *glyph = &caption[ch];
        for (unsigned pixel = 0; pixel < CAPTION_BYTES; ++pixel)
            glyph->pixels[pixel] = 0;
        if (!decode_glyph(caption_glyph(text[ch]), glyph->pixels))
            return false;
        glyph->run_count = 0;
        for (unsigned row = 0; row < CAPTION_BYTES; row += CAPTION_WIDTH) {
            unsigned pixel = row;
            while (pixel < row + CAPTION_WIDTH) {
                if (glyph->pixels[pixel] == 0) {
                    ++pixel;
                    continue;
                }
                unsigned start = pixel;
                do {
                    ++pixel;
                } while (pixel < row + CAPTION_WIDTH && glyph->pixels[pixel]);
                glyph->runs[glyph->run_count++] = (struct caption_run){start, pixel - start};
            }
        }
    }
    return true;
}

static void index_sprite(const struct indexed_raw *image, struct sprite_profile *profile)
{
    for (unsigned y = 0; y < image->height; ++y) {
        const uint8_t *row = image->pixels + y * image->width;
        struct sprite_row *index = &profile->rows[y];
        index->count = 0;
        for (unsigned x = 0; x < image->width;) {
            if (!row[x]) {
                ++x;
                continue;
            }
            unsigned start = x;
            do {
                ++x;
            } while (x < image->width && row[x]);
            index->spans[index->count++] = (struct sprite_run){start, x};
        }
    }
}

bool boink_video_load(uint32_t circuit)
{
    unsigned track = ~circuit & 0xff;
    unsigned cup = (~circuit >> 8) & 0xff;
    static const char *const car_files[] = { "go\\intcar.raw", "go\\intcar2.raw", "go\\intcar3.raw" };
    static const char *const dust_files[] = {
        "go\\intsmk.raw", "go\\intsmk2.raw", "go\\intsmk3.raw", "go\\intsmk4.raw"
    };

    loading_asset = "go\\-----------";
    if (cup >= 4 || track >= 4 || !load_caption(cup, track)
            || !read_image(circuits[cup][track].background, background_bytes,
                           SCREEN_WIDTH, SCREEN_HEIGHT, &background))
        return false;
    for (unsigned i = 0; i < 3; ++i) {
        if (!read_image(car_files[i], car_bytes[i], CAR_WIDTH, CAR_HEIGHT, &cars[i]))
            return false;
        index_sprite(&cars[i], &car_profiles[i]);
    }
    for (unsigned i = 0; i < DUST_FRAMES; ++i) {
        if (!read_image(dust_files[i], dust_bytes[i], DUST_SIZE, DUST_SIZE, &dust[i]))
            return false;
        index_sprite(&dust[i], &dust_profiles[i]);
    }
    return true;
}

const char *boink_video_error_asset(void)
{
    return loading_asset;
}

static void write_port(uint16_t port, uint8_t value)
{
    __asm__ volatile ("outb %b0, %w1" : : "a"(value), "Nd"(port));
}

static void copy_words(uint8_t *destination, const uint8_t *source, unsigned words)
{
    __asm__ volatile (USE_FLAT_ES "rep movsl" RESTORE_ES
                      : "+D"(destination), "+S"(source), "+c"(words) : : "memory");
}

static inline __attribute__((always_inline)) void copy_bytes(uint8_t *destination,
                                                             const uint8_t *source,
                                                             unsigned bytes)
{
    __asm__ volatile (USE_FLAT_ES "rep movsb" RESTORE_ES
                      : "+D"(destination), "+S"(source), "+c"(bytes) : : "memory");
}

static uint8_t palette_component(unsigned i)
{
    const uint8_t *palette = i >= 192 * 3 && i < 224 * 3 ? background.palette : cars[0].palette;
    return palette[i] >> 2;
}

static void write_palette(void)
{
    write_port(0x3c8, 0);
    for (unsigned i = 0; i < INDEXED_PALETTE_BYTES; ++i)
        write_port(0x3c9, palette_component(i));
}

void boink_video_clear(void)
{
    uintptr_t vga = 0xa0000;
    unsigned count = FRAME_BYTES / 4;
    __asm__ volatile (USE_FLAT_ES "rep stosl" RESTORE_ES
                      : "+D"(vga), "+c"(count) : "a"(0) : "memory");
    write_port(0x3c8, 0);
    for (unsigned i = 0; i < INDEXED_PALETTE_BYTES; ++i)
        write_port(0x3c9, 0);
}

static void begin_motion(void)
{
    copy_words(frame, background.pixels, FRAME_BYTES / 4);

    motion.car_x = -100;
    motion.car_y = 100;
    motion.old_dust_x = -1;
    motion.dust_tick = DUST_FRAMES * 4;
    motion.caption_x = SCREEN_WIDTH;
    motion.bounce_peak = 0x90000;
    motion.bounce_position = -motion.bounce_peak;
}

void boink_video_begin(void)
{
    write_palette();
    begin_motion();
}

__attribute__((noinline)) static void present_frame(void)
{
    const uint8_t *source = frame;
    uintptr_t vga = 0xa0000;
    unsigned count = FRAME_BYTES / 4;
    __asm__ volatile (USE_FLAT_ES "rep movsl\n\t"
                      ".globl boink_video_presented\n"
                      "boink_video_presented:" RESTORE_ES
                      : "+D"(vga), "+S"(source), "+c"(count) : : "memory");
}

static void restore_rectangle(int x, int y, unsigned width, unsigned height)
{
    /* Each original row copy starts at this linear offset even off the left/right edge. */
    int offset = y * SCREEN_WIDTH + x;
    for (unsigned row = 0; row < height; ++row, offset += SCREEN_WIDTH)
        copy_words(frame + offset, background.pixels + offset, width / 4);
}

static void draw_sprite(const struct indexed_raw *image, const struct sprite_profile *profile,
                        int center_x, int center_y)
{
    int width = (int)image->width;
    int height = (int)image->height;
    int x = center_x - width / 2;
    int y = center_y - height / 2;
    if (x >= SCREEN_WIDTH - 1 || x + width <= 0 || y >= SCREEN_HEIGHT || y + height <= 0)
        return;

    int start_x = x < 0 ? -x : 0;
    int end_x = x + width > SCREEN_WIDTH ? SCREEN_WIDTH - x : width;
    int start_y = y < 0 ? -y : 0;
    int end_y = y + height > SCREEN_HEIGHT ? SCREEN_HEIGHT - y : height;
    for (int row = start_y; row < end_y; ++row) {
        const uint8_t *pixels = image->pixels + row * width;
        uint8_t *scanline = frame + (y + row) * SCREEN_WIDTH;
        const struct sprite_row *index = &profile->rows[row];
        for (unsigned i = 0; i < index->count; ++i) {
            int first = index->spans[i].start;
            int end = index->spans[i].end;
            if (first >= end_x)
                break;
            if (end <= start_x)
                continue;
            if (first < start_x)
                first = start_x;
            if (end > end_x)
                end = end_x;
            copy_bytes(scanline + (x + first), pixels + first, end - first);
        }
    }
}

static void draw_caption(unsigned ticks, bool visible)
{
    if (visible)
        restore_rectangle(0, CAPTION_Y, SCREEN_WIDTH, CAPTION_HEIGHT);
    for (unsigned ch = 0; visible && ch < caption_count; ++ch) {
        unsigned x = (unsigned)motion.caption_x + ch * CAPTION_WIDTH;
        if (x >= SCREEN_WIDTH)
            break;
        const struct caption_character *glyph = &caption[ch];
        for (unsigned i = 0; i < glyph->run_count; ++i) {
            unsigned offset = glyph->runs[i].offset;
            unsigned left = x + offset % CAPTION_WIDTH;
            if (left >= SCREEN_WIDTH)
                continue;
            unsigned width = glyph->runs[i].length;
            if (width > SCREEN_WIDTH - left)
                width = SCREEN_WIDTH - left;
            unsigned row = CAPTION_Y + offset / CAPTION_WIDTH;
            uint8_t *to = frame + row * SCREEN_WIDTH + left;
            const uint8_t *from = glyph->pixels + offset;
            copy_bytes(to, from, width);
        }
    }
    int next_caption_x = motion.caption_x - (int)ticks * 4;
    motion.caption_x = next_caption_x > CAPTION_MIN_X ? next_caption_x : CAPTION_MIN_X;
}

static int bounce_height(int32_t coordinate)
{
    return (int)(((int64_t)coordinate * coordinate) >> 32);
}

static void advance_motion(unsigned ticks)
{
    /* The reference actor wrapper, move loop and bounce update (33B64h/33B90h). */
    for (unsigned tick = 0; tick < ticks; ++tick) {
        int speed = (500 - motion.car_x) / 48;
        motion.car_x += speed < 4 ? speed : 4;
    }
    motion.bounce_position = (int32_t)((uint32_t)motion.bounce_position + ticks * 0x88b8u);
    if (motion.bounce_position >= motion.bounce_peak) {
        motion.bounce_peak -= motion.bounce_peak / 8;
        motion.bounce_position = -motion.bounce_peak;
        motion.dust_x = motion.car_x + 10;
        motion.dust_tick = 0;
        if (motion.bounce_peak >= 0x50000)
            boink_audio_bounce();
    }
    motion.car_y = TRACK_Y - bounce_height(motion.bounce_peak) + bounce_height(motion.bounce_position);
}

static bool draw_next_frame(unsigned ticks)
{
    /* BOINK's original blit, actor erasure and exit test (4DBB4h/33983h/4DDAC). */
    int old_car_x = motion.car_x, old_car_y = motion.car_y;
    advance_motion(ticks);
    bool finished = motion.car_x >= CAR_FINISH;
    if (!finished)
        restore_rectangle(old_car_x - CAR_WIDTH / 2, old_car_y - CAR_HEIGHT / 2,
                          CAR_WIDTH & ~3u, CAR_HEIGHT);
    if (!finished && motion.old_dust_x != -1)
        restore_rectangle(motion.old_dust_x - DUST_SIZE / 2, TRACK_Y - DUST_SIZE / 2,
                          DUST_SIZE, DUST_SIZE);
    draw_caption(ticks, !finished);

    unsigned car = 1;
    if (motion.bounce_position < 0 && -motion.bounce_position >= motion.bounce_peak / 5)
        car = 0;
    else if (motion.bounce_position >= 0 && motion.bounce_position >= motion.bounce_peak / 6)
        car = 2;
    if (!finished)
        draw_sprite(&cars[car], &car_profiles[car], motion.car_x, motion.car_y);
    motion.old_dust_x = -1;
    if (motion.dust_tick < DUST_FRAMES * 4) {
        unsigned age = motion.dust_tick / 4;
        if (!finished)
            draw_sprite(&dust[age], &dust_profiles[age], motion.dust_x, TRACK_Y);
        motion.old_dust_x = motion.dust_x;
        motion.dust_tick += ticks;
    }
    return finished;
}

bool boink_video_step(unsigned ticks)
{
    present_frame();
    return draw_next_frame(ticks);
}
