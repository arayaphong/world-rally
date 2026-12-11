#include "bigi_scene.h"

enum {
    One = 0x10000,
    OpeningLayers = 0x7693f, OpeningMiddleY = 0x7694b, OpeningBackY = 0x76957,
    OpeningRaw = 0x7693b, BackdropScrollSpeed = 0x76991, BackdropScrollY = 0x76995,
    ActorSpeed = 0x76adc, CelTicks = 0x76af8, InitialCelTicks = 0x76b18,
    CelOrigin = 0x76b38, CelWidths = 0x76a8c, CelHeights = 0x76aac, ActorFrames = 0x76a6c,
    DimmedPalette = 0x79c90, IntroBackdrop = 0x37d80, RecedeState = 0x768a0,
    RecedeDelay = 0x769a5, LeftActorX = 0x76b80, LeftActorGoal = 0x76b84,
    RightActorX = 0x76bc4, RightActorGoal = 0x76bc8, LeftActorCel = 0x76b90,
    RightActorCel = 0x76bd4, LeftCelDelay = 0x76b94, RightCelDelay = 0x76bd8,
    LeftCelSpeed = 0x76b98, RightCelSpeed = 0x76bdc, SmileX = 0x76c34, SmileY = 0x76c38,
    SmileGoalX = 0x76c40, SmileGoalY = 0x76c44, SmileCel = 0x76c48, SmileDelay = 0x76c4c,
    SmileRate = 0x76c50, SmileFlash = 0x768b8, LogoX = 0x76c6f, LogoY = 0x76c73,
    LogoGoalY = 0x76c77, LogoVelocity = 0x76c7b, LogoRate = 0x76c8b, LogoLimit = 0x76c8f,
    TitleRaw = 0x76c63, TitleWidth = 0x76c67, TitleHeight = 0x76c6b,
    TitleFlashTime = 0x7ac2b, TitleFlashState = 0x7ac2f, TitleState = 0x7ac27,
    TintRed = 0x36d94, TintGreen = 0x36d95, TintBlue = 0x36d96, ScaledSprites = 0x76d1c,
    ScaledOffsets = 0x76c9c, ActorMasks = 0x7b224, LogoMasks = 0x7b568,
    LastBackdropRaw = 0x769b9, FadeActive = 0x36d88, PartialFlash = 0x36d80,
    MinimumTicks = 0x2451c, FrameTicks = 0x24516, SpriteLeft = 0x3388a, SpriteTop = 0x3388c,
};

static int min(int a, int b) { return a < b ? a : b; }
static int max(int a, int b) { return a > b ? a : b; }

static void present(BigiImage image)
{
    uint8_t *vga = (uint8_t *)(0xa0000u - (unsigned)I32(VideoAdjustment));
    copy_bytes(vga, POINTER(Screen), 64000);
}

static void palette(BigiImage image, unsigned addr)
{
    POINTER(TargetPalette) = DATA(addr);
    bigi_set_dac(DATA(addr), 0, 256);
}

static int countdown(BigiImage image, unsigned timer, int elapsed)
{
    I32(timer) -= elapsed;
    return I32(timer) <= 0;
}

static void advance_scroll(BigiImage image, int elapsed)
{
    int scroll = I32(Scroll);
    for (int i = 0; i < elapsed; ++i)
        scroll += max((I32(ScrollGoal) - scroll) / 32, -0x6666);
    I32(Scroll) = scroll;
}

static void hold(BigiImage image, int phase, int elapsed)
{
    if (I32(PhaseState + phase * 4) == 1 &&
        countdown(image, PhaseTime + phase * 4, elapsed))
        I32(PhaseState + phase * 4) = 2;
}

static unsigned scaled(unsigned size, unsigned factor, unsigned distance)
{
    /* EDX:EAX holds (size * factor):0. A plain 64-bit divide would
     * introduce a compiler runtime dependency in the freestanding EXE. */
    unsigned quotient = 0, high = size * factor;
    __asm__("divl %2" : "+a"(quotient), "+d"(high) : "rm"(distance) : "cc");
    return quotient;
}

static void actor_size(BigiImage image)
{
    unsigned cel = (unsigned)I32(Cel) >> 16;
    I32(Width) = scaled(I32(CelWidths + cel * 4), 64, I32(Distance));
    I32(Height) = scaled(I32(CelHeights + cel * 4), 64, I32(Distance));
}

static void logo_size(BigiImage image)
{
    I32(LogoW) = scaled(I32(TitleWidth), 128, I32(LogoZoom));
    I32(LogoH) = scaled(I32(TitleHeight), 128, I32(LogoZoom));
}

