#include "front.h"
#include "setup_keys.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* Quoted strings in the LNG file follow fourteen descriptions, then the
   140 menu labels. Option values/positions are from SETUP's menu tables. */
enum page { ROOT, SOUND, CONTROLS, GRAPHICS, KEYS, JOYSTICK, CHOICES };
enum { LANGUAGE, KEYBOARD, ROTATION, CAMERA, DEPTH };
enum sound_row { SFX, SFX_LEVEL, MUSIC, MUSIC_LEVEL };
enum { RUMBLE = SETUP_PAD_COUNT };
enum { LEVEL_STEPS = 10, PREVIEW_SPEED = 120, PREVIEW_TRACK = 12 };
struct option {
    unsigned offset, title, label, count;
    uint8_t values[4], labels[4];
};
static const struct option options[] = {
    {SETUP_LANGUAGE,72,71,2,{0,1},{55,56}}, {SETUP_KEYBOARD,125,124,2,{0,1},{127,126}},
    {SETUP_ROTATION,61,84,4,{0,1,2,3},{81,64,63,65}}, {SETUP_CAMERA,58,47,3,{1,2,3},{95,80,63}},
    {SETUP_DEPTH,104,105,4,{1,2,3,4},{95,106,80,63}}
};
static const unsigned bindings[] = {25,28,96,97,69,27};
static const unsigned pad_labels[SETUP_PAD_COUNT] = {25,28,69,27};

struct front_setup {
    struct indexed_png tile;
    char labels[140][41], keys[96][6];
    struct {
        enum page page;
        unsigned row;
        uint8_t saved[SETUP_SIZE];
    } stack[4];
    unsigned depth, option;
    int rebinding;
    unsigned preview_row, preview_level; /* row SFX means silent */
};

