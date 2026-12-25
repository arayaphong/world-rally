#include "front.h"
#include "simd_blit.h"
#include <stdlib.h>
#include <string.h>

/* BIGI's ordered overlay layers and separately paletted backgrounds. All of
   these views are owned by this scene and expire on leaving it. */
static const char *const layer_paths[] = {
    "assets/BIGI/ASIZ1.png",
    "assets/BIGI/ASIZ2.png",
    "assets/BIGI/ASIZ3.png",
    "assets/BIGI/ASIZ4.png",
    "assets/BIGI/ASIZ5.png",
    "assets/BIGI/ASIZ6.png",
    "assets/BIGI/ASIZ7.png",
    "assets/BIGI/KOSHF.png",
    "assets/BIGI/MATF.png",
    "assets/BIGI/SMILSZ1.png",
    "assets/BIGI/SMILSZ2.png",
    "assets/BIGI/INTROP1.png",
    "assets/BIGI/INTROP2.png"
};
enum { OPENING, BACKDROP, ACTOR, LOGO, FINAL_BACKDROP };
static const struct {
    const char *path;
    unsigned width, height;
} image_specs[] = {
    {"assets/BIGI/INTROP3.png", 320, 460},
    {"assets/BIGI/INTROBCK.png", 640, 200},
    {"assets/BIGI/ASIZ9.png", 260, 420},
    {"assets/BIGI/TITLE.png", 300, 112},
    {"assets/BIGI/BI_BG1.png", 320, 200}
};
enum { LAYER_COUNT = sizeof(layer_paths) / sizeof(*layer_paths), IMAGE_COUNT = sizeof(image_specs) / sizeof(*image_specs), ONE = 65536 };

struct front_bigi {
    struct indexed_png layers[LAYER_COUNT];
    struct indexed_png images[IMAGE_COUNT];
    uint8_t frozen[64000];
    int scroll, actor_x, left_x, right_x, smile_x, smile_y;
};

static int minimum(int a, int b) { return a < b ? a : b; }
static int maximum(int a, int b) { return a > b ? a : b; }

void front_bigi_close(struct front_ctx *ctx)
{
    if (!ctx || !ctx->bigi)
        return;
    struct front_bigi *b = ctx->bigi;
    for (unsigned i = 0; i < LAYER_COUNT; ++i)
        indexed_png_free(&b->layers[i]);
    for (unsigned i = 0; i < IMAGE_COUNT; ++i)
        indexed_png_free(&b->images[i]);
    free(b);
    ctx->bigi = NULL;
}

int front_bigi_open(struct front_ctx *ctx)
{
    auto *b = static_cast<front_bigi *>(calloc(1, sizeof(front_bigi)));
    if (!b)
        return 2;
    ctx->bigi = b;
    for (unsigned i = 0; i < LAYER_COUNT; ++i) {
        if (front_png(ctx, layer_paths[i], &b->layers[i]))
            return 2;
    }
    for (unsigned i = 0; i < IMAGE_COUNT; ++i) {
        if (front_png(ctx, image_specs[i].path, &b->images[i]) ||
            b->images[i].width != image_specs[i].width || b->images[i].height != image_specs[i].height)
            return 2;
    }
    b->scroll = 80 * ONE;
    b->actor_x = 77 * ONE;
    b->left_x = -175 * ONE;
    b->right_x = 320 * ONE;
    b->smile_x = -360 * ONE;
    b->smile_y = 360 * ONE;
    return ctx->host->set_track(ctx->host->context, 19, setup_music_volume(ctx->cfg));
}

static void par(struct front_ctx *ctx, unsigned which, int x, int y)
{
    const struct indexed_png *layer = &ctx->bigi->layers[which];
    int y0 = maximum(0, y), y1 = minimum(200, y + (int)layer->height);
    int x0 = maximum(0, x), x1 = minimum(320, x + (int)layer->width);
    if (x0 >= x1)
        return;
    const size_t span = (size_t)(x1 - x0);
    for (int dy = y0; dy < y1; ++dy) {
        const uint8_t *src = layer->pixels + (size_t)(dy - y) * layer->width + (size_t)(x0 - x);
        uint8_t *dst = ctx->frame + (size_t)dy * 320 + (size_t)x0;
        wrf_simd_blit_masked_u8(dst, src, span);
    }
}