/* IRQ0 owns the 16-bit tick counter. Wait for its next change and for the
 * configured minimum, then consume it exactly once at a scene transition. */
static void wait_tick(BigiImage image)
{
    volatile uint16_t *ticks = (volatile uint16_t *)DATA(FrameTicks);
    uint16_t start = *ticks;
    while (*ticks == start)
        ;
    int elapsed = *ticks;
    if (elapsed < I32(MinimumTicks)) {
        elapsed = I32(MinimumTicks);
        while ((int16_t)*ticks < (int16_t)elapsed)
            ;
    }
    I32(Elapsed) = elapsed;
    *ticks = 0;
}

void bigi_scene_open(BigiImage image)
{
    for (int i = 0; i < 3; ++i) {
        unsigned offset = OpeningLayers + i * 12;
        I32(offset) = (10 - i * 5) * One;
        I32(offset + 4) = (270 - i * 5) * One;
        I32(offset + 8) = -32768 + i * 4000;
    }
    I32(FrameX) = I32(RearX) = I32(BackX) = 0;
    I32(BackStride) = 320;
    POINTER(BackPixels) = POINTER(OpeningRaw) + 800;
    palette(image, OpeningPalette);
    I32(FadeActive) = I32(Flash) = I32(PartialFlash) = I32(Tint) = 0;
    U8(FadeStep) = I32(Fader) = 1;
    I32(FadeTime) = 405;
    I32(FadeState) = I32(PhaseState) = 0;
}

static void enter_actor(BigiImage image)
{
    wait_tick(image);
    copy_bytes(DATA(Backdrop), DATA(IntroBackdrop) + 800, 128000);
    POINTER(BackPixels) = DATA(Backdrop);
    I32(BackY) = 0;
    I32(BackStride) = 640;
    I32(Scroll) = -80 * One;
    I32(ScrollGoal) = -320 * One;
    I32(BackdropScrollSpeed) = -One / 4;
    I32(BackdropScrollY) = 0;
    I32(ActorX) = 77 * One;
    I32(ActorGoal) = 177 * One;
    I32(ActorSpeed) = One / 2;
    I32(ActorY) = I32(Cel) = 0;
    copy_bytes(DATA(CelTicks), DATA(InitialCelTicks), 7 * 4);
    I32(PhaseState + 4) = 0;
    I32(PhaseTime + 4) = 35;
    for (int i = 0; i < 768; ++i)
        U8(DimmedPalette + i) = max(0, (int8_t)(U8(ScenePalette + i) - 30));
    copy_bytes(DATA(DimmedPalette + 96), DATA(ScenePalette + 96), 60);
    palette(image, DimmedPalette);
    I32(Fader) = 1;
}

static void enter_zoom(BigiImage image)
{
    I32(ActorX) = 160 * One;
    I32(Distance) = 96 * One;
    I32(ZoomSpeed) = -4 * One;
    I32(NearLimit) = 64 * One;
    I32(CelTicks + 7 * 4) = I32(InitialCelTicks + 7 * 4);
    actor_size(image);
    I32(PhaseState + 8) = 0;
    I32(PhaseTime + 8) = 70;
    I32(FadeState) = 0;
}

static void enter_recede(BigiImage image)
{
    I32(RecedeState) = 0;
    I32(ActorX) = 160 * One;
    I32(Distance) = 64 * One;
    I32(FarLimit) = 2048 * One;
    I32(ZoomSpeed) = 32 * One;
    I32(PhaseState + 12) = 0;
    I32(RecedeDelay) = I32(PhaseTime + 12) = 70;
    I32(Tint) = 0;
    U8(FadeStep) = 2;
    U8(TintRed) = 50;
    U8(TintGreen) = 54;
    U8(TintBlue) = 63;
    I32(PaletteStart) = 32;
    I32(PaletteCount) = I32(FadeTime) = 20;
    I32(TintState) = 0;
}

static void enter_pair(BigiImage image)
{
    wait_tick(image);
    I32(FrameX) = I32(RearX) = I32(FrameY) = I32(RearY) = 0;
    I32(LeftActorX) = -175 * One;
    I32(LeftActorGoal) = 138 * One;
    I32(RightActorX) = 320 * One;
    I32(RightActorGoal) = 8 * One;
    I32(LeftActorCel) = I32(RightActorCel) = 0;
    I32(LeftCelSpeed) = I32(RightCelSpeed) = 0x750;
    I32(LeftCelDelay) = I32(RightCelDelay) = 35;
    I32(PhaseState + 16) = 0;
    I32(PhaseTime + 16) = 130;
    palette(image, ScenePalette);
}

