#define _POSIX_C_SOURCE 200809L
#include "module_abi.h"
#include "scene_ids.h"

#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>

struct test_host {
    const char *asset_root;
    const char *save_root;
    wrf_key_event queue[256];
    unsigned q_head;
    unsigned q_tail;
    uint32_t last_track;
    uint32_t last_vol;
    int tracks_started;
    int tracks_stopped;
    int write_count;
    uint32_t effect_volume;
    int moves, selects; /* menu effects 33 and 34 */
    int engine_starts;
    int hide_asset_cfg;
};

static void mkdirs_for(const char *path)
{
    char buf[512];
    snprintf(buf, sizeof(buf), "%s", path);
    for (char *p = buf + 1; *p; ++p) {
        if (*p == '/') {
            *p = '\0';
            mkdir(buf, 0755);
            *p = '/';
        }
    }
}

static int32_t host_read(void *ctx, const char *path, uint64_t offset, uint8_t *out,
                         uint32_t cap, uint32_t *got)
{
    struct test_host *h = ctx;
    *got = 0;
    char full[512];
    snprintf(full, sizeof(full), "%s/%s", h->save_root, path);
    FILE *f = fopen(full, "rb");
    if (!f) {
        if (h->hide_asset_cfg && !strcmp(path, "data/SETUP/SETUP.CFG")) return -2;
        snprintf(full, sizeof(full), "%s/%s", h->asset_root, path);
        f = fopen(full, "rb");
        if (!f) return -2;
    }
    if (fseeko(f, (off_t)offset, SEEK_SET) != 0) {
        fclose(f);
        return -1;
    }
    size_t n = cap ? fread(out, 1, cap, f) : 0;
    fclose(f);
    *got = (uint32_t)n;
    return 0;
}

static int32_t host_write(void *ctx, const char *path, const uint8_t *data, uint32_t size)
{
    struct test_host *h = ctx;
    char full[512];
    snprintf(full, sizeof(full), "%s/%s", h->save_root, path);
    mkdirs_for(full);
    FILE *f = fopen(full, "wb");
    if (!f) return -1;
    size_t n = fwrite(data, 1, size, f);
    fclose(f);
    ++h->write_count;
    return n == size ? 0 : -1;
}

static int32_t host_present(void *ctx, const uint8_t *idx, const uint8_t *pal)
{
    (void)ctx; (void)idx; (void)pal;
    return 0;
}

static int32_t host_poll(void *ctx, wrf_key_event *ev)
{
    struct test_host *h = ctx;
    if (h->q_head == h->q_tail) {
        ev->key = WRF_KEY_NONE;
        ev->pressed = 0;
        return 0;
    }
    *ev = h->queue[h->q_head % 256];
    ++h->q_head;
    return 0;
}

static int32_t host_submit(void *ctx, uint32_t r, const uint8_t *s, uint32_t c)
{
    (void)ctx; (void)r; (void)s; (void)c;
    return 0;
}

static int32_t host_track(void *ctx, uint32_t track, uint32_t vol)
{
    struct test_host *h = ctx;
    h->last_track = track;
    h->last_vol = vol;
    if (track > 0)
        ++h->tracks_started;
    else
        ++h->tracks_stopped;
    return 0;
}

static int32_t host_engine(void *ctx, uint32_t s, uint32_t t)
{
    (void)s; (void)t;
    ++((struct test_host *)ctx)->engine_starts;
    return 0;
}

static int32_t host_effect(void *ctx, uint32_t i)
{
    struct test_host *h = ctx;
    h->moves += i == 33;
    h->selects += i == 34;
    return 0;
}

static int32_t host_effect_volume(void *ctx, uint32_t percent)
{
    ((struct test_host *)ctx)->effect_volume = percent;
    return 0;
}

static void tap(struct test_host *h, wrf_key k)
{
    h->queue[h->q_tail % 256] = (wrf_key_event){k, 1};
    ++h->q_tail;
    h->queue[h->q_tail % 256] = (wrf_key_event){k, 0};
    ++h->q_tail;
}

