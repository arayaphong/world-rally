#include "front.h"
#include "setup_keys.h"
#include <stdio.h>
#include <string.h>

/* Quoted strings in the LNG file follow fourteen descriptions, then the
   140 menu labels. Option values/positions are from SETUP's menu tables. */
enum page { ROOT, SOUND, CONTROLS, GRAPHICS, KEYS, CHOICES };
enum { LANGUAGE, KEYBOARD, CARD, PORT, IRQ, DMA, RATE, VOLUME, VOICES, SFX, ROTATION, CAMERA, DEPTH };
struct option {
    unsigned offset, bytes, title, label, count;
    uint16_t values[9];
    uint8_t labels[9];
};
static const struct option options[] = {
    {66,1,72,71,2,{0,1},{55,56}}, {67,1,125,124,2,{0,1},{127,126}},
    {1,1,89,49,5,{0,16,32,33,34},{81,62,86,88,87}},
    {2,2,94,82,8,{528,544,560,576,592,608,624,640},{17,18,19,20,21,22,23,24}},
    {4,1,92,66,9,{2,3,5,7,9,10,11,12,15},{2,3,5,7,9,10,11,12,13}},
    {5,1,90,54,6,{1,2,3,5,6,7},{1,2,3,5,6,7}},
    {6,2,91,57,3,{11025,22050,44100},{14,15,16}},
    {10,1,111,116,6,{0,51,102,153,204,255},{118,119,120,121,122,123}},
    {11,1,103,102,4,{0,2,4,8},{81,2,4,8}},
    {12,1,112,117,6,{0,20,40,60,80,100},{118,119,120,121,122,123}},
    {59,1,61,84,4,{0,1,2,3},{81,64,63,65}}, {60,1,58,47,3,{1,2,3},{95,80,63}},
    {61,1,104,105,4,{1,2,3,4},{95,106,80,63}}
};
static const unsigned bindings[] = {25,28,96,97,69,27};
static struct indexed_png tile;
static char labels[140][41], keys[96][6];
static struct {
    enum page page;
    unsigned row;
    uint8_t saved[68];
} stack[4];
static unsigned depth, option;
static int rebinding, no_joystick;

static int load_text(const char *path, unsigned size, unsigned skip, char *out, unsigned count, unsigned stride)
{
    uint8_t text[5120];
    uint32_t got;
    if (size > sizeof(text) || front_host->read_resource(front_host->context, path, 0, text, size, &got))
        return 2;
    const uint8_t *pos = text, *end = text + got;
    for (unsigned i = 0; i < count + skip; ++i) {
        const uint8_t *begin = memchr(pos, '"', (size_t)(end - pos));
        if (!begin)
            return 2;
        ++begin;
        const uint8_t *close = memchr(begin, '"', (size_t)(end - begin));
        if (!close)
            return 2;
        if (i >= skip) {
            size_t n = (size_t)(close - begin);
            if (n >= stride)
                return 2;
            memcpy(out, begin, n);
            out[n] = 0;
            out += stride;
        }
        pos = close + 1;
    }
    return 0;
}
static int locale(void)
{
    return load_text(front_cfg[66] ? "assets/SETUP/FRENCH.LNG" : "assets/SETUP/ENGLISH.LNG",
                     5120, 14, labels[0], 140, sizeof(*labels)) ||
           load_text(front_cfg[67] ? "assets/SETUP/BE.KB" : "assets/SETUP/UK.KB",
                     2048, 0, keys[0], 96, sizeof(*keys));
}
void front_setup_close(void)
{
    indexed_png_free(&tile);
}

int front_setup_open(void)
{
    int s = front_png("assets/DATA/SETUP4.png", &tile);
    if (!s && (!tile.width || !tile.height))
        s = 2;
    if (s)
        return s;
    memcpy(front_palette, tile.palette, 768);
    depth = 0;
    stack[0].page = ROOT;
    stack[0].row = 0;
    rebinding = no_joystick = 0;
    return locale();
}

static unsigned active_value(unsigned id)
{
    const struct option *opt = &options[id];
    unsigned value = front_cfg[opt->offset];
    if (opt->bytes == 2)
        value |= (unsigned)front_cfg[opt->offset + 1] << 8;
    for (unsigned i = 0; i < opt->count; ++i)
        if (opt->values[i] == value)
            return i;
    return opt->count;
}
static void push(enum page page)
{
    ++depth;
    stack[depth].page = page;
    stack[depth].row = 0;
    memcpy(stack[depth].saved, front_cfg, 68);
}
static void choose(unsigned id)
{
    option = id;
    push(CHOICES);
    unsigned at = active_value(id);
    if (at < options[id].count)
        stack[depth].row = at;
}
static void set_value(unsigned choice)
{
    const struct option *opt = options + option;
    unsigned value = opt->values[choice];
    front_cfg[opt->offset] = (uint8_t)value;
    if (opt->bytes == 2)
        front_cfg[opt->offset + 1] = (uint8_t)(value >> 8);
    if (option == CARD && value != 0) {
        front_cfg[2] = 0x20;
        front_cfg[3] = 2;
        front_cfg[4] = value == 16 ? 7 : 5;
        front_cfg[5] = 1;
        unsigned hz = value == 16 ? 44100 : 22050;
        front_cfg[6] = (uint8_t)hz;
        front_cfg[7] = (uint8_t)(hz >> 8);
    }
}

static unsigned rows(enum page page)
{
    static const unsigned counts[] = {7,10,4,8,8};
    return page == CHOICES ? options[option].count : counts[page];
}

