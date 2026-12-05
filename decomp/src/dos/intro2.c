/* DOS LE entry for the pre-race selection pages. */
#include <stdbool.h>
#include <stdint.h>

#include "dos_le.h"
#include "indexed_media.h"
#include "wav_playback.h"

enum {
    WIDTH = 320, HEIGHT = 200, PIXELS = WIDTH * HEIGHT,
    VGA = 0xa0000, STATE = VGA + PIXELS, CAR_BYTES = 24,
    DRIVER_COUNT = 8, CUP_COUNT = 4, NAME_LENGTH = 3,
    PLAYER_NAME = 0xc0, CUP_LENGTH = 0xc3, CIRCUIT = 0xc7, RESULT = 0xcb, MARKER = 0xd3,
    BG = 252, PANEL = 253, INK = 254, ACCENT = 255, FADE_STEPS = 8
};

enum asset_id {
    CUP_BACK, DRIVER_BACK, MAP,
    CUP_FIRST, CUP_LAST = CUP_FIRST + CUP_COUNT - 1,
    DRIVER_FIRST, DRIVER_LAST = DRIVER_FIRST + DRIVER_COUNT - 1,
    FLAG_FIRST, FLAG_LAST = FLAG_FIRST + CUP_COUNT - 1, ASSET_COUNT
};
enum page { CUP, DRIVER, NAME };

static const char *const paths[ASSET_COUNT] = {
    "go\\cupbck.raw", "go\\drvbck.raw", "go\\map.raw",
    "go\\cup1.raw", "go\\cup2.raw", "go\\cup3.raw", "go\\cup4.raw",
    "go\\deweydel.raw", "go\\koshiro.raw", "go\\hamada.raw", "go\\ambroise.raw",
    "go\\mathias.raw", "go\\chuckie.raw", "go\\rosemary.raw", "go\\banner.raw",
    "go\\flag1a.raw", "go\\flag2a.raw", "go\\flag3a.raw", "go\\flag4a.raw"
};

static const char initials[] = "abcdefghijklmnopqrstuvwxyz 0123456789-.!?";
static const unsigned cup_lengths[CUP_COUNT] = {1, 2, 3, 3};

struct selection {
    enum page page;
    unsigned cup;
    unsigned driver;
    unsigned slot;
    unsigned letters[NAME_LENGTH];
    bool pro_unlocked;
};

static uint8_t media[256 * 1024];
static struct indexed_raw images[ASSET_COUNT];
static uint8_t screen[PIXELS], palette[INDEXED_PALETTE_BYTES];

/* Five-column, seven-row glyphs for the new controls and initials. */
static const uint8_t letters[26][5] = {
    {0x7e,0x09,0x09,0x09,0x7e}, {0x7f,0x49,0x49,0x49,0x36},
    {0x3e,0x41,0x41,0x41,0x22}, {0x7f,0x41,0x41,0x22,0x1c},
    {0x7f,0x49,0x49,0x49,0x41}, {0x7f,0x09,0x09,0x09,0x01},
    {0x3e,0x41,0x49,0x49,0x7a}, {0x7f,0x08,0x08,0x08,0x7f},
    {0x41,0x41,0x7f,0x41,0x41}, {0x20,0x40,0x41,0x3f,0x01},
    {0x7f,0x08,0x14,0x22,0x41}, {0x7f,0x40,0x40,0x40,0x40},
    {0x7f,0x02,0x0c,0x02,0x7f}, {0x7f,0x04,0x08,0x10,0x7f},
    {0x3e,0x41,0x41,0x41,0x3e}, {0x7f,0x09,0x09,0x09,0x06},
    {0x3e,0x41,0x51,0x21,0x5e}, {0x7f,0x09,0x19,0x29,0x46},
    {0x26,0x49,0x49,0x49,0x32}, {0x01,0x01,0x7f,0x01,0x01},
    {0x3f,0x40,0x40,0x40,0x3f}, {0x1f,0x20,0x40,0x20,0x1f},
    {0x3f,0x40,0x38,0x40,0x3f}, {0x63,0x14,0x08,0x14,0x63},
    {0x03,0x04,0x78,0x04,0x03}, {0x61,0x51,0x49,0x45,0x43}
};
static const uint8_t numbers[10][5] = {
    {0x3e,0x51,0x49,0x45,0x3e}, {0,0x42,0x7f,0x40,0},
    {0x62,0x51,0x49,0x49,0x46}, {0x22,0x41,0x49,0x49,0x36},
    {0x18,0x14,0x12,0x7f,0x10}, {0x2f,0x49,0x49,0x49,0x31},
    {0x3e,0x49,0x49,0x49,0x32}, {0x01,0x71,0x09,0x05,0x03},
    {0x36,0x49,0x49,0x49,0x36}, {0x26,0x49,0x49,0x49,0x3e}
};