static wrf_result_v2 step(const wrf_scene_v3 *sc, void *inst, const wrf_host_v2 *host,
                          wrf_state_v2 *st, int max_ticks, int *out_ticks);

static void tap_front(const wrf_scene_v3 *sc, void *inst, const wrf_host_v2 *host,
                      wrf_state_v2 *st, struct test_host *h, wrf_key k)
{
    tap(h, k);
    step(sc, inst, host, st, 2, NULL);
}

static void reset_cfg(struct test_host *h)
{
    uint8_t cfg[68] = {
        11, 0, 32, 2, 7, 1, 34, 86, 0, 64, 255, 4, 100,
        72, 80, 75, 77, 28, 54,
        [21] = 72, [22] = 80, [23] = 75, [24] = 77, [25] = 28, [26] = 54,
        [45] = 4, [47] = 8, [49] = 1, [51] = 2, [53] = 16, [55] = 32,
        [59] = 0, [60] = 2, [61] = 3, [62] = 1, [63] = 1, [64] = 1, [65] = 1,
        [66] = 0, [67] = 0
    };
    host_write(h, "data/SETUP/SETUP.CFG", cfg, sizeof(cfg));
    h->write_count = 0;
}

static wrf_result_v2 step(const wrf_scene_v3 *sc, void *inst, const wrf_host_v2 *host,
                          wrf_state_v2 *st, int max_ticks, int *out_ticks)
{
    wrf_result_v2 res = {WRF_CONTINUE, 0};
    int i = 0;
    for (; i < max_ticks; ++i) {
        if (sc->update(inst, host, st, &res) != 0) {
            fprintf(stderr, "front update failed at tick %d\n", i);
            exit(1);
        }
        if (res.action != WRF_CONTINUE)
            break;
    }
    if (out_ticks)
        *out_ticks = i + (res.action != WRF_CONTINUE ? 1 : 0);
    return res;
}

#define CHECK(cond, msg) do { \
    if (!(cond)) { \
        fprintf(stderr, "FAIL: %s (%s:%d)\n", msg, __FILE__, __LINE__); \
        return 1; \
    } \
} while (0)

