#include "front.h"
#include "front_font.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* One period of the flag pixel-displacement table, HISCORE object 1 +0x45d8c. */
static const uint8_t wave[630] = {
    0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2,
    3, 3, 3, 3, 4, 4, 4, 5, 5, 5, 6, 6, 6, 7, 7, 7, 8, 8,
    9, 9, 10, 10, 11, 11, 12, 12, 13, 13, 14, 14, 15, 15, 16, 17, 17, 18,
    18, 19, 20, 20, 21, 22, 23, 23, 24, 25, 25, 26, 27, 28, 28, 29, 30, 31,
    32, 33, 33, 34, 35, 36, 37, 38, 39, 39, 40, 41, 42, 43, 44, 45, 46, 47,
    48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62, 63, 64, 66,
    67, 68, 69, 70, 71, 72, 73, 74, 76, 77, 78, 79, 80, 81, 82, 84, 85, 86,
    87, 88, 90, 91, 92, 93, 94, 96, 97, 98, 99, 100, 102, 103, 104, 105, 106, 108,
    109, 110, 111, 113, 114, 115, 116, 118, 119, 120, 121, 123, 124, 125, 126, 127, 129, 130,
    131, 132, 134, 135, 136, 137, 139, 140, 141, 142, 144, 145, 146, 147, 148, 150, 151, 152,
    153, 154, 156, 157, 158, 159, 160, 162, 163, 164, 165, 166, 168, 169, 170, 171, 172, 173,
    174, 176, 177, 178, 179, 180, 181, 182, 183, 184, 185, 187, 188, 189, 190, 191, 192, 193,
    194, 195, 196, 197, 198, 199, 200, 201, 202, 203, 204, 205, 206, 207, 208, 208, 209, 210,
    211, 212, 213, 214, 215, 216, 216, 217, 218, 219, 220, 220, 221, 222, 223, 223, 224, 225,
    226, 226, 227, 228, 228, 229, 230, 230, 231, 232, 232, 233, 234, 234, 235, 235, 236, 236,
    237, 237, 238, 238, 239, 239, 240, 240, 241, 241, 242, 242, 242, 243, 243, 243, 244, 244,
    244, 245, 245, 245, 246, 246, 246, 246, 247, 247, 247, 247, 247, 248, 248, 248, 248, 248,
    248, 248, 248, 248, 248, 248, 248, 248, 248, 248, 248, 248, 248, 248, 248, 248, 248, 248,
    248, 248, 248, 247, 247, 247, 247, 247, 246, 246, 246, 246, 245, 245, 245, 245, 244, 244,
    244, 243, 243, 242, 242, 242, 241, 241, 240, 240, 239, 239, 239, 238, 238, 237, 237, 236,
    235, 235, 234, 234, 233, 233, 232, 231, 231, 230, 229, 229, 228, 227, 227, 226, 225, 224,
    224, 223, 222, 221, 221, 220, 219, 218, 217, 217, 216, 215, 214, 213, 212, 211, 211, 210,
    209, 208, 207, 206, 205, 204, 203, 202, 201, 200, 199, 198, 197, 196, 195, 194, 193, 192,
    191, 190, 189, 188, 187, 186, 185, 184, 183, 181, 180, 179, 178, 177, 176, 175, 174, 172,
    171, 170, 169, 168, 167, 166, 164, 163, 162, 161, 160, 158, 157, 156, 155, 154, 152, 151,
    150, 149, 148, 146, 145, 144, 143, 141, 140, 139, 138, 137, 135, 134, 133, 132, 130, 129,
    128, 127, 125, 124, 123, 122, 120, 119, 118, 117, 116, 114, 113, 112, 111, 109, 108, 107,
    106, 104, 103, 102, 101, 100, 98, 97, 96, 95, 94, 92, 91, 90, 89, 88, 86, 85,
    84, 83, 82, 81, 79, 78, 77, 76, 75, 74, 73, 71, 70, 69, 68, 67, 66, 65,
    64, 63, 62, 60, 59, 58, 57, 56, 55, 54, 53, 52, 51, 50, 49, 48, 47, 46,
    45, 44, 43, 42, 42, 41, 40, 39, 38, 37, 36, 35, 34, 34, 33, 32, 31, 30,
    30, 29, 28, 27, 26, 26, 25, 24, 23, 23, 22, 21, 21, 20, 19, 19, 18, 17,
    17, 16, 16, 15, 14, 14, 13, 13, 12, 12, 11, 11, 10, 10, 9, 9, 8, 8,
    8, 7, 7, 6, 6, 6, 5, 5, 5, 4, 4, 4, 3, 3, 3, 3, 2, 2,
    2, 2, 2, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1,
};