void __attribute__((regparm(1))) vga_wait_retrace(uint16_t crtc_base);

static uint8_t in8(uint16_t port)
{
    uint8_t byte;
    __asm__ volatile ("inb %w1,%b0" : "=a"(byte) : "Nd"(port));
    return byte;
}

static void out8(uint16_t port, uint8_t byte)
{
    __asm__ volatile ("outb %b0,%w1" : : "a"(byte), "Nd"(port) : "memory");
}

static int read_file(const char *path, uint8_t *buffer, unsigned capacity)
{
    int file = dos_call(0x3d00, 0, 0, path);
    if (file < 0)
        return -1;
    unsigned total = 0;
    int got = 0;
    while (total < capacity) {
        unsigned count = capacity - total;
        if (count > 4096)
            count = 4096;
        got = dos_call(0x3f00, file, count, buffer + total);
        if (got <= 0)
            break;
        total += (unsigned)got;
    }
    dos_call(0x3e00, file, 0, 0);
    return got < 0 ? -1 : (int)total;
}

static bool enter_resources(void)
{
    uint8_t roots[513];
    int size = read_file("roots.dir", roots, sizeof(roots) - 1);
    int start = 0;
    while (start < size && roots[start] != '\r')
        ++start;
    if (start + 2 >= size || roots[start + 1] != '\n')
        return false;
    start += 2;
    int end = start;
    while (end < size && roots[end] != '\r' && roots[end] != '\n')
        ++end;
    if (end == start)
        return false;
    roots[end] = 0;
    if (roots[start + 1] == ':')
        dos_call(0x0e00, 0, 0, (const void *)(uintptr_t)((roots[start] & ~0x20u) - 'A'));
    return dos_call(0x3b00, 0, 0, roots + start) >= 0;
}

static bool read_assets(void)
{
    unsigned used = 0;
    for (unsigned i = 0; i < ASSET_COUNT; ++i) {
        int bytes = read_file(paths[i], media + used, sizeof(media) - used);
        struct indexed_raw *image = &images[i];
        if (bytes <= 0 || !indexed_raw_read(media + used, bytes, image) ||
            image->width > WIDTH || image->height > HEIGHT)
            return false;
        used += (unsigned)bytes;
    }
    return true;
}

static void use_palette(const uint8_t *rgb)
{
    static const uint8_t interface_colors[] = { 12,20,34, 27,41,60, 244,247,252, 254,171,54 };
    for (unsigned i = 0; i < BG * 3; ++i)
        palette[i] = rgb[i] >> 2;
    for (unsigned i = 0; i < sizeof(interface_colors); ++i)
        palette[BG * 3 + i] = interface_colors[i] >> 2;
}

static void write_palette(unsigned level)
{
    out8(0x3c8, 0);
    for (unsigned i = 0; i < sizeof(palette); ++i)
        out8(0x3c9, palette[i] * level / FADE_STEPS);
}

static unsigned closest_color(const uint8_t *rgb)
{
    unsigned result = 0, best = UINT32_MAX;
    for (unsigned i = 0; i < BG; ++i) {
        int r = (rgb[0] >> 2) - palette[i * 3];
        int g = (rgb[1] >> 2) - palette[i * 3 + 1];
        int b = (rgb[2] >> 2) - palette[i * 3 + 2];
        unsigned distance = r * r + g * g + b * b;
        if (distance < best) {
            result = i;
            best = distance;
            if (!distance)
                break;
        }
    }
    return result;
}

