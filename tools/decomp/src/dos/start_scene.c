/* START's interactive menu. Addresses are offsets within the game LE object. */
#include <stdint.h>
#include "start_graphics.h"

enum {
    MusicPath = 0x0d, MusicPathBytes = 0x1b, SplitScreen = 0x1f,
    ArenaLimit = 0x2e, ArenaCursor = 0x41, BackgroundPath = 0x45, Background = 0x73,
    IdlePeriod = 0x677, IdleRemaining = 0x67b, ExitDelay = 0x67f,
    UpHeld = 0x683, DownHeld = 0x687, AcceptHeld = 0x68b,
    Leaving = 0x68f, Finished = 0x693, ExitFade = 0x697,
    Selection = 0x69b, LastItem = 0x69f, Destination = 0x6a3,
    MenuTableBytes = 0x6b7, Destinations = 0x6f8,
    Arena = 0x851, VideoAdjustment = 0x85d, Escape = 0xcc3,
    Enter = 0xcde, Space = 0xcfb, Up = 0xd0a, Down = 0xd12,
    Screen = 0xd44, Pixels = 0x19c8, Elapsed = 0x148dc,
    JoyState = 0x21723, JoyButtons = 0x2173d, GripMode = 0x220cc,
    GripButtons = 0x220d4, GripState = 0x220fc, Repeat = 0x23208, Done = 0x2320a,
    FadeMode = 0x23e1c, FadeStep = 0x23e30, Shared = 0x2480d,
    MixerPath = 0x39772, EffectChannel = 0x3989d
};

typedef uint32_t MenuWord __attribute__((aligned(1), may_alias));
#define W(addr) (*(MenuWord *)(im + (addr)))

extern unsigned start_read_background(const uint8_t *name, void *buffer);
extern void start_store_choice(uint8_t *block, uint32_t destination);
extern void start_play_menu_effect(uint8_t *image, unsigned id);

static inline void copy(void *dst, const void *src, unsigned bytes)
{
    __asm__ volatile ("rep movsb" : "+D"(dst), "+S"(src), "+c"(bytes) : : "memory");
}

static uint8_t *vga(uint8_t *im)
{
    return (uint8_t *)(uintptr_t)(0xa0000u - W(VideoAdjustment));
}

void start_scene_open(uint8_t *im)
{
    copy(im + Shared, vga(im) + 64000, 219);
    im[SplitScreen] = 0;
    W(Screen) = (uintptr_t)(im + Pixels);
    W(EffectChannel) = 0;
    copy(im + MixerPath, im + MusicPath, W(MusicPathBytes));
    W(ArenaLimit) = W(Arena) + 0x200000;
    W(ArenaCursor) = W(Background) = W(Arena);
    unsigned count = start_read_background(im + BackgroundPath, (void *)(uintptr_t)W(Background));
    W(ArenaCursor) += count;
    copy(im + Pixels, (uint8_t *)(uintptr_t)W(Background) + 800, 64000);

    W(UpHeld) = W(DownHeld) = W(AcceptHeld) = 0;
    W(Leaving) = W(Finished) = W(Selection) = 0;
    W(LastItem) = (W(MenuTableBytes) / 4) - 1;
    if (W(Shared + 0xcb)) {
        uint8_t *out = vga(im);
        unsigned words = 16000;
        __asm__ volatile ("rep stosl" : "+D"(out), "+c"(words) : "a"(0) : "memory");
        start_black_dac();
    }
    start_palette_init(im);
    im[FadeStep] = 4;
    W(FadeMode) = W(Shared + 0xcb) ? 1 : 0;
    W(ExitFade) = 0;
    W(IdlePeriod) = W(IdleRemaining) = 700;
    W(ExitDelay) = 10;
    for (unsigned i = 0; i < 12; ++i)
        im[GripState + i] = 0;
    for (unsigned i = 0; i < 5; ++i)
        im[JoyState + i * 2] = 0;
}

/* A held direction still consumes this tick. Releasing Down while Up is
 * held leaves the Down latch unchanged until input reaches its test. */
static void input(uint8_t *im)
{
    uint32_t grip = W(GripMode) == 1 ? W(GripButtons) : 0;
    uint16_t joy = (uint16_t)W(JoyButtons);
    if (im[Up] || (grip & 0x400) || (joy & 4)) {
        if (W(UpHeld) != 1) {
            W(UpHeld) = 1;
            W(IdleRemaining) = W(IdlePeriod);
            int32_t row = (int32_t)(W(Selection) - 1);
            W(Selection) = row < 0 ? W(LastItem) : (unsigned)row;
            start_play_menu_effect(im, 0x21);
        }
        return;
    }
    W(UpHeld) = 0;
    if (im[Down] || (grip & 0x800) || (joy & 8)) {
        if (W(DownHeld) != 1) {
            W(DownHeld) = 1;
            W(IdleRemaining) = W(IdlePeriod);
            int32_t row = (int32_t)(W(Selection) + 1);
            W(Selection) = row > (int32_t)W(LastItem) ? 0 : (unsigned)row;
            start_play_menu_effect(im, 0x21);
        }
        return;
    }
    W(DownHeld) = 0;
    if (im[Enter] || im[Space] || (grip & 255) || (joy & 0xf0)) {
        if (W(AcceptHeld) != 1) {
            W(AcceptHeld) = W(Leaving) = 1;
            W(Destination) = W(Destinations + 4 * W(Selection));
            start_play_menu_effect(im, 0x22);
        }
        return;
    }
    W(AcceptHeld) = 0;
    if (im[Escape]) {
        W(AcceptHeld) = W(Leaving) = 1;
        W(Destination) = UINT32_MAX;
    }
}

static void leave_menu(uint8_t *im)
{
    im[JoyButtons] = im[JoyButtons + 1] = 0;
    W(ExitDelay) -= W(Elapsed);
    if ((int32_t)W(ExitDelay) > 0)
        return;
    W(ExitDelay) = 0;
    if (W(ExitFade) != 2) {
        if (W(ExitFade) != 1) {
            W(ExitFade) = 1;
            W(FadeMode) = 2;
        }
        if (!W(FadeMode))
            W(ExitFade) = 2;
        return;
    }
    start_store_choice(im + Shared + 0xc0, W(Destination));
    copy(vga(im) + 64000, im + Shared, 219);
    W(Finished) = 1;
    im[Done] = 1;
    im[Repeat] = 0;
}

void start_scene_tick(uint8_t *im)
{
    if (W(Finished) == 1)
        return;
    start_palette_tick(im);
    start_present(im);
    W(IdleRemaining) -= W(Elapsed);
    if ((int32_t)W(IdleRemaining) <= 0) {
        W(IdleRemaining) = W(IdlePeriod);
        W(Destination) = 5;
        W(Leaving) = 1;
    }
    if (!W(Leaving))
        input(im);
    start_draw_menu(im);
    if (W(Leaving))
        leave_menu(im);
}