struct front_scores {
    uint8_t scores[512], pages[4][64000], texture[64][384];
    struct indexed_png flag, faces;
    unsigned top, hold, left, fade_tick;
};

static void tile(struct front_scores *sc, uint8_t *frame, unsigned x, unsigned y, unsigned id)
{
    const uint8_t *src = sc->faces.pixels + id * 256;
    for (unsigned i = 0; i < 16; ++i)
        memcpy(frame + (y + i) * 320 + x, src + i * 16, 16);
}

static void compose(struct front_ctx *ctx, struct front_scores *sc)
{
    static const char *const titles[] = {"rookie", "amateur", "pro am", "pro"};
    static const char *const stages[] = {
        "scotland", "rio", "france", "new-york", "tokyo", "utah", "scotland", "hawaii",
        "utah", "kyoto", "hawaii", "italy", "france", "kyoto", "new-york", "himalayas"
    };
    memset(sc->pages, 0, sizeof(sc->pages));
    for (unsigned p = 0; p < 4; ++p) {
        uint8_t *page = sc->pages[p];
        front_text(page, ctx->large_font, 16, 16, 43, 160 - 8 * (int)strlen(titles[p]), 4, titles[p]);
        tile(sc, page, 8, 4, 8);
        tile(sc, page, 28, 4, 10);
        tile(sc, page, 44, 4, 11);
        tile(sc, page, 296, 4, 9);
        tile(sc, page, 260, 4, 12);
        tile(sc, page, 276, 4, 13);
        for (unsigned panel = 0; panel < 4; ++panel) {
            unsigned x = 8 + panel % 2 * 160, y = 28 + panel / 2 * 88;
            front_text(page, ctx->small_font, 8, 8, 99, x + 30, y, stages[4 * p + panel]);
            for (unsigned rank = 0; rank < 4; ++rank) {
                unsigned line = y + 16 + rank * 16 + (rank == 3 ? 4 : 0);
                const uint8_t *r = sc->scores + ((4 * p + panel) * 4 + rank) * 8;
                char name[4] = { (char)r[1], (char)r[2], (char)r[3], 0 };
                front_text(page, ctx->small_font, 8, 8, 99, x, line, name);
                uint32_t t = front_get32(r + 4);
                char time[10];
                snprintf(time, sizeof(time), "%02u[%02u]%02u", (t / 4200) % 100, t / 70 % 60,
                         t % 70 * 100 / 70);
                front_text(page, ctx->small_font, 8, 8, 99, x + 56, line, time);
                tile(sc, page, x + 32, line - 5, r[0]);
                tile(sc, page, x + 124, line - 5, rank == 3 ? 9 : 8);
                for (unsigned row = 0; row < 8; ++row) {
                    uint8_t *dest = page + (line + row) * 320 + x;
                    for (unsigned col = 0; col < 128; ++col)
                        if (dest[col] == 0xfb || dest[col] == 0xf5)
                            dest[col] = (uint8_t)(0xf0 + rank);
                }
            }
        }
    }
}

