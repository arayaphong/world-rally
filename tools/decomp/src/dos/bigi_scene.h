#ifndef WRF_BIGI_SCENE_H
#define WRF_BIGI_SCENE_H
#include <stdint.h>

/* 'image' is the adjustment from the analysis image (ELF base 0x10000)
 * to the live DS offsets. Values stored in relocated pointer slots are
 * already usable DOS pointers. Keep the on-disk unaligned layout. */
typedef uintptr_t BigiImage;
#define BIGI_VALUE(type, ptr) (((struct __attribute__((packed, may_alias)) { type value; } *)(ptr))->value)
#define FIELD(type, addr) BIGI_VALUE(type, image + (addr))
#define I32(addr) FIELD(int32_t, addr)
#define U8(addr) FIELD(uint8_t, addr)
#define DATA(addr) ((uint8_t *)(image + (addr)))
#define POINTER(addr) FIELD(uint8_t *, addr)

enum {
    Phase = 0x10000, VideoAdjustment = 0x10498, Screen = 0x1097f,
    Key = 0x24514, Elapsed = 0x24518, Button = 0x31379,
    GripActive = 0x31cc8, GripButtons = 0x31cd0, SceneRunning = 0x32ceb,
    SceneExit = 0x32ced, Fader = 0x36d78, Flash = 0x36d7c,
    Tint = 0x36d84, FadeStep = 0x36d8c, TargetPalette = 0x36d97,
    PaletteStart = 0x36d9b, PaletteCount = 0x36d9f,
    WaitLatch = 0x3776c, OpeningPalette = 0x37774, ScenePalette = 0x37a74,
    FadeState = 0x37d74, FadeTime = 0x37d78, TintState = 0x37d7c,
    Backdrop = 0x574a0, SentSkip = 0x7b837, PhaseState = 0x768bc,
    PhaseTime = 0x768d8, Scroll = 0x76989, ScrollGoal = 0x7698d,
    FrameX = 0x79128, FrameY = 0x7912c, BackPixels = 0x79130,
    BackStride = 0x79134, BackX = 0x7913c, BackY = 0x79140,
    RearX = 0x79148, RearY = 0x7914c,
    ActorX = 0x76ad4, ActorGoal = 0x76ad8, ActorY = 0x76ae0,
    Distance = 0x76ae4, FarLimit = 0x76ae8, ZoomSpeed = 0x76aec,
    NearLimit = 0x76af0, Cel = 0x76af4, Width = 0x76acc, Height = 0x76ad0,
    LogoZoom = 0x76c87, LogoW = 0x76c7f, LogoH = 0x76c83,
};

static inline void copy_bytes(void *out, const void *in, unsigned n)
{
    unsigned words = n / 4;
    __asm__ volatile ("rep movsl" : "+D"(out), "+S"(in), "+c"(words) : : "memory");
    n %= 4;
    __asm__ volatile ("rep movsb" : "+D"(out), "+S"(in), "+c"(n) : : "memory");
}

static inline void clear_screen(void *out)
{
    unsigned words = 16000;
    __asm__ volatile ("rep stosl" : "+D"(out), "+c"(words) : "a"(0) : "memory");
}

void bigi_scene_open(BigiImage image);
void bigi_blank_display(BigiImage image);
void bigi_write_handoff(void);
void bigi_draw_sprite(BigiImage image, const uint8_t *sprite, int x, int y);
void bigi_set_dac(const uint8_t *components, unsigned start, unsigned colors);
void bigi_scene_fades(BigiImage image);
void bigi_draw_layers(BigiImage image, unsigned front, unsigned rear);
void bigi_draw_mask(BigiImage image, const int16_t *mask, const uint8_t *back, unsigned pitch);
void bigi_draw_zoom(BigiImage image, int x, int top, int right, int bottom,
                    const uint8_t *pixels, unsigned width, unsigned height);

#endif
