#include "front.h"
#include "simd_blit.h"
#include <stdlib.h>
#include <string.h>

/* BIGI's ordered overlay layers and separately paletted backgrounds. All of
   these views are owned by this scene and expire on leaving it. */
struct layer {
    const char *path;
    struct indexed_png png;
};
static struct layer layers[] = {
    {"assets/BIGI/ASIZ1.png", {0}},
    {"assets/BIGI/ASIZ2.png", {0}},
    {"assets/BIGI/ASIZ3.png", {0}},
    {"assets/BIGI/ASIZ4.png", {0}},
    {"assets/BIGI/ASIZ5.png", {0}},
    {"assets/BIGI/ASIZ6.png", {0}},
    {"assets/BIGI/ASIZ7.png", {0}},
    {"assets/BIGI/KOSHF.png", {0}},
    {"assets/BIGI/MATF.png", {0}},
    {"assets/BIGI/SMILSZ1.png", {0}},
    {"assets/BIGI/SMILSZ2.png", {0}},
    {"assets/BIGI/INTROP1.png", {0}},
    {"assets/BIGI/INTROP2.png", {0}}
};
enum { OPENING, BACKDROP, ACTOR, LOGO, FINAL_BACKDROP };
static struct {
    const char *path;
    unsigned width, height;
    struct indexed_png png;
} images[] = {
    {"assets/BIGI/INTROP3.png", 320, 460, {0}},
    {"assets/BIGI/INTROBCK.png", 640, 200, {0}},
    {"assets/BIGI/ASIZ9.png", 260, 420, {0}},
    {"assets/BIGI/TITLE.png", 300, 112, {0}},
    {"assets/BIGI/BI_BG1.png", 320, 200, {0}}
};
static uint8_t frozen[64000];
enum { ONE = 65536 };
static int scroll, actor_x, left_x, right_x, smile_x, smile_y;
static int minimum(int a, int b) { return a < b ? a : b; }
static int maximum(int a, int b) { return a > b ? a : b; }

void front_bigi_close(void)
{
    for (unsigned i = 0; i < sizeof(layers) / sizeof(*layers); ++i)
        indexed_png_free(&layers[i].png);
    for (unsigned i = 0; i < sizeof(images) / sizeof(*images); ++i)
        indexed_png_free(&images[i].png);
}

int front_bigi_open(void)
{
    for (unsigned i = 0; i < sizeof(layers) / sizeof(*layers); ++i) {
        if (front_png(layers[i].path, &layers[i].png))
            return 2;
    }
    for (unsigned i = 0; i < sizeof(images) / sizeof(*images); ++i) {
        if (front_png(images[i].path, &images[i].png) ||
            images[i].png.width != images[i].width || images[i].png.height != images[i].height)
            return 2;
    }
    scroll = 80 * ONE;
    actor_x = 77 * ONE;
    left_x = -175 * ONE;
    right_x = 320 * ONE;
    smile_x = -360 * ONE;
    smile_y = 360 * ONE;
    return front_host->set_track(front_host->context, 19, front_cfg[10]);
}

static void par(unsigned which, int x, int y)
{
    const struct indexed_png *layer = &layers[which].png;
    int y0 = maximum(0, y), y1 = minimum(200, y + (int)layer->height);
    int x0 = maximum(0, x), x1 = minimum(320, x + (int)layer->width);
    if (x0 >= x1)
        return;
    const size_t span = (size_t)(x1 - x0);
    for (int dy = y0; dy < y1; ++dy) {
        const uint8_t *src = layer->pixels + (size_t)(dy - y) * layer->width + (size_t)(x0 - x);
        uint8_t *dst = front_frame + (size_t)dy * 320 + (size_t)x0;
        wrf_simd_blit_masked_u8(dst, src, span);
    }
}

