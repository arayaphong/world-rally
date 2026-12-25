#include "front.h"
#include "front_font.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

enum {
    CREDITS_SCROLL_MAX_TICKS = 10657,
    CREDITS_TRANS_TICKS = 33,
    CREDITS_THE_END_TICKS = 700,
    CREDITS_FADE_TICKS = 64
};

struct front_credits {
    struct indexed_png bg;
    uint8_t base_pal[768];
    uint8_t gray_pal[768];
    unsigned phase;
    unsigned phase_tick;
    unsigned scroll_ticks;
};

static const char *const credit_lines[] = {
    "congratulations!",
    "you won the pro cup!",
    "",
    "world rally fever",
    "born on the road",
    "",
    "thank you for playing!",
    "",
    "original dos version",
    "(c) 1996 team17 software ltd",
    "",
    "programming",
    "graphics & track design",
    "music & sound effects",
    "car & opponent physics",
    "",
    "drivers",
    "deweydel",
    "koshiro",
    "hamada",
    "ambroise",
    "mathias",
    "chuckie",
    "rosemary",
    "banner",
    "",
    "native os port",
    "see you on the road!"
};

enum {
    CREDIT_LINE_COUNT = (int)(sizeof(credit_lines) / sizeof(credit_lines[0])),
    CREDIT_SCROLL_END_Y = CREDIT_LINE_COUNT * 12 + 200
};

static void enter_phase(const struct front_ctx *ctx, struct front_credits *cr, unsigned next_phase)
{
    cr->phase = next_phase;
    cr->phase_tick = 0;
    if (ctx->trace) {
        fprintf(stderr, "credits_phase=%u\n", next_phase);
        fflush(stderr);
    }
}

int front_credits_open(struct front_ctx *ctx)
{
    auto *cr = static_cast<front_credits *>(calloc(1, sizeof(front_credits)));
    if (!cr)
        return 2;
    ctx->credits = cr;

    int s = front_png(ctx, "assets/START/BG_LOGO.png", &cr->bg);
    if (!s && (cr->bg.width != 320 || cr->bg.height != 200))
        s = 2;
    if (s)
        return s;

    memcpy(cr->base_pal, cr->bg.palette, 768);
    memcpy(cr->gray_pal, cr->bg.palette, 768);
    /* Convert artwork/background palette (0..239) to grayscale, leaving yellow/white font slots (240..255). */
    for (unsigned i = 0; i < 240; ++i) {
        unsigned r = cr->base_pal[i * 3 + 0];
        unsigned g = cr->base_pal[i * 3 + 1];
        unsigned b = cr->base_pal[i * 3 + 2];
        uint8_t avg = (uint8_t)((r + g + b) / 3);
        cr->gray_pal[i * 3 + 0] = avg;
        cr->gray_pal[i * 3 + 1] = avg;
        cr->gray_pal[i * 3 + 2] = avg;
    }

    memcpy(ctx->palette, cr->base_pal, 768);
    cr->phase = 0;
    cr->phase_tick = 0;
    cr->scroll_ticks = 0;
    if (ctx->trace) {
        fprintf(stderr, "credits_enter=1\ncredits_phase=0\n");
        fflush(stderr);
    }
    return ctx->host->set_track(ctx->host->context, 16, setup_music_volume(ctx->cfg));
}

int front_credits_tick(struct front_ctx *ctx, wrf_key key, int *done, unsigned *shade)
{
    struct front_credits *cr = ctx->credits;
    if (!cr)
        return 2;

    *done = 0;
    *shade = 0;

    if (cr->phase == 0) {
        if (key == WRF_KEY_ENTER || key == WRF_KEY_SPACE) {
            enter_phase(ctx, cr, 1);
        } else {
            ++cr->scroll_ticks;
            unsigned scroll_px = cr->scroll_ticks / 4;
            if (cr->scroll_ticks >= (unsigned)CREDITS_SCROLL_MAX_TICKS ||
                scroll_px >= (unsigned)CREDIT_SCROLL_END_Y)
                enter_phase(ctx, cr, 1);
        }
    } else if (cr->phase == 1) {
        /* Phase 1 ignores input for 33 frames while blending to monochrome. */
        ++cr->phase_tick;
        if (cr->phase_tick >= CREDITS_TRANS_TICKS)
            enter_phase(ctx, cr, 2);
    } else if (cr->phase == 2) {
        ++cr->phase_tick;
        if (key == WRF_KEY_ENTER || key == WRF_KEY_SPACE || cr->phase_tick >= CREDITS_THE_END_TICKS)
            enter_phase(ctx, cr, 3);
    } else if (cr->phase == 3) {
        ++cr->phase_tick;
        *shade = cr->phase_tick >= CREDITS_FADE_TICKS ? 63 : cr->phase_tick * 63 / CREDITS_FADE_TICKS;
        if (cr->phase_tick >= CREDITS_FADE_TICKS) {
            *done = 1;
            if (ctx->trace) {
                fprintf(stderr, "credits_exit=1\n");
                fflush(stderr);
            }
        }
    }

    memcpy(ctx->frame, cr->bg.pixels, 64000);
    if (cr->phase == 0) {
        memcpy(ctx->palette, cr->base_pal, 768);
        int scroll_px = (int)(cr->scroll_ticks / 4);
        for (int i = 0; i < CREDIT_LINE_COUNT; ++i) {
            int y = 200 + i * 12 - scroll_px;
            if (y <= -8 || y >= 200 || credit_lines[i][0] == '\0')
                continue;
            int len = (int)strlen(credit_lines[i]);
            front_label(ctx, credit_lines[i], (320 - len * 8) / 2, y, 0);
        }
    } else if (cr->phase == 1) {
        unsigned t = cr->phase_tick <= CREDITS_TRANS_TICKS ? cr->phase_tick : unsigned(CREDITS_TRANS_TICKS);
        for (unsigned i = 0; i < 768; ++i) {
            unsigned a = cr->base_pal[i];
            unsigned b = cr->gray_pal[i];
            ctx->palette[i] = (uint8_t)((a * (CREDITS_TRANS_TICKS - t) + b * t) / CREDITS_TRANS_TICKS);
        }
    } else {
        memcpy(ctx->palette, cr->gray_pal, 768);
        front_label(ctx, "the end", (320 - 7 * 16) / 2, 92, 1);
    }

    return 0;
}

void front_credits_close(struct front_ctx *ctx)
{
    if (!ctx || !ctx->credits)
        return;
    indexed_png_free(&ctx->credits->bg);
    free(ctx->credits);
    ctx->credits = NULL;
}