static void background(struct front_ctx *ctx, unsigned which, unsigned x, unsigned y)
{
    const struct indexed_png *image = &ctx->bigi->images[which];
    for (unsigned row = 0; row < 200; ++row)
        memcpy(ctx->frame + row * 320, image->pixels + (row + y) * image->width + x, 320);
    memcpy(ctx->palette, image->palette, 768);
}

static void zoom(struct front_ctx *ctx, unsigned which, int center, int top, int width, int height)
{
    const struct indexed_png *image = &ctx->bigi->images[which];
    int left = center - width / 2;
    for (int y = maximum(0, top); y < minimum(200, top + height); ++y) {
        int sy = (y - top) * (int)image->height / height;
        for (int x = maximum(0, left); x < minimum(320, left + width); ++x) {
            int sx = (x - left) * (int)image->width / width;
            uint8_t c = image->pixels[sy * image->width + sx];
            if (c)
                ctx->frame[y * 320 + x] = c;
        }
    }
}

void front_bigi_frame(struct front_ctx *ctx, unsigned tick, unsigned *shade, int *done)
{
    struct front_bigi *b = ctx->bigi;
    enum { ACTOR_START = 531, ZOOM_START = ACTOR_START + 320, RECEDE_START = ZOOM_START + 78,
           PAIR_START = RECEDE_START + 140, SMILE_START = PAIR_START + 205,
           TITLE_START = SMILE_START + 265, END = TITLE_START + 324 };
    static const unsigned cel_end[] = {274,284,293,301,308,314,320};
    static const int origins[] = {83,80,66,49,79,74,83};
    *shade = 0;
    if (tick < ACTOR_START) {
        background(ctx, OPENING, 0, tick * (32768 - 8000) / ONE);
        par(ctx, 12, 0, 5 - (int)(tick * (32768 - 4000) / ONE));
        par(ctx, 11, 0, 10 - (int)(tick / 2));
        *shade = tick < 63 ? 63 - tick : tick > 468 ? tick - 468 : 0;
    } else if (tick < SMILE_START) {
        background(ctx, BACKDROP, b->scroll / ONE, 0);
        b->scroll += minimum((320 * ONE - b->scroll) / 32, 0x6666);
        if (tick < ZOOM_START) {
            unsigned age = tick - ACTOR_START, cel = 0;
            while (cel < 6 && age >= cel_end[cel])
                ++cel;
            par(ctx, cel, b->actor_x / ONE - origins[cel], 0);
            b->actor_x += minimum((177 * ONE - b->actor_x) / 64, ONE / 2);
            for (unsigned i = 0; i < 768; ++i)
                if (i < 96 || i >= 156)
                    ctx->palette[i] = maximum(0, ctx->palette[i] - 120);
            *shade = age < 63 ? 63 - age : 0;
        } else if (tick < PAIR_START) {
            int d = tick < RECEDE_START ? maximum(64, 96 - 4 * (int)(tick - ZOOM_START)) :
                                          minimum(2048, 64 + 32 * (int)(tick - RECEDE_START));
            int w = 260 * 64 / d, h = 420 * 64 / d;
            if (d < 2048)
                zoom(ctx, ACTOR, 160, 100 - h / 2 + h / 8, w, h);
        } else {
            par(ctx, 8, b->right_x / ONE, 0);
            par(ctx, 7, b->left_x / ONE, 0);
            b->left_x += minimum((138 * ONE - b->left_x) / 8, 10 * ONE);
            b->right_x += maximum((8 * ONE - b->right_x) / 8, -10 * ONE);
            if (tick + 1 == SMILE_START)
                memcpy(b->frozen, ctx->frame, sizeof(b->frozen));
        }
    } else if (tick < TITLE_START) {
        memcpy(ctx->frame, b->frozen, sizeof(b->frozen));
        b->smile_x += minimum((0 - b->smile_x) / 32, 7 * ONE);
        b->smile_y += maximum((-40 * ONE - b->smile_y) / 16, -7 * ONE);
        par(ctx, tick - SMILE_START > 60 ? 10 : 9, b->smile_x >> 16, b->smile_y >> 16);
    } else {
        unsigned age = tick - TITLE_START;
        int distance = minimum(256, 2 + (int)age);
        background(ctx, FINAL_BACKDROP, 0, 0);
        int height = 112 * 256 / distance;
        zoom(ctx, LOGO, 160, 60 - height / 2, 300 * 256 / distance, height);
        *done = tick >= END;
    }
}