static void background(unsigned which, unsigned x, unsigned y)
{
    const struct indexed_png *image = &images[which].png;
    for (unsigned row = 0; row < 200; ++row)
        memcpy(front_frame + row * 320, image->pixels + (row + y) * image->width + x, 320);
    memcpy(front_palette, image->palette, 768);
}

static void zoom(unsigned which, int center, int top, int width, int height)
{
    const struct indexed_png *image = &images[which].png;
    int left = center - width / 2;
    for (int y = maximum(0, top); y < minimum(200, top + height); ++y) {
        int sy = (y - top) * (int)image->height / height;
        for (int x = maximum(0, left); x < minimum(320, left + width); ++x) {
            int sx = (x - left) * (int)image->width / width;
            uint8_t c = image->pixels[sy * image->width + sx];
            if (c)
                front_frame[y * 320 + x] = c;
        }
    }
}

void front_bigi_frame(unsigned tick, unsigned *shade, int *done)
{
    enum { ACTOR_START = 531, ZOOM_START = ACTOR_START + 320, RECEDE_START = ZOOM_START + 78,
           PAIR_START = RECEDE_START + 140, SMILE_START = PAIR_START + 205,
           TITLE_START = SMILE_START + 265, END = TITLE_START + 324 };
    static const unsigned cel_end[] = {274,284,293,301,308,314,320};
    static const int origins[] = {83,80,66,49,79,74,83};
    *shade = 0;
    if (tick < ACTOR_START) {
        background(OPENING, 0, tick * (32768 - 8000) / ONE);
        par(12, 0, 5 - (int)(tick * (32768 - 4000) / ONE));
        par(11, 0, 10 - (int)(tick / 2));
        *shade = tick < 63 ? 63 - tick : tick > 468 ? tick - 468 : 0;
    } else if (tick < SMILE_START) {
        background(BACKDROP, scroll / ONE, 0);
        scroll += minimum((320 * ONE - scroll) / 32, 0x6666);
        if (tick < ZOOM_START) {
            unsigned age = tick - ACTOR_START, cel = 0;
            while (cel < 6 && age >= cel_end[cel])
                ++cel;
            par(cel, actor_x / ONE - origins[cel], 0);
            actor_x += minimum((177 * ONE - actor_x) / 64, ONE / 2);
            for (unsigned i = 0; i < 768; ++i)
                if (i < 96 || i >= 156)
                    front_palette[i] = maximum(0, front_palette[i] - 120);
            *shade = age < 63 ? 63 - age : 0;
        } else if (tick < PAIR_START) {
            int d = tick < RECEDE_START ? maximum(64, 96 - 4 * (int)(tick - ZOOM_START)) :
                                          minimum(2048, 64 + 32 * (int)(tick - RECEDE_START));
            int w = 260 * 64 / d, h = 420 * 64 / d;
            if (d < 2048)
                zoom(ACTOR, 160, 100 - h / 2 + h / 8, w, h);
        } else {
            par(8, right_x / ONE, 0);
            par(7, left_x / ONE, 0);
            left_x += minimum((138 * ONE - left_x) / 8, 10 * ONE);
            right_x += maximum((8 * ONE - right_x) / 8, -10 * ONE);
            if (tick + 1 == SMILE_START)
                memcpy(frozen, front_frame, sizeof(frozen));
        }
    } else if (tick < TITLE_START) {
        memcpy(front_frame, frozen, sizeof(frozen));
        smile_x += minimum((0 - smile_x) / 32, 7 * ONE);
        smile_y += maximum((-40 * ONE - smile_y) / 16, -7 * ONE);
        par(tick - SMILE_START > 60 ? 10 : 9, smile_x >> 16, smile_y >> 16);
    } else {
        unsigned age = tick - TITLE_START;
        int distance = minimum(256, 2 + (int)age);
        background(FINAL_BACKDROP, 0, 0);
        int height = 112 * 256 / distance;
        zoom(LOGO, 160, 60 - height / 2, 300 * 256 / distance, height);
        *done = tick >= END;
    }
}