static void draw_image(enum asset_id id, unsigned x, unsigned y, unsigned stride, bool transparent)
{
    const struct indexed_raw *image = &images[id];
    uint16_t translated[256] = {0};
    for (unsigned row = 0; row < image->height && y + row / stride < HEIGHT; row += stride) {
        for (unsigned col = 0; col < image->width && x + col / stride < WIDTH; col += stride) {
            uint8_t pixel = image->pixels[row * image->width + col];
            if (transparent && pixel == 0)
                continue;
            if (!translated[pixel])
                translated[pixel] = closest_color(image->palette + pixel * 3) + 1;
            screen[(y + row / stride) * WIDTH + x + col / stride] = translated[pixel] - 1;
        }
    }
}

static void rect(unsigned x, unsigned y, unsigned width, unsigned height, uint8_t color)
{
    for (unsigned row = y; row < y + height; ++row) {
        for (unsigned col = x; col < x + width; ++col)
            screen[row * WIDTH + col] = color;
    }
}

static const uint8_t *glyph(char c)
{
    static const uint8_t space[5] = {0};
    static const uint8_t dash[5] = {8,8,8,8,8};
    static const uint8_t dot[5] = {0,0,0x60,0,0};
    static const uint8_t bang[5] = {0,0,0x5f,0,0};
    static const uint8_t question[5] = {2,1,0x51,9,6};
    if (c >= 'a' && c <= 'z')
        c -= 'a' - 'A';
    if (c >= 'A' && c <= 'Z')
        return letters[c - 'A'];
    if (c >= '0' && c <= '9')
        return numbers[c - '0'];
    switch (c) {
        case '-': return dash;
        case '.': return dot;
        case '!': return bang;
        case '?': return question;
        default: return space;
    }
}

static void print_text(const char *text, unsigned x, unsigned y, unsigned scale, uint8_t color)
{
    for (; *text; ++text, x += 6 * scale) {
        const uint8_t *shape = glyph(*text);
        for (unsigned col = 0; col < 5; ++col) {
            for (unsigned row = 0; row < 7; ++row) {
                if (shape[col] & (1u << row))
                    rect(x + col * scale, y + row * scale, scale, scale, color);
            }
        }
    }
}

static void show(const struct selection *choice)
{
    static const char *const headings[] = {"CHOOSE CUP", "CHOOSE DRIVER", "YOUR INITIALS"};
    bool cup_page = choice->page == CUP;
    enum asset_id portrait = DRIVER_FIRST + choice->driver;
    enum asset_id trophy = CUP_FIRST + choice->cup;
    use_palette(images[cup_page ? trophy : portrait].palette);
    rect(0, 0, WIDTH, HEIGHT, BG);
    print_text(headings[choice->page], 20, 14, 2, INK);
    rect(20, 33, 280, 2, ACCENT);

    if (cup_page) {
        rect(16, 44, 288, 126, PANEL);
        draw_image(CUP_BACK, 19, 47, 1, false);
        draw_image(MAP, 27, 58, 2, false);
        draw_image(trophy, 205, 50, 1, false);
        draw_image(FLAG_FIRST + choice->cup, 263, 143, 1, false);
        if (choice->cup == 3 && !choice->pro_unlocked)
            print_text("LOCKED", 205, 147, 1, ACCENT);
    } else {
        rect(180, 42, 124, 134, PANEL);
        draw_image(DRIVER_BACK, 187, 48, 1, false);
        draw_image(portrait, 242 - images[portrait].width / 2, 42, 1, true);
        char driver_number[] = "DRIVER 1";
        driver_number[7] = '1' + choice->driver;
        print_text(driver_number, 22, 58, 2, INK);

        if (choice->page == NAME) {
            for (unsigned i = 0; i < NAME_LENGTH; ++i) {
                unsigned x = 23 + 46 * i;
                uint8_t color = i == choice->slot ? ACCENT : INK;
                char label[] = {i <= choice->slot ? initials[choice->letters[i]] : '-', 0};
                rect(x, 99, 38, 47, PANEL);
                print_text(label, x + 9, 106, 3, color);
                rect(x, 143, 38, 3, color);
            }
        }
    }
    print_text("LEFT RIGHT   ENTER CONFIRM   ESC BACK", 20, 185, 1, INK);
    vga_wait_retrace(0x3d4);
    write_palette(FADE_STEPS);
    uint8_t *dst = (uint8_t *)VGA;
    const uint8_t *src = screen;
    unsigned count = PIXELS / 4;
    __asm__ volatile ("rep movsl" : "+D"(dst), "+S"(src), "+c"(count) : : "memory");
}