static void enter_smile(BigiImage image)
{
    wait_tick(image);
    present(image);
    copy_bytes(DATA(Backdrop), POINTER(Screen), 64000);
    I32(BackX) = I32(BackY) = 0;
    I32(BackStride) = 320;
    POINTER(BackPixels) = DATA(Backdrop);
    I32(SmileX) = -360 * One;
    I32(SmileY) = 360 * One;
    I32(SmileGoalX) = 0;
    I32(SmileGoalY) = -40 * One;
    I32(SmileCel) = 0;
    I32(SmileRate) = 0x1d41;
    I32(SmileDelay) = 52;
    I32(PhaseState + 20) = I32(SmileFlash) = 0;
    I32(PhaseTime + 20) = 70;
}

static void enter_logo(BigiImage image)
{
    I32(LogoX) = 160 * One;
    I32(LogoY) = I32(LogoGoalY) = 60 * One;
    I32(LogoVelocity) = 0;
    I32(LogoZoom) = One;
    I32(LogoRate) = One / 2;
    I32(LogoLimit) = 128 * One;
    logo_size(image);
    I32(PhaseState + 24) = 0;
    I32(PhaseTime + 24) = 70;
    I32(TitleFlashTime) = 260;
    I32(TitleFlashState) = I32(TitleState) = 0;
    U8(FadeStep) = 4;
}

static int opening(BigiImage image, int elapsed)
{
    if (!I32(Fader))
        I32(FadeState) = I32(FadeState) < 2 ? 1 : 3;
    if (I32(FadeState) == 1 && countdown(image, FadeTime, elapsed)) {
        I32(FadeTime) = 0;
        I32(FadeState) = I32(Fader) = 2;
    }
    I32(FrameY) = I32(OpeningLayers) >> 16;
    I32(RearY) = I32(OpeningMiddleY) >> 16;
    I32(BackY) = I32(OpeningBackY) >> 16;
    bigi_draw_layers(image, 11, 12);
    for (int i = 0; i < 3; ++i) {
        unsigned offset = OpeningLayers + i * 12;
        int next = I32(offset) + elapsed * I32(offset + 8);
        if (next >= I32(offset + 4)) {
            next = I32(offset + 4);
            I32(PhaseState) = 2;
        }
        I32(offset) = next;
    }
    if (I32(FadeState) != 3)
        return 0;
    clear_screen(POINTER(Screen));
    present(image);
    return 1;
}

static int moving_actor(BigiImage image, int elapsed)
{
    unsigned cel = (unsigned)I32(Cel) >> 16;
    I32(FrameX) = I32(RearX) = (I32(ActorX) >> 16) - I32(CelOrigin + 4 * cel);
    I32(FrameY) = I32(RearY) = I32(ActorY) >> 16;
    I32(BackX) = I32(Scroll) >> 16;
    I32(BackY) = I32(BackdropScrollY) >> 16;
    bigi_draw_layers(image, cel, cel);
    advance_scroll(image, elapsed);
    for (int i = 0; i < elapsed; ++i)
        I32(ActorX) += min((I32(ActorGoal) - I32(ActorX)) / 64, One / 2);
    if (countdown(image, CelTicks + cel * 4, elapsed)) {
        I32(CelTicks + cel * 4) = 0;
        I32(Cel) += One;
        if (I32(Cel) >= 7 * One)
            I32(PhaseState + 4) = 2;
    }
    return I32(PhaseState + 4) == 2;
}

static const uint8_t *scrolled_background(BigiImage image)
{
    return DATA(Backdrop) - (I32(Scroll) >> 16);
}