static int load_text(struct front_ctx *ctx, const char *path, unsigned size, unsigned skip,
                     char *out, unsigned count, unsigned stride)
{
    uint8_t text[5120];
    uint32_t got;
    if (size > sizeof(text) || ctx->host->read_resource(ctx->host->context, path, 0, text, size, &got))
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
static int locale(struct front_ctx *ctx, struct front_setup *su)
{
    return load_text(ctx, ctx->cfg[SETUP_LANGUAGE] ? "assets/SETUP/FRENCH.LNG" : "assets/SETUP/ENGLISH.LNG",
                     5120, 14, su->labels[0], 140, sizeof(*su->labels)) ||
           load_text(ctx, ctx->cfg[SETUP_KEYBOARD] ? "assets/SETUP/BE.KB" : "assets/SETUP/UK.KB",
                     2048, 0, su->keys[0], 96, sizeof(*su->keys));
}
void front_setup_close(struct front_ctx *ctx)
{
    if (!ctx || !ctx->setup)
        return;
    indexed_png_free(&ctx->setup->tile);
    free(ctx->setup);
    ctx->setup = NULL;
}

int front_setup_open(struct front_ctx *ctx)
{
    struct front_setup *su = calloc(1, sizeof(*su));
    if (!su)
        return 2;
    ctx->setup = su;
    int s = front_png(ctx, "assets/DATA/SETUP4.png", &su->tile);
    if (!s && (!su->tile.width || !su->tile.height))
        s = 2;
    if (s)
        return s;
    memcpy(ctx->palette, su->tile.palette, 768);
    su->depth = 0;
    su->stack[0].page = ROOT;
    su->stack[0].row = 0;
    return locale(ctx, su);
}

static unsigned active_value(const struct front_ctx *ctx, unsigned id)
{
    const struct option *opt = &options[id];
    for (unsigned i = 0; i < opt->count; ++i)
        if (opt->values[i] == ctx->cfg[opt->offset])
            return i;
    return opt->count;
}
static void push(const struct front_ctx *ctx, struct front_setup *su, enum page page)
{
    ++su->depth;
    su->stack[su->depth].page = page;
    su->stack[su->depth].row = 0;
    memcpy(su->stack[su->depth].saved, ctx->cfg, SETUP_SIZE);
}
static void choose(const struct front_ctx *ctx, struct front_setup *su, unsigned id)
{
    su->option = id;
    push(ctx, su, CHOICES);
    unsigned at = active_value(ctx, id);
    if (at < options[id].count)
        su->stack[su->depth].row = at;
}
static void set_value(struct front_ctx *ctx, const struct front_setup *su, unsigned choice)
{
    const struct option *opt = options + su->option;
    ctx->cfg[opt->offset] = opt->values[choice];
}

static int sound_on(const uint8_t cfg[SETUP_SIZE], int music)
{
    return music ? setup_music_volume(cfg) != 0 : setup_effects_enabled(cfg);
}
/* Bars shown for the stored level, which is kept while the sound is off. */
static unsigned sound_level(const uint8_t cfg[SETUP_SIZE], int music)
{
    unsigned full = music ? 255 : 100;
    unsigned level = (cfg[music ? SETUP_MUSIC_VOLUME : SETUP_EFFECT_VOLUME] * LEVEL_STEPS + full / 2) / full;
    return level < 1 ? 1 : level > LEVEL_STEPS ? LEVEL_STEPS : level;
}
static void set_sound_level(uint8_t cfg[SETUP_SIZE], int music, unsigned level)
{
    unsigned full = music ? 255 : 100;
    cfg[music ? SETUP_MUSIC_VOLUME : SETUP_EFFECT_VOLUME] = (uint8_t)((level * full + LEVEL_STEPS / 2) / LEVEL_STEPS);
}
static void toggle_sound(uint8_t cfg[SETUP_SIZE], int music)
{
    int on = !sound_on(cfg, music);
    if (music) {
        cfg[SETUP_MUSIC_MUTED] = !on;
    } else {
        cfg[SETUP_VOICES] = on ? 8 : 0;
        if (on && !cfg[SETUP_CARD])
            cfg[SETUP_CARD] = 33;
    }
    /* Files from the old menu can hold a level of zero. */
    if (on && !cfg[music ? SETUP_MUSIC_VOLUME : SETUP_EFFECT_VOLUME])
        set_sound_level(cfg, music, 1);
}
static int sound_row_disabled(const uint8_t cfg[SETUP_SIZE], unsigned row)
{
    return (row == SFX_LEVEL && !sound_on(cfg, 0)) || (row == MUSIC_LEVEL && !sound_on(cfg, 1));
}
static void change_sound(uint8_t cfg[SETUP_SIZE], unsigned row, wrf_key key)
{
    int music = row >= MUSIC;
    if (row == SFX || row == MUSIC) {
        toggle_sound(cfg, music);
    } else if (key == WRF_KEY_LEFT || key == WRF_KEY_RIGHT) {
        unsigned level = sound_level(cfg, music);
        if (key == WRF_KEY_LEFT && level > 1)
            set_sound_level(cfg, music, level - 1);
        else if (key == WRF_KEY_RIGHT && level < LEVEL_STEPS)
            set_sound_level(cfg, music, level + 1);
    }
}
/* The level rows play a sample for as long as the cursor stays on them. */
static int preview_sound(struct front_ctx *ctx, struct front_setup *su)
{
    const wrf_host_v2 *host = ctx->host;
    unsigned row = su->stack[su->depth].row, level = 0;
    if (su->stack[su->depth].page != SOUND || (row != SFX_LEVEL && row != MUSIC_LEVEL))
        row = SFX;
    else
        level = sound_level(ctx->cfg, row == MUSIC_LEVEL);
    if (row == su->preview_row && level == su->preview_level)
        return 0;
    int started = row != su->preview_row, status = 0;
    if (started && su->preview_row != SFX)
        status = host->set_track(host->context, 0, 0);
    su->preview_row = row;
    su->preview_level = level;
    if (status || row == SFX)
        return status;
    if (row == MUSIC_LEVEL)
        return host->set_track(host->context, PREVIEW_TRACK, setup_music_volume(ctx->cfg));
    status = setup_apply_effect_volume(host, ctx->cfg);
    return status || !started ? status : host->set_engine(host->context, PREVIEW_SPEED, 1);
}

static unsigned rows(const struct front_setup *su, enum page page)
{
    static const unsigned counts[] = {7,6,4,8,8,RUMBLE + 3};
#ifdef __EMSCRIPTEN__
    if (page == JOYSTICK)
        return RUMBLE + 2;
#endif
    return page == CHOICES ? options[su->option].count : counts[page];
}

static uint8_t bound_key(const uint8_t cfg[SETUP_SIZE], uint16_t mask)
{
    for (unsigned i = 0; i < 6; ++i) {
        uint16_t entry = (uint16_t)cfg[SETUP_ACTION_MASKS + i * 2] | ((uint16_t)cfg[SETUP_ACTION_MASKS + i * 2 + 1] << 8);
        if (entry == mask)
            return cfg[SETUP_BINDINGS + i];
    }
    return 0;
}

static void encode_control_map(uint8_t cfg[SETUP_SIZE])
{
    cfg[SETUP_CONTROL_MAP + 2] = bound_key(cfg, 1u);
    cfg[SETUP_CONTROL_MAP + 3] = bound_key(cfg, 2u);
    cfg[SETUP_CONTROL_MAP] = bound_key(cfg, 4u);
    cfg[SETUP_CONTROL_MAP + 1] = bound_key(cfg, 8u);
    for (unsigned i = 0; i < 4; ++i)
        cfg[SETUP_CONTROL_MAP + 4 + i] = bound_key(cfg, (uint16_t)(1u << (i + 4)));
}

static wrf_key setup_input(const struct front_setup *su, wrf_key key)
{
    if (key == WRF_PAD_START || key == WRF_PAD_BACK)
        return WRF_KEY_ESCAPE;
    if (su->rebinding && su->stack[su->depth].page == JOYSTICK)
        return key == WRF_KEY_ESCAPE || setup_pad_label(key) ? key : WRF_KEY_NONE;
    switch (key) {
    case WRF_PAD_UP: return WRF_KEY_UP;
    case WRF_PAD_DOWN: return WRF_KEY_DOWN;
    case WRF_PAD_LEFT: return WRF_KEY_LEFT;
    case WRF_PAD_RIGHT: return WRF_KEY_RIGHT;
    case WRF_PAD_A: return WRF_KEY_ENTER;
    default: return key;
    }
}

static void bind_pad(uint8_t cfg[SETUP_SIZE], unsigned row, wrf_key key)
{
    wrf_key buttons[SETUP_PAD_COUNT];
    memcpy(buttons, setup_pad_bindings(cfg), sizeof(buttons));
    if (buttons[row] == key)
        return;
    for (unsigned i = 0; i < SETUP_PAD_COUNT; ++i)
        if (buttons[i] == key)
            buttons[i] = SETUP_PAD_UNBOUND;
    buttons[row] = key;
    memcpy(cfg + SETUP_PAD_BINDINGS, buttons, sizeof(buttons));
}

/* Where the rumble switch is. Android has no gamepad support yet, so its phone
   vibration takes the place of the joystick page. The browser has no rumble. */
static int is_rumble(enum page page, unsigned row)
{
#ifdef __ANDROID__
    return page == CONTROLS && row == 1;
#elif defined(__EMSCRIPTEN__)
    (void)page, (void)row;
    return 0;
#else
    return page == JOYSTICK && row == RUMBLE;
#endif
}

static int activate(struct front_ctx *ctx, struct front_setup *su, wrf_key key, int *done)
{
    enum page page = su->stack[su->depth].page;
    unsigned *selected = &su->stack[su->depth].row;
    unsigned count = rows(su, page);
    if (key == WRF_KEY_NONE)
        return 0;
    if (su->rebinding) {
        if (key != WRF_KEY_ESCAPE && page == JOYSTICK) {
            bind_pad(ctx->cfg, *selected, key);
        } else if (key != WRF_KEY_ESCAPE) {
            uint8_t binding = setup_key_byte(key);
            if (!binding || (uint8_t)su->keys[binding][0] == 0x9c)
                return 0;
            ctx->cfg[SETUP_BINDINGS + *selected] = binding;
        }
        su->rebinding = 0;
        return 0;
    }
    if (key == WRF_KEY_UP || key == WRF_KEY_DOWN) {
        do
            *selected = (*selected + (key == WRF_KEY_UP ? count - 1 : 1)) % count;
        while (page == SOUND && sound_row_disabled(ctx->cfg, *selected));
        return 0;
    }
    if (page == SOUND && *selected <= MUSIC_LEVEL && (key == WRF_KEY_LEFT || key == WRF_KEY_RIGHT)) {
        change_sound(ctx->cfg, *selected, key);
        return 0;
    }
    const int confirm = key == WRF_KEY_ENTER || key == WRF_KEY_SPACE;
    if (is_rumble(page, *selected) && (confirm || key == WRF_KEY_LEFT || key == WRF_KEY_RIGHT)) {
        ctx->cfg[SETUP_RUMBLE_DISABLED] = !ctx->cfg[SETUP_RUMBLE_DISABLED];
        return 0;
    }
    if (key == WRF_KEY_ESCAPE || (confirm && page != CHOICES && *selected >= count - 2)) {
        if (page == ROOT) {
            *done = 1;
            if (confirm && *selected == 5) {
                encode_control_map(ctx->cfg);
                return setup_save(ctx->host, ctx->cfg);
            }
        } else {
            if (key == WRF_KEY_ESCAPE || *selected == count - 1)
                memcpy(ctx->cfg, su->stack[su->depth].saved, SETUP_SIZE);
            --su->depth;
        }
        return 0;
    }
    if (!confirm)
        return 0;
    switch (page) {
    case ROOT: {
        static const enum page children[] = {SOUND, CONTROLS, GRAPHICS};
        if (*selected < 3)
            push(ctx, su, children[*selected]);
        else
            choose(ctx, su, *selected - 3);
        break;
    }
    case SOUND: change_sound(ctx->cfg, *selected, key); break;
    case GRAPHICS:
        if (*selected < 3)
            choose(ctx, su, ROTATION + *selected);
        else
            ctx->cfg[SETUP_ROTATION + *selected] ^= 1;
        break;
    case CONTROLS:
        push(ctx, su, *selected == 0 ? KEYS : JOYSTICK);
        break;
    case KEYS:
    case JOYSTICK:
        su->rebinding = 1;
        break;
    case CHOICES:
        set_value(ctx, su, *selected);
        --su->depth;
        if (su->option == LANGUAGE || su->option == KEYBOARD)
            return locale(ctx, su);
        break;
    }
    return 0;
}

static int row_option(enum page page, unsigned i)
{
    if (page == ROOT && (i == 3 || i == 4))
        return (int)i - 3;
    if (page == GRAPHICS && i < 3)
        return ROTATION + (int)i;
    return -1;
}
static void highlight(struct front_ctx *ctx, int x, int y)
{
    for (unsigned i = 0; i < 320 * 9; ++i) {
        int at = (y - 1) * 320 + x + (int)i;
        if (at >= 0 && at < 64000 && ctx->frame[at] >= 0xf0)
            ctx->frame[at] -= 0x10;
    }
}
static void draw_row(struct front_ctx *ctx, const char *label, int x, int y, int selected)
{
    if (x < 0)
        x = 160 - (int)strlen(label) * 4;
    front_label(ctx, label, x, y, 0);
    if (selected)
        highlight(ctx, x, y);
}
static void draw_sound_row(struct front_ctx *ctx, unsigned row, int selected)
{
    enum { LABEL_X = 72, VALUE_X = 168, OUTLINE = 0xf4, FILL = 0xfb, DIM = 1 };
    static const char *const labels[2][4] = {
        {"sfx", "sfx vol", "music", "music vol"}, {"effets", "vol effets", "musique", "vol musique"}
    };
    static const char *const states[2][2] = {{"off", "on"}, {"non", "oui"}};
    static const int ys[] = {60, 72, 94, 106};
    const int french = ctx->cfg[SETUP_LANGUAGE] != 0, music = row >= MUSIC, y = ys[row];
    front_label(ctx, labels[french][row], LABEL_X, y, 0);
    if (row == SFX || row == MUSIC) {
        front_label(ctx, states[french][sound_on(ctx->cfg, music)], VALUE_X, y, 0);
    } else {
        const int disabled = sound_row_disabled(ctx->cfg, row);
        const unsigned level = disabled ? 0 : sound_level(ctx->cfg, music);
        for (unsigned bar = 0; bar < LEVEL_STEPS; ++bar) {
            uint8_t *at = ctx->frame + y * 320 + VALUE_X + bar * 8;
            for (unsigned py = 0; py < 8; ++py)
                for (unsigned px = 0; px < 6; ++px) {
                    if (py == 0 || py == 7 || px == 0 || px == 5)
                        at[py * 320 + px] = OUTLINE;
                    else if (bar < level)
                        at[py * 320 + px] = FILL;
                }
        }
        if (disabled)
            for (int i = y * 320; i < (y + 8) * 320; ++i)
                if (ctx->frame[i] > OUTLINE)
                    ctx->frame[i] = DIM;
    }
    if (selected)
        highlight(ctx, LABEL_X, y);
}

/* The START menu sounds: one for moving between rows, one for confirming. Escape is silent there too. */
static unsigned menu_sound(const struct front_setup *su, wrf_key key)
{
    enum { MOVE = 33, SELECT = 34 };
    const enum page page = su->stack[su->depth].page;
    const unsigned row = su->stack[su->depth].row;
    const int confirm = key == WRF_KEY_ENTER || key == WRF_KEY_SPACE;
    if (su->rebinding) {
        if (page == JOYSTICK)
            return key == WRF_KEY_ESCAPE ? 0 : SELECT;
        uint8_t binding = setup_key_byte(key);
        return key != WRF_KEY_ESCAPE && binding && (uint8_t)su->keys[binding][0] != 0x9c ? SELECT : 0;
    }
    if (key == WRF_KEY_UP || key == WRF_KEY_DOWN)
        return MOVE;
    if (is_rumble(page, row) && (key == WRF_KEY_LEFT || key == WRF_KEY_RIGHT))
        return SELECT;
    if (page == SOUND) {
        if (row == SFX_LEVEL || row == MUSIC_LEVEL)
            return 0;
        if ((row == SFX || row == MUSIC) && (key == WRF_KEY_LEFT || key == WRF_KEY_RIGHT))
            return SELECT;
    }
    return confirm ? SELECT : 0;
}

int front_setup_tick(struct front_ctx *ctx, wrf_key key, unsigned tick, int *done)
{
    struct front_setup *su = ctx->setup;
    key = setup_input(su, key);
    const unsigned sound = key == WRF_KEY_NONE ? 0 : menu_sound(su, key);
    int status = activate(ctx, su, key, done);
    if (!status)
        status = preview_sound(ctx, su);
    /* After the preview, because changing the track cuts off effects. */
    if (!status && sound && setup_effects_enabled(ctx->cfg)) {
        status = setup_apply_effect_volume(ctx->host, ctx->cfg);
        if (!status)
            status = ctx->host->play_effect(ctx->host->context, sound);
    }
    if (status)
        return status;
    for (unsigned y = 0; y < 200; ++y) {
        const uint8_t *row = su->tile.pixels + (y + tick) % su->tile.height * su->tile.width;
        for (unsigned x = 0; x < 320; ++x)
            ctx->frame[y * 320 + x] = row[(x + tick) % su->tile.width];
    }
    static const unsigned titles[] = {73,93,51,60,53,52};
    enum page page = su->stack[su->depth].page;
    const char *title = su->labels[page == CHOICES ? options[su->option].title : titles[page]];
    front_label(ctx, title, 160 - (int)strlen(title) * 8, 14, 1);
    for (unsigned i = 0; i < rows(su, page); ++i) {
        const char *label;
        char dynamic[41];
        int id = row_option(page, i), x = -1, y = 70 + (int)i * 10;
        if (page == SOUND && i <= MUSIC_LEVEL) {
            draw_sound_row(ctx, i, su->stack[su->depth].row == i);
            continue;
        }
        if (id >= 0) {
            const struct option *opt = &options[id];
            const char *base = su->labels[opt->label], *cut = strchr(base, ':');
            unsigned idx = active_value(ctx, (unsigned)id);
            const char *val = idx < opt->count ? su->labels[opt->labels[idx]] : "?";
            snprintf(dynamic, sizeof(dynamic), "%.*s %s", cut ? (int)(cut - base + 1) : 0, base, val);
            label = dynamic;
        } else if (page == CHOICES) {
            label = su->labels[options[su->option].labels[i]];
        } else if (i >= rows(su, page) - 2) {
            unsigned n = i + 2 - rows(su, page);
            y = 150 + (int)n * 10;
            label = su->labels[page == ROOT ? (n ? 83 : 85) : (n ? 48 : 26)];
        } else if (page == ROOT) {
            static const unsigned names[] = {93,50,59};
            label = su->labels[names[i]];
        } else if (page == GRAPHICS) {
            label = su->labels[74 + (i - 3) * 2 + !!ctx->cfg[SETUP_ROTATION + i]];
        } else if (page == CONTROLS && is_rumble(page, i)) {
            const int french = ctx->cfg[SETUP_LANGUAGE] != 0, off = ctx->cfg[SETUP_RUMBLE_DISABLED];
            snprintf(dynamic, sizeof(dynamic), "%s %s", french ? "vibration:" : "rumble:",
                     off ? (french ? "non" : "off") : (french ? "oui" : "on"));
            label = dynamic;
            y += 10;
        } else if (page == CONTROLS) {
            label = su->labels[i ? 52 : 53];
            if (i == 1)
                y += 10;
        } else if (page == JOYSTICK) {
            x = 208;
            y = 48 + (int)i * 14;
            if (is_rumble(page, i)) {
                const int french = ctx->cfg[SETUP_LANGUAGE] != 0;
                draw_row(ctx, french ? "vibration:" : "rumble:", 80, y, 0);
                label = ctx->cfg[SETUP_RUMBLE_DISABLED] ? (french ? "non" : "off") : (french ? "oui" : "on");
            } else {
                draw_row(ctx, su->labels[pad_labels[i]], 80, y, 0);
                const wrf_key button = setup_pad_bindings(ctx->cfg)[i];
                label = button == SETUP_PAD_UNBOUND ? "-" : setup_pad_label(button);
                if (su->rebinding && i == su->stack[su->depth].row)
                    label = "?";
            }
        } else {
            x = 176;
            unsigned scan = ctx->cfg[SETUP_BINDINGS + i];
            label = scan < 96 ? su->keys[scan] : "?";
            if (su->rebinding && i == su->stack[su->depth].row && tick / 10 % 2)
                label = "?";
            draw_row(ctx, su->labels[bindings[i]], 64, y, 0);
        }
        draw_row(ctx, label, x, y, su->stack[su->depth].row == i);
    }
    if (page == JOYSTICK) {
        const int french = ctx->cfg[SETUP_LANGUAGE] != 0;
        const char *fixed = french ? "fixes: d-pad l-stick start back" : "fixed: d-pad l-stick start back";
        const char *prompt = french ? "pressez un bouton  start/back: annuler" : "press a button  start/back: cancel";
        const char *help = french ? "a/ret: changer  start/back: annuler" : "a/ret: change  start/back: cancel";
        draw_row(ctx, su->rebinding ? "a  b  x  y  lb  rb  lt  rt" : fixed, -1, 122, 0);
        draw_row(ctx, su->rebinding ? prompt : help, -1, 188, 0);
    } else {
        front_label(ctx, su->labels[107], 0, 188, 0);
    }
    return 0;
}