static unsigned next_choice(unsigned current, unsigned count, bool right)
{
    return (current + (right ? 1 : count - 1)) % count;
}

static bool select_race(struct selection *choice)
{
    bool held[128] = {false};
    show(choice);
    for (;;) {
        wav_poll();
        vga_wait_retrace(0x3d4);
        while (in8(0x64) & 1) {
            unsigned scan = in8(0x60);
            if (scan == 0xe0 || scan == 0xe1)
                continue;
            unsigned key = scan & 0x7f;
            bool was_held = held[key];
            held[key] = !(scan & 0x80);
            if (!held[key] || was_held)
                continue;

            if (key == 1)
                return false;
            if (key == 0x4b || key == 0x4d) {
                bool right = key == 0x4d;
                if (choice->page == CUP)
                    choice->cup = next_choice(choice->cup, CUP_COUNT, right);
                else if (choice->page == DRIVER)
                    choice->driver = next_choice(choice->driver, DRIVER_COUNT, right);
                else
                    choice->letters[choice->slot] = next_choice(choice->letters[choice->slot],
                                                                sizeof(initials) - 1, right);
                show(choice);
            } else if (key == 0x1c || key == 0x39) {
                if (choice->page == CUP && choice->cup == 3 && !choice->pro_unlocked)
                    continue;
                if (choice->page < NAME) {
                    ++choice->page;
                } else if (++choice->slot == NAME_LENGTH) {
                    show(choice);
                    return true;
                }
                show(choice);
            }
        }
    }
}

static void state_dword(unsigned offset, uint32_t value)
{
    volatile uint8_t *state = (volatile uint8_t *)STATE;
    for (unsigned i = 0; i < 4; ++i)
        state[offset + i] = value >> (i * 8);
}

static void return_selection(const struct selection *choice, bool complete)
{
    if (choice->page != CUP) {
        state_dword(CUP_LENGTH, ~(uint32_t)cup_lengths[choice->cup]);
        state_dword(CIRCUIT, ~((uint32_t)choice->cup << 8));
    }
    state_dword(RESULT, complete ? 0 : 1);
    if (!complete)
        return;
    volatile uint8_t *state = (volatile uint8_t *)STATE;
    for (unsigned i = 0; i < NAME_LENGTH; ++i)
        state[PLAYER_NAME + i] = initials[choice->letters[i]];
    for (unsigned i = 0; i < DRIVER_COUNT; ++i) {
        unsigned record = i * CAR_BYTES;
        state_dword(record, (choice->driver + i + 1) % DRIVER_COUNT);
        state_dword(record + 4, i == DRIVER_COUNT - 1 ? 3 : 0);
        state_dword(record + 8, 0);
        state_dword(record + 16, 0);
    }
    state_dword(MARKER, UINT32_C(0x12345678));
}

int intro2_main(void)
{
    __asm__ volatile ("push %%ds; pop %%es" : : : "memory");
    uint8_t config[68];
    if (read_file("setup\\setup.cfg", config, sizeof(config)) != sizeof(config) || config[0] != 0x0b)
        return 1;
    if (!enter_resources() || !read_assets())
        return 2;
    unsigned mode = 0x0f00;
    __asm__ volatile ("int $0x10" : "+a"(mode) : : "ebx", "cc", "memory");
    if ((uint8_t)mode != 0x13)
        return 7;

    struct selection choice = {.pro_unlocked = (config[57] & 8) || (config[57] & 7) == 7};
    uint8_t pic = in8(0x21);
    out8(0x21, pic | 2);
    wav_start(12, 0, 0, 255);
    bool complete = select_race(&choice);
    wav_poll();
    for (unsigned level = FADE_STEPS; level; --level) {
        vga_wait_retrace(0x3d4);
        write_palette(level - 1);
        wav_volume((level - 1) * 255 / FADE_STEPS);
    }
    wav_stop();
    out8(0x21, pic);
    return_selection(&choice, complete);
    dos_call(0x0cff, 0, 0, 0);
    return 0;
}