int main(int argc, char **argv)
{
    if (argc < 3) {
        fprintf(stderr, "usage: %s <install_root> <save_tmp_root>\n", argv[0]);
        return 2;
    }
    const char *install_root = argv[1];
    const char *save_root = argv[2];

    char so_path[512];
    snprintf(so_path, sizeof(so_path), "%s/modules/front.so", install_root);
    void *lib = dlopen(so_path, RTLD_NOW);
    CHECK(lib != NULL, "dlopen front.so");
    const wrf_scene_v3 *(*get_scene)(void) = NULL;
    void *sym = dlsym(lib, "wrf_get_scene");
    memcpy(&get_scene, &sym, sizeof(get_scene));
    const wrf_scene_v3 *sc = get_scene();

    struct test_host th = {0};
    th.asset_root = install_root;
    th.save_root = save_root;
    const wrf_host_with_effect_volume full_host = {{{
        WRF_SCENE_ABI_V3, sizeof(full_host), &th,
        host_read, host_present, host_poll, host_submit, host_write,
        host_track, host_engine, host_effect
    }, {0}}, host_effect_volume};
#define host (full_host.base.base)

    wrf_state_v2 st;
    void *inst = NULL;
    wrf_result_v2 res;
    int ran = 0;

    /* Reject malformed saves at boot, before START can hand them to selection. */
    uint8_t malformed[69] = {11};
    const unsigned sizes[] = {0, 67, 69, 68};
    for (unsigned i = 0; i < sizeof(sizes) / sizeof(sizes[0]); ++i) {
        malformed[0] = sizes[i] == 68 ? 12 : 11;
        CHECK(host_write(&th, "data/SETUP/SETUP.CFG", malformed, sizes[i]) == 0, "write invalid config");
        th.write_count = 0;
        memset(&st, 0, sizeof(st));
        st.skip_setup = 1;
        CHECK(sc->enter(&host, &st, WRF_SCENE_SETUP, &inst) != 0 && !inst && th.write_count == 0,
              "bad SETUP.CFG size/version must fail without overwriting the save");
    }

    /* T08: FADE natural + key skip, SPLIT natural + key skip */
    reset_cfg(&th);
    memset(&st, 0, sizeof(st));
    th.q_head = th.q_tail = 0;
    CHECK(sc->enter(&host, &st, WRF_SCENE_FADE, &inst) == 0, "enter FADE natural");
    res = step(sc, inst, &host, &st, 700, &ran);
    CHECK(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_SPLIT && ran == 542,
          "FADE natural completes LOGO0+LOGO1 -> SPLIT");
    sc->leave(inst, &host, &st);

    const wrf_key skips[3] = {WRF_KEY_ENTER, WRF_KEY_SPACE, WRF_KEY_ESCAPE};
    for (unsigned ki = 0; ki < 3; ++ki) {
        wrf_key k = skips[ki];
        th.q_head = th.q_tail = 0;
        CHECK(sc->enter(&host, &st, WRF_SCENE_FADE, &inst) == 0, "enter FADE skip");
        tap(&th, k);
        step(sc, inst, &host, &st, 1, NULL);
        tap(&th, k);
        res = step(sc, inst, &host, &st, 5, NULL);
        CHECK(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_SPLIT, "FADE skip -> SPLIT");
        sc->leave(inst, &host, &st);
    }

    th.q_head = th.q_tail = 0;
    CHECK(sc->enter(&host, &st, WRF_SCENE_SPLIT, &inst) == 0, "enter SPLIT natural");
    res = step(sc, inst, &host, &st, 400, &ran);
    CHECK(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_BIGI, "SPLIT natural -> BIGI");
    sc->leave(inst, &host, &st);

    th.q_head = th.q_tail = 0;
    CHECK(sc->enter(&host, &st, WRF_SCENE_SPLIT, &inst) == 0, "enter SPLIT skip");
    step(sc, inst, &host, &st, 10, NULL);
    tap(&th, WRF_KEY_SPACE);
    res = step(sc, inst, &host, &st, 100, NULL);
    CHECK(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_BIGI, "SPLIT skip -> BIGI");
    sc->leave(inst, &host, &st);
    printf("[PASS] T08 (FADE natural + 3 key skips, SPLIT natural + key skip -> BIGI)\n");

    /* T07: BIGI natural completion (7 phases, track 19 start/stop) + key skips */
    memset(&st, 0, sizeof(st));
    th.q_head = th.q_tail = 0;
    th.tracks_started = th.tracks_stopped = 0;
    CHECK(sc->enter(&host, &st, WRF_SCENE_BIGI, &inst) == 0, "enter BIGI natural");
    CHECK(th.tracks_started == 1 && th.last_track == 19, "BIGI starts track 19");
    res = step(sc, inst, &host, &st, 5000, &ran);
    CHECK(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_START && st.fade_in_menu == 0,
          "BIGI natural finishes -> START (fade_in_menu=0)");
    sc->leave(inst, &host, &st);
    CHECK(th.tracks_stopped >= 1 && th.last_track == 0, "BIGI stops track on leave");

    for (unsigned ki = 0; ki < 3; ++ki) {
        wrf_key k = skips[ki];
        memset(&st, 0, sizeof(st));
        th.q_head = th.q_tail = 0;
        CHECK(sc->enter(&host, &st, WRF_SCENE_BIGI, &inst) == 0, "enter BIGI skip");
        step(sc, inst, &host, &st, 10, NULL);
        tap(&th, k);
        res = step(sc, inst, &host, &st, 5, NULL);
        CHECK(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_START && st.fade_in_menu == 1,
              "BIGI skip -> START (fade_in_menu=1)");
        sc->leave(inst, &host, &st);
    }
    printf("[PASS] T07 (BIGI 7-phase natural completion + key skips + audio start/stop)\n");

    /* A missing SETUP.CFG is recreated with SFX and music on. */
    {
        char missing[512];
        uint8_t created[68];
        uint32_t size = 0;
        snprintf(missing, sizeof(missing), "%s/data/SETUP/SETUP.CFG", save_root);
        CHECK(remove(missing) == 0, "remove SETUP.CFG");
        th.hide_asset_cfg = 1;
        th.last_vol = th.effect_volume = 0;
        CHECK(sc->enter(&host, &st, WRF_SCENE_BIGI, &inst) == 0, "enter BIGI without SETUP.CFG");
        CHECK(th.last_vol == 255 && th.effect_volume == 100, "defaults play music and SFX at full level");
        sc->leave(inst, &host, &st);
        CHECK(host_read(&th, "data/SETUP/SETUP.CFG", 0, created, 68, &size) == 0 && size == 68, "read created cfg");
        CHECK(created[1] && created[11] && created[12] == 100 && created[10] == 255 && created[43] == 0,
              "default SETUP.CFG has SFX and music on");
        th.hide_asset_cfg = 0;
    }

    /* T09: SETUP Language (FRENCH.LNG), Keyboard (BE.KB), Sound, Graphics, Save vs Cancel, Reload */
    reset_cfg(&th);
    memset(&st, 0, sizeof(st));
    th.q_head = th.q_tail = 0;
    CHECK(sc->enter(&host, &st, WRF_SCENE_SETUP, &inst) == 0, "enter SETUP save run");

    /* Toggle Language -> French (ROOT row 3 -> Down -> Enter) */
    for (int i = 0; i < 3; ++i) tap_front(sc, inst, &host, &st, &th, WRF_KEY_DOWN);
    tap_front(sc, inst, &host, &st, &th, WRF_KEY_ENTER);
    tap_front(sc, inst, &host, &st, &th, WRF_KEY_DOWN); /* French */
    tap_front(sc, inst, &host, &st, &th, WRF_KEY_ENTER);

    /* Toggle Keyboard -> BE.KB (ROOT row 4 -> Down from row 3 -> Enter -> Down -> Enter) */
    tap_front(sc, inst, &host, &st, &th, WRF_KEY_DOWN);
    tap_front(sc, inst, &host, &st, &th, WRF_KEY_ENTER);
    tap_front(sc, inst, &host, &st, &th, WRF_KEY_DOWN); /* BE */
    tap_front(sc, inst, &host, &st, &th, WRF_KEY_ENTER);

    /* Sound: SFX on, level 100 -> 80, music off. The disabled music level is skipped. */
    for (int i = 0; i < 3; ++i) tap_front(sc, inst, &host, &st, &th, WRF_KEY_DOWN); /* 4 -> 5 -> 6 -> 0 */
    tap_front(sc, inst, &host, &st, &th, WRF_KEY_ENTER); /* enters SOUND on SFX, which starts off */
    CHECK(th.moves == 0 && th.selects == 0, "SETUP is silent while SFX is off");
    th.engine_starts = th.tracks_started = 0;
    tap_front(sc, inst, &host, &st, &th, WRF_KEY_ENTER); /* SFX on */
    CHECK(th.selects == 1, "switching SFX on plays the select sound");
    CHECK(th.engine_starts == 0, "the SFX switch is silent");
    tap_front(sc, inst, &host, &st, &th, WRF_KEY_DOWN);  /* SFX level */
    CHECK(th.engine_starts == 1 && th.effect_volume == 100, "SFX level row starts the engine");
    tap_front(sc, inst, &host, &st, &th, WRF_KEY_RIGHT); /* already at the top */
    for (int i = 0; i < 2; ++i) tap_front(sc, inst, &host, &st, &th, WRF_KEY_LEFT);
    CHECK(th.engine_starts == 1 && th.effect_volume == 80, "the running engine follows the SFX level");
    CHECK(th.moves == 1 && th.selects == 1, "changing the level plays only the sample");
    th.tracks_stopped = 0;
    tap_front(sc, inst, &host, &st, &th, WRF_KEY_DOWN);  /* MUSIC */
    CHECK(th.tracks_stopped == 1 && th.tracks_started == 0, "leaving the SFX level stops the engine");
    tap_front(sc, inst, &host, &st, &th, WRF_KEY_DOWN);  /* music level */
    CHECK(th.last_track == 12 && th.last_vol == 255, "music level row starts the music");
    tap_front(sc, inst, &host, &st, &th, WRF_KEY_LEFT);
    CHECK(th.last_track == 12 && th.last_vol == 230, "music follows the level");
    tap_front(sc, inst, &host, &st, &th, WRF_KEY_RIGHT);
    tap_front(sc, inst, &host, &st, &th, WRF_KEY_UP);    /* MUSIC */
    CHECK(th.last_track == 0, "leaving the music level stops the music");
    tap_front(sc, inst, &host, &st, &th, WRF_KEY_RIGHT); /* music off */
    tap_front(sc, inst, &host, &st, &th, WRF_KEY_DOWN);  /* skips the level -> Accept */
    CHECK(th.last_track == 0 && th.engine_starts == 1, "Accept row has no sample");
    CHECK(th.moves == 5 && th.selects == 2, "SOUND rows play the move and select sounds");
    th.moves = th.selects = 0;
    tap_front(sc, inst, &host, &st, &th, WRF_KEY_ENTER);

    /* Modify Graphics -> row 2 -> toggle row 3 (cfg[62]) -> Done (row 6) */
    for (int i = 0; i < 2; ++i) tap_front(sc, inst, &host, &st, &th, WRF_KEY_DOWN); /* row 0 -> 2 (GRAPHICS) */
    tap_front(sc, inst, &host, &st, &th, WRF_KEY_ENTER);
    for (int i = 0; i < 3; ++i) tap_front(sc, inst, &host, &st, &th, WRF_KEY_DOWN); /* row 3 toggle */
    tap_front(sc, inst, &host, &st, &th, WRF_KEY_ENTER);
    for (int i = 0; i < 3; ++i) tap_front(sc, inst, &host, &st, &th, WRF_KEY_DOWN); /* row 6 Done */
    tap_front(sc, inst, &host, &st, &th, WRF_KEY_ENTER);

    CHECK(th.moves == 8 && th.selects == 4, "Accept and the GRAPHICS page play the menu sounds");

    /* Save on ROOT (row 2 -> 5 -> Enter) */
    for (int i = 0; i < 3; ++i) tap_front(sc, inst, &host, &st, &th, WRF_KEY_DOWN);
    tap(&th, WRF_KEY_ENTER);
    res = step(sc, inst, &host, &st, 5, NULL);
    CHECK(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_START && th.write_count == 1,
          "SETUP Save wrote SETUP.CFG and transitions -> START");
    sc->leave(inst, &host, &st);

    uint8_t saved_cfg[68];
    uint32_t rd = 0;
    CHECK(host_read(&th, "data/SETUP/SETUP.CFG", 0, saved_cfg, 68, &rd) == 0 && rd == 68, "read saved cfg");
    CHECK(saved_cfg[66] == 1 && saved_cfg[67] == 1 && saved_cfg[62] == 0,
          "SETUP.CFG persisted French (66=1), BE.KB (67=1), Graphics toggle");
    CHECK(saved_cfg[1] == 33 && saved_cfg[11] == 8 && saved_cfg[12] == 80, "SFX on at 80%");
    CHECK(saved_cfg[43] == 1 && saved_cfg[10] == 255, "music off keeps its stored level");

    /* The next scenes receive the saved levels. */
    CHECK(sc->enter(&host, &st, WRF_SCENE_BIGI, &inst) == 0, "enter BIGI with music off");
    CHECK(th.last_vol == 0 && th.effect_volume == 80, "BIGI applies music off and SFX 80%");
    sc->leave(inst, &host, &st);

    /* With both sounds off, both levels are skipped. */
    th.write_count = 0;
    th.q_head = th.q_tail = 0;
    CHECK(sc->enter(&host, &st, WRF_SCENE_SETUP, &inst) == 0, "re-enter SETUP for SFX off");
    tap_front(sc, inst, &host, &st, &th, WRF_KEY_ENTER); /* SOUND */
    tap_front(sc, inst, &host, &st, &th, WRF_KEY_LEFT);  /* SFX off */
    for (int i = 0; i < 2; ++i) tap_front(sc, inst, &host, &st, &th, WRF_KEY_DOWN); /* MUSIC -> Accept */
    tap_front(sc, inst, &host, &st, &th, WRF_KEY_ENTER);
    for (int i = 0; i < 5; ++i) tap_front(sc, inst, &host, &st, &th, WRF_KEY_DOWN); /* Save */
    tap(&th, WRF_KEY_ENTER);
    res = step(sc, inst, &host, &st, 5, NULL);
    CHECK(res.action == WRF_RELOAD && th.write_count == 1, "save SFX off");
    sc->leave(inst, &host, &st);
    CHECK(host_read(&th, "data/SETUP/SETUP.CFG", 0, saved_cfg, 68, &rd) == 0 && rd == 68, "read SFX off cfg");
    CHECK(saved_cfg[11] == 0 && saved_cfg[12] == 80 && saved_cfg[43] == 1, "SFX off keeps its stored level");

    /* Re-enter SETUP with French + BE.KB -> verify clean load, then Cancel -> verify unchanged */
    th.write_count = 0;
    th.q_head = th.q_tail = 0;
    CHECK(sc->enter(&host, &st, WRF_SCENE_SETUP, &inst) == 0, "re-enter SETUP with FRENCH.LNG + BE.KB");
    /* Change Language back in memory then Cancel (ROOT row 6) */
    for (int i = 0; i < 3; ++i) tap_front(sc, inst, &host, &st, &th, WRF_KEY_DOWN);
    tap_front(sc, inst, &host, &st, &th, WRF_KEY_ENTER);
    tap_front(sc, inst, &host, &st, &th, WRF_KEY_DOWN);
    tap_front(sc, inst, &host, &st, &th, WRF_KEY_ENTER);
    for (int i = 0; i < 3; ++i) tap_front(sc, inst, &host, &st, &th, WRF_KEY_DOWN); /* row 3 -> 6 Cancel */
    tap(&th, WRF_KEY_ENTER);
    res = step(sc, inst, &host, &st, 5, NULL);
    CHECK(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_START && th.write_count == 0,
          "SETUP Cancel did NOT write SETUP.CFG");
    sc->leave(inst, &host, &st);

    uint8_t after_cancel[68];
    CHECK(host_read(&th, "data/SETUP/SETUP.CFG", 0, after_cancel, 68, &rd) == 0, "read after cancel");
    CHECK(memcmp(saved_cfg, after_cancel, 68) == 0, "Cancel kept saved SETUP.CFG intact");
    printf("[PASS] T09 (SETUP French/BE.KB/Sound/Graphics Save + Reload + Cancel invariance)\n");

    /* Move A from Jump to Accelerate, then to Brake. Leave both previous rows empty. */
    th.q_head = th.q_tail = 0;
    CHECK(sc->enter(&host, &st, WRF_SCENE_SETUP, &inst) == 0, "enter SETUP for joystick");
    const wrf_key remap[] = {
        WRF_PAD_DOWN, WRF_PAD_A, WRF_PAD_DOWN, WRF_PAD_A,
        WRF_PAD_A, WRF_PAD_DOWN, WRF_KEY_C, WRF_PAD_A,
        WRF_PAD_DOWN, WRF_PAD_A, WRF_PAD_A,
        WRF_PAD_A, WRF_PAD_START, WRF_PAD_LB,
        WRF_PAD_DOWN, WRF_PAD_A, WRF_PAD_BACK, WRF_PAD_RB,
        WRF_PAD_DOWN, WRF_PAD_A, WRF_PAD_B, WRF_PAD_B,
        WRF_PAD_DOWN, WRF_PAD_A, /* Rumble off */
        WRF_PAD_DOWN, WRF_PAD_A, WRF_PAD_DOWN, WRF_PAD_A,
        WRF_PAD_UP, WRF_PAD_UP, WRF_PAD_UP, WRF_PAD_A
    };
    for (unsigned i = 0; i < sizeof(remap) / sizeof(remap[0]); ++i) tap(&th, remap[i]);
    res = step(sc, inst, &host, &st, 40, NULL);
    CHECK(res.action == WRF_RELOAD && th.write_count == 1, "save four joystick actions");
    sc->leave(inst, &host, &st);
    saved_cfg[29] = 0xff;
    saved_cfg[30] = WRF_PAD_A;
    saved_cfg[31] = 0xff;
    saved_cfg[32] = WRF_PAD_B;
    saved_cfg[44] = 1;
    CHECK(host_read(&th, "data/SETUP/SETUP.CFG", 0, after_cancel, 68, &rd) == 0 &&
          rd == 68 && memcmp(saved_cfg, after_cancel, 68) == 0,
          "moving buttons and disabling rumble leave other settings unchanged");

    th.q_head = th.q_tail = 0;
    CHECK(sc->enter(&host, &st, WRF_SCENE_SETUP, &inst) == 0, "reopen joystick settings");
    const wrf_key cancel_pad[] = {
        WRF_KEY_DOWN, WRF_KEY_ENTER, WRF_KEY_DOWN, WRF_KEY_ENTER,
        WRF_KEY_ENTER, WRF_PAD_LB,
        WRF_PAD_DOWN, WRF_PAD_DOWN, WRF_PAD_DOWN, WRF_PAD_DOWN, WRF_PAD_RIGHT, WRF_PAD_START,
        WRF_PAD_DOWN, WRF_PAD_A, WRF_PAD_UP, WRF_PAD_UP, WRF_PAD_UP, WRF_PAD_A
    };
    for (unsigned i = 0; i < sizeof(cancel_pad) / sizeof(cancel_pad[0]); ++i) tap(&th, cancel_pad[i]);
    res = step(sc, inst, &host, &st, 30, NULL);
    CHECK(res.action == WRF_RELOAD && th.write_count == 2, "save after cancelling joystick submenu");
    sc->leave(inst, &host, &st);
    CHECK(host_read(&th, "data/SETUP/SETUP.CFG", 0, after_cancel, 68, &rd) == 0 &&
          rd == 68 && memcmp(saved_cfg, after_cancel, 68) == 0, "Start restores the saved unbound rows and rumble setting");

    const wrf_key invalid[] = {WRF_PAD_START, WRF_PAD_BACK, WRF_PAD_A};
    for (unsigned i = 0; i < sizeof(invalid) / sizeof(invalid[0]); ++i) {
        saved_cfg[29] = invalid[i];
        CHECK(host_write(&th, "data/SETUP/SETUP.CFG", saved_cfg, 68) == 0, "write invalid pad map");
        th.write_count = 0;
        CHECK(sc->enter(&host, &st, WRF_SCENE_SETUP, &inst) != 0 && !inst && !th.write_count,
              "reject reserved or duplicate pad buttons without overwriting the save");
    }
    printf("[PASS] T09 (joystick capture, unbound rows, rumble, Start/Back cancellation and persistence)\n");

    dlclose(lib);
    return 0;
}