static int activate(wrf_key key, int *done)
{
    enum page page = stack[depth].page;
    unsigned *selected = &stack[depth].row;
    unsigned count = rows(page);
    if (key == WRF_KEY_NONE)
        return 0;
    if (no_joystick) {
        no_joystick = 0;
        return 0;
    }
    if (rebinding) {
        uint8_t binding = setup_key_byte(key);
        if (key == WRF_KEY_ESCAPE)
            rebinding = 0;
        else if (binding && (uint8_t)keys[binding][0] != 0x9c) {
            front_cfg[13 + *selected] = binding;
            rebinding = 0;
        }
        return 0;
    }
    if (key == WRF_KEY_UP || key == WRF_KEY_DOWN) {
        *selected = (*selected + (key == WRF_KEY_UP ? count - 1 : 1)) % count;
        return 0;
    }
    const int confirm = key == WRF_KEY_ENTER || key == WRF_KEY_SPACE;
    if (key == WRF_KEY_ESCAPE || (confirm && page != CHOICES && *selected >= count - 2)) {
        if (page == ROOT) {
            *done = 1;
            if (confirm && *selected == 5)
                return front_host->write_resource(front_host->context, "data/SETUP/SETUP.CFG",
                                                  front_cfg, 68);
        } else {
            if (key == WRF_KEY_ESCAPE || *selected == count - 1)
                memcpy(front_cfg, stack[depth].saved, 68);
            --depth;
        }
        return 0;
    }
    if (!confirm)
        return 0;
    switch (page) {
    case ROOT: {
        static const enum page children[] = {SOUND, CONTROLS, GRAPHICS};
        if (*selected < 3)
            push(children[*selected]);
        else
            choose(*selected - 3);
        break;
    }
    case SOUND: choose(CARD + *selected); break;
    case GRAPHICS:
        if (*selected < 3)
            choose(ROTATION + *selected);
        else
            front_cfg[59 + *selected] ^= 1;
        break;
    case CONTROLS:
        if (*selected == 0)
            push(KEYS);
        else
            no_joystick = 1;
        break;
    case KEYS:
        rebinding = 1;
        break;
    case CHOICES:
        set_value(*selected);
        --depth;
        if (option == LANGUAGE || option == KEYBOARD)
            return locale();
        break;
    }
    return 0;
}

static int row_option(enum page page, unsigned i)
{
    if (page == ROOT && (i == 3 || i == 4))
        return (int)i - 3;
    if (page == SOUND && i < 8)
        return CARD + (int)i;
    if (page == GRAPHICS && i < 3)
        return ROTATION + (int)i;
    return -1;
}
static void draw_row(const char *label, int x, int y, int selected)
{
    if (x < 0)
        x = 160 - (int)strlen(label) * 4;
    front_label(label, x, y, 0);
    if (selected) {
        for (unsigned i = 0; i < 320 * 9; ++i) {
            int at = (y - 1) * 320 + x + (int)i;
            if (at >= 0 && at < 64000 && front_frame[at] >= 0xf0)
                front_frame[at] -= 0x10;
        }
    }
}

int front_setup_tick(wrf_key key, unsigned tick, int *done)
{
    int status = activate(key, done);
    if (status)
        return status;
    for (unsigned y = 0; y < 200; ++y) {
        const uint8_t *row = tile.pixels + (y + tick) % tile.height * tile.width;
        for (unsigned x = 0; x < 320; ++x)
            front_frame[y * 320 + x] = row[(x + tick) % tile.width];
    }
    static const unsigned titles[] = {73,93,51,60,53};
    enum page page = stack[depth].page;
    const char *title = labels[page == CHOICES ? options[option].title : titles[page]];
    front_label(title, 160 - (int)strlen(title) * 8, 14, 1);
    if (no_joystick) {
        draw_row(labels[109], -1, 96, 0);
        return 0;
    }
    for (unsigned i = 0; i < rows(page); ++i) {
        const char *label;
        char dynamic[41];
        int id = row_option(page, i), x = -1, y = 70 + (int)i * 10;
        if (id >= 0) {
            const struct option *opt = &options[id];
            const char *base = labels[opt->label], *cut = strchr(base, ':');
            unsigned idx = active_value((unsigned)id);
            const char *val = idx < opt->count ? labels[opt->labels[idx]] : "?";
            snprintf(dynamic, sizeof(dynamic), "%.*s %s", cut ? (int)(cut - base + 1) : 0, base, val);
            label = dynamic;
            if (page == SOUND)
                y = i < 5 ? 50 + (int)i * 10 : 105 + ((int)i - 5) * 10;
        } else if (page == CHOICES) {
            label = labels[options[option].labels[i]];
        } else if (i >= rows(page) - 2) {
            unsigned n = i + 2 - rows(page);
            y = (page == SOUND ? 160 : 150) + (int)n * 10;
            label = labels[page == ROOT ? (n ? 83 : 85) : (n ? 48 : 26)];
        } else if (page == ROOT) {
            static const unsigned names[] = {93,50,59};
            label = labels[names[i]];
        } else if (page == GRAPHICS) {
            label = labels[74 + (i - 3) * 2 + !!front_cfg[59 + i]];
        } else if (page == CONTROLS) {
            label = labels[i ? 67 : 53];
            if (i == 1)
                y += 10;
        } else {
            x = 176;
            unsigned scan = front_cfg[13 + i];
            label = scan < 96 ? keys[scan] : "?";
            if (rebinding && i == stack[depth].row && tick / 10 % 2)
                label = "?";
            draw_row(labels[bindings[i]], 64, y, 0);
        }
        draw_row(label, x, y, stack[depth].row == i);
    }
    front_label(labels[107], 0, 188, 0);
    return 0;
}