static int zoom_actor(BigiImage image, int elapsed)
{
    if (I32(PhaseState + 8) == 1) {
        if (!I32(FadeState)) {
            I32(Flash) = 2;
            U8(FadeStep) = 16;
            I32(FadeState) = 1;
        } else if (I32(Flash) != 2 && I32(FadeState) != 2) {
            I32(Flash) = 1;
            U8(FadeStep) = 16;
            POINTER(TargetPalette) = DATA(ScenePalette);
            I32(FadeState) = 2;
        }
    }
    unsigned cel = (unsigned)I32(Cel) >> 16;
    unsigned w = I32(Width), h = I32(Height);
    int cx = I32(ActorX) >> 16;
    int top = 100 - (h >> 17) + (h >> 19);
    bigi_draw_zoom(image, cx - (w >> 17), top, cx + (w >> 17), top + (h >> 16),
                   POINTER(ActorFrames + 4 * cel) + 800, I32(CelWidths + 4 * cel), I32(CelHeights + 4 * cel));
    unsigned mask = (96 - (I32(Distance) >> 16)) / 4;
    bigi_draw_mask(image, FIELD(const int16_t *, ActorMasks + 4 * mask), scrolled_background(image), 640);
    advance_scroll(image, elapsed);
    I32(Distance) += I32(ZoomSpeed) * elapsed;
    if (I32(Distance) <= I32(NearLimit)) {
        I32(Distance) = I32(NearLimit);
        I32(PhaseState + 8) = 1;
    }
    actor_size(image);
    if (countdown(image, CelTicks + cel * 4, elapsed)) {
        I32(CelTicks + cel * 4) = 0;
        I32(Cel) = min(7 * One, I32(Cel) + One);
    }
    hold(image, 2, elapsed);
    return I32(PhaseState + 8) == 2;
}

static int receding_actor(BigiImage image, int elapsed)
{
    if (I32(TintState) != 1 && countdown(image, FadeTime, elapsed)) {
        I32(Tint) = 2;
        I32(TintState) = 1;
        I32(FadeTime) = 0;
    }
    const uint8_t *back = scrolled_background(image);
    uint8_t *dst = POINTER(Screen);
    for (int y = 0; y < 200; ++y)
        copy_bytes(dst + y * 320, back + y * 640, 320);
    if (I32(Distance) != I32(FarLimit)) {
        unsigned frame = ((unsigned)I32(Distance) / One - 64) / 32;
        uint8_t *sprite = DATA(ScaledSprites) + FIELD(uint16_t, ScaledOffsets + frame * 2);
        unsigned w = BIGI_VALUE(uint16_t, sprite), h = BIGI_VALUE(uint16_t, sprite + 2);
        FIELD(int16_t, SpriteLeft) = (I32(ActorX) >> 16) - w / 2;
        FIELD(int16_t, SpriteTop) = max(0, (int16_t)(100 - h / 2 + h / 8));
        bigi_draw_sprite(image, sprite, FIELD(int16_t, SpriteLeft), FIELD(int16_t, SpriteTop));
    }
    if (countdown(image, RecedeDelay, elapsed)) {
        I32(RecedeDelay) = 0;
        I32(PhaseState + 12) = 1;
    }
    advance_scroll(image, elapsed);
    I32(Distance) = min(I32(FarLimit), I32(Distance) + I32(ZoomSpeed) * elapsed);
    hold(image, 3, elapsed);
    return I32(PhaseState + 12) == 2;
}

static void advance_cel(BigiImage image, unsigned clock, int limit, int wrap, int elapsed)
{
    if (I32(clock + 4) > 0) {
        I32(clock + 4) -= elapsed;
    } else {
        int next = I32(clock) + I32(clock + 8) * elapsed;
        I32(clock) = next < limit ? next : wrap;
    }
}

static int moving_pair(BigiImage image, int elapsed)
{
    I32(FrameX) = I32(LeftActorX) >> 16;
    I32(RearX) = I32(RightActorX) >> 16;
    I32(BackX) = I32(Scroll) >> 16;
    I32(BackY) = I32(BackdropScrollY) >> 16;
    bigi_draw_layers(image, 7 + (I32(LeftActorCel) >> 16), 8 + (I32(RightActorCel) >> 16));
    advance_scroll(image, elapsed);
    for (int i = 0; i < elapsed; ++i) {
        I32(LeftActorX) += min((I32(LeftActorGoal) - I32(LeftActorX)) / 8, 10 * One);
        I32(RightActorX) += max((I32(RightActorGoal) - I32(RightActorX)) / 8, -10 * One);
    }
    advance_cel(image, LeftActorCel, One, 0, elapsed);
    advance_cel(image, RightActorCel, One, 0, elapsed);
    if ((I32(RightActorX) & -One) == I32(RightActorGoal))
        I32(PhaseState + 16) = 1;
    hold(image, 4, elapsed);
    return I32(PhaseState + 16) == 2;
}