static int load_scores(struct front_ctx *ctx, struct front_scores *sc)
{
    static const char *const names[] = {"gin", "lem", "pat", "wrf"};
    static const unsigned times[] = {21000, 25200, 29400, 8400};
    const char *path = "data/HISCORE/HISCORE.DAT";
    uint8_t defaults[512];
    for (unsigned i = 0; i < 64; ++i) {
        unsigned rank = i % 4;
        defaults[8 * i] = rank;
        memcpy(defaults + 8 * i + 1, names[rank], 3);
        front_put32(defaults + 8 * i + 4, times[rank]);
    }
    uint32_t count = 0;
    int status = ctx->host->read_resource(ctx->host->context, path, 0, sc->scores, sizeof(sc->scores), &count);
    if (status == -2) {
        memcpy(sc->scores, defaults, sizeof(sc->scores));
        return ctx->host->write_resource(ctx->host->context, path, sc->scores, sizeof(sc->scores));
    }
    if (status)
        return status;
    for (unsigned i = 0; i < 64; ++i)
        if (i >= count / 8 || sc->scores[8 * i] >= 8)
            memcpy(sc->scores + 8 * i, defaults + 8 * i, 8);
    return 0;
}

void front_scores_close(struct front_ctx *ctx)
{
    if (!ctx || !ctx->scores)
        return;
    indexed_png_free(&ctx->scores->flag);
    indexed_png_free(&ctx->scores->faces);
    free(ctx->scores);
    ctx->scores = NULL;
}

int front_scores_open(struct front_ctx *ctx)
{
    struct front_scores *sc = calloc(1, sizeof(*sc));
    if (!sc)
        return 2;
    ctx->scores = sc;
    int s = front_png(ctx, "assets/HISCORE/FLG_TILE.png", &sc->flag);
    if (!s && sc->flag.pixel_count < 8192)
        s = 2;
    if (!s)
        s = front_png(ctx, "assets/HISCORE/PORT16.png", &sc->faces);
    if (!s && sc->faces.pixel_count < 14 * 256)
        s = 2;
    if (!s)
        s = load_scores(ctx, sc);
    if (s)
        return s;
    compose(ctx, sc);
    memcpy(ctx->palette, sc->faces.palette, 768);
    sc->top = sc->fade_tick = 0;
    sc->left = sc->hold = 700;
    return ctx->host->set_track(ctx->host->context, 16, ctx->cfg[10]);
}

int front_scores_tick(struct front_ctx *ctx, unsigned tick, wrf_key key, int *done, unsigned *shade)
{
    struct front_scores *sc = ctx->scores;
    unsigned a = (tick * 2u) % 630, b = 630 - tick % 630;
    unsigned c = 630 - tick * 3 % 630, d = tick * 3 % 630;
    for (unsigned x = 0; x < 384; ++x) {
        unsigned first = ((wave[(b + x) % 630] + wave[(d + x) % 630]) >> 3) & 63;
        first += (x * 128) & 8191;
        for (unsigned y = 0; y < 64; ++y)
            sc->texture[y][x] = sc->flag.pixels[first + y];
    }
    for (unsigned y = 0; y < 200; ++y) {
        unsigned phase = (wave[(a + y) % 630] + wave[(c + y * 3) % 630]) >> 3;
        const uint8_t *back = &sc->texture[y % 64][phase];
        const uint8_t *text = sc->pages[(sc->top + y) / 200] + ((sc->top + y) % 200) * 320;
        uint8_t *dst = ctx->frame + y * 320;
        for (unsigned x = 0; x < 320; ++x)
            dst[x] = text[x] ? text[x] : back[x];
    }
    *shade = tick < 16 ? 63 - 4 * tick : 0;
    if (key == WRF_KEY_ESCAPE && !sc->fade_tick)
        sc->fade_tick = tick + 1;
    if (!sc->fade_tick) {
        if (sc->top % 200 || (key != WRF_KEY_NONE || --sc->left == 0)) {
            sc->left = sc->hold;
            if (sc->top < 600)
                sc->top += 4;
            else
                sc->fade_tick = tick + 1;
        }
        return 0;
    }
    unsigned elapsed = tick + 1 - sc->fade_tick;
    *shade = elapsed >= 16 ? 63 : elapsed * 4;
    if (elapsed < 16)
        return 0;
    unsigned fade = (elapsed - 16) * 3;
    unsigned volume = ctx->cfg[10] > fade ? ctx->cfg[10] - fade : 0;
    *done = volume == 0;
    return ctx->host->set_track(ctx->host->context, 16, volume);
}