static int moving_smile(BigiImage image, int elapsed)
{
    for (int i = 0; i < elapsed; ++i) {
        I32(SmileX) += min((I32(SmileGoalX) - I32(SmileX)) / 32, 7 * One);
        I32(SmileY) += max((I32(SmileGoalY) - I32(SmileY)) / 16, -7 * One);
    }
    if ((I32(SmileX) & -One) == I32(SmileGoalX) ||
        (I32(SmileY) & -One) == I32(SmileGoalY)) {
        if (I32(PhaseTime + 20) <= 8 && I32(SmileFlash) != 1) {
            I32(SmileFlash) = 1;
            U8(FadeStep) = 8;
            I32(PaletteStart) = 0;
            I32(PaletteCount) = 256;
        }
        I32(PhaseState + 20) = 1;
    }
    I32(FrameX) = I32(RearX) = I32(SmileX) >> 16;
    I32(FrameY) = I32(RearY) = I32(SmileY) >> 16;
    unsigned cel = 9 + (I32(SmileCel) >> 16);
    bigi_draw_layers(image, cel, cel);
    advance_cel(image, SmileCel, 2 * One, One, elapsed);
    hold(image, 5, elapsed);
    return I32(PhaseState + 20) == 2;
}

static int title_logo(BigiImage image, int elapsed)
{
    if (I32(TitleFlashState) == 1) {
        if (!I32(Flash)) {
            I32(TitleFlashState) = 2;
            I32(Flash) = 1;
            U8(FadeStep) = 2;
        }
    } else if (I32(TitleFlashState) != 2 && countdown(image, TitleFlashTime, elapsed)) {
        I32(TitleFlashTime) = 0;
        I32(TitleFlashState) = 1;
        I32(Flash) = 2;
        U8(FadeStep) = 8;
    }
    int cx = I32(LogoX) >> 16, cy = I32(LogoY) >> 16;
    unsigned hw = (unsigned)I32(LogoW) >> 17, hh = (unsigned)I32(LogoH) >> 17;
    bigi_draw_zoom(image, cx - hw, cy - hh, cx + hw, cy + hh,
                   POINTER(TitleRaw) + 800, I32(TitleWidth), I32(TitleHeight));
    unsigned mask = 128 - (I32(LogoZoom) >> 16);
    if (!I32(PartialFlash) && I32(TintState) < 2)
        I32(TintState) = 2;
    uint8_t *background = DATA(Backdrop);
    if (I32(TintState) >= 2) {
        background = POINTER(LastBackdropRaw) + 800;
        I32(TintState) = 3;
    }
    bigi_draw_mask(image, FIELD(const int16_t *, LogoMasks + 4 * mask), background, 320);
    I32(LogoZoom) += I32(LogoRate) * elapsed;
    if (I32(LogoZoom) > I32(LogoLimit)) {
        I32(LogoZoom) = I32(LogoLimit);
        I32(PhaseState + 24) = 1;
    }
    logo_size(image);
    I32(LogoY) = min(I32(LogoGoalY), I32(LogoY) + I32(LogoVelocity) * elapsed);
    hold(image, 6, elapsed);
    return I32(PhaseState + 24) == 2;
}

static void finish(BigiImage image, int skip)
{
    I32(SentSkip) = skip;
    if (skip)
        bigi_blank_display(image);
    bigi_write_handoff();
    U8(SceneExit) = 1;
    U8(SceneRunning) = 0;
}

void bigi_scene_tick(BigiImage image)
{
    if (!(U8(Key) & 0x80) || (I32(GripActive) == 1 && (I32(GripButtons) & 0xfff)) || U8(Button)) {
        finish(image, 1);
        return;
    }
    bigi_scene_fades(image);
    present(image);
    int elapsed = I32(Elapsed), phase = I32(Phase), done;
    switch (phase) {
    case 0: done = opening(image, elapsed); break;
    case 1: done = moving_actor(image, elapsed); break;
    case 2: done = zoom_actor(image, elapsed); break;
    case 3: done = receding_actor(image, elapsed); break;
    case 4: done = moving_pair(image, elapsed); break;
    case 5: done = moving_smile(image, elapsed); break;
    case 6: done = title_logo(image, elapsed); break;
    default: finish(image, 0); return;
    }
    if (!done) {
        if (phase < 6)
            I32(WaitLatch) = 0;
        return;
    }
    if (phase == 6) {
        finish(image, 0);
        return;
    }
    I32(Phase) = phase + 1;
    switch (phase + 1) {
    case 1: enter_actor(image); break;
    case 2: enter_zoom(image); break;
    case 3: enter_recede(image); break;
    case 4: enter_pair(image); break;
    case 5: enter_smile(image); break;
    case 6: enter_logo(image); break;
    }
}
