#define _POSIX_C_SOURCE 200809L
#include "module_abi.h"
#include "scene_ids.h"

#include <dlfcn.h>
#include <errno.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>
#include <zlib.h>

#define WIDTH 320
#define HEIGHT 200

struct test_host {
    const char *asset_root;
    const char *save_root;
    const char *unreadable; /* a file that exists but cannot be read */
    uint8_t frame[WIDTH * HEIGHT];
    uint8_t palette[768];
    int has_frame;
    wrf_key_event queue[64];
    unsigned q_head;
    unsigned q_tail;
};

static uint32_t get_le32(const uint8_t *p)
{
    return (uint32_t)p[0] | ((uint32_t)p[1] << 8) | ((uint32_t)p[2] << 16) | ((uint32_t)p[3] << 24);
}

static void be32(uint8_t *out, uint32_t v)
{
    out[0] = (uint8_t)(v >> 24);
    out[1] = (uint8_t)(v >> 16);
    out[2] = (uint8_t)(v >> 8);
    out[3] = (uint8_t)v;
}

static uint32_t crc_buf(const uint8_t *data, size_t len)
{
    return (uint32_t)crc32(0L, data, (uInt)len);
}

static int write_chunk(FILE *f, const char tag[4], const uint8_t *data, uint32_t len)
{
    uint8_t len_be[4];
    be32(len_be, len);
    uint8_t crc_hdr[4];
    uint32_t c = (uint32_t)crc32(0L, (const Bytef *)tag, 4);
    if (len && data)
        c = (uint32_t)crc32(c, data, (uInt)len);
    be32(crc_hdr, c);
    if (fwrite(len_be, 1, 4, f) != 4) return -1;
    if (fwrite(tag, 1, 4, f) != 4) return -1;
    if (len && data && fwrite(data, 1, len, f) != len) return -1;
    if (fwrite(crc_hdr, 1, 4, f) != 4) return -1;
    return 0;
}

static int save_png(const char *path, const uint8_t frame[WIDTH * HEIGHT], const uint8_t pal[768])
{
    static const uint8_t sig[8] = {137, 80, 78, 71, 13, 10, 26, 10};
    FILE *f = fopen(path, "wb");
    if (!f) return -1;
    fwrite(sig, 1, 8, f);
    uint8_t ihdr[13];
    be32(ihdr, WIDTH);
    be32(ihdr + 4, HEIGHT);
    ihdr[8] = 8;
    ihdr[9] = 3;
    ihdr[10] = 0;
    ihdr[11] = 0;
    ihdr[12] = 0;
    write_chunk(f, "IHDR", ihdr, 13);
    write_chunk(f, "PLTE", pal, 768);

    size_t raw_len = HEIGHT * (1 + WIDTH);
    uint8_t *raw = malloc(raw_len);
    for (int y = 0; y < HEIGHT; ++y) {
        raw[y * (WIDTH + 1)] = 0;
        memcpy(raw + y * (WIDTH + 1) + 1, frame + y * WIDTH, WIDTH);
    }
    uLongf z_len = compressBound((uLong)raw_len);
    uint8_t *zbuf = malloc(z_len);
    compress2(zbuf, &z_len, raw, (uLong)raw_len, 6);
    write_chunk(f, "IDAT", zbuf, (uint32_t)z_len);
    write_chunk(f, "IEND", NULL, 0);
    free(raw);
    free(zbuf);
    fclose(f);
    (void)crc_buf;
    return 0;
}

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
                         uint32_t capacity, uint32_t *bytes_read)
{
    struct test_host *h = ctx;
    *bytes_read = 0;
    if (h->unreadable && !strcmp(path, h->unreadable))
        return -1;
    char full[512];
    snprintf(full, sizeof(full), "%s/%s", h->save_root, path);
    FILE *f = fopen(full, "rb");
    if (!f) {
        snprintf(full, sizeof(full), "%s/%s", h->asset_root, path);
        f = fopen(full, "rb");
        if (!f)
            return -2;
    }
    if (fseeko(f, (off_t)offset, SEEK_SET) != 0) {
        fclose(f);
        return -1;
    }
    size_t n = capacity ? fread(out, 1, capacity, f) : 0;
    fclose(f);
    *bytes_read = (uint32_t)n;
    return 0;
}

static int32_t host_write(void *ctx, const char *path, const uint8_t *data, uint32_t size)
{
    struct test_host *h = ctx;
    char full[512];
    snprintf(full, sizeof(full), "%s/%s", h->save_root, path);
    mkdirs_for(full);
    FILE *f = fopen(full, "wb");
    if (!f)
        return -1;
    size_t n = fwrite(data, 1, size, f);
    fclose(f);
    return n == size ? 0 : -1;
}

static int32_t host_present(void *ctx, const uint8_t *idx, const uint8_t *pal)
{
    struct test_host *h = ctx;
    memcpy(h->frame, idx, sizeof(h->frame));
    memcpy(h->palette, pal, sizeof(h->palette));
    h->has_frame = 1;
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
    *ev = h->queue[h->q_head % 64];
    ++h->q_head;
    return 0;
}

static int32_t host_submit(void *ctx, uint32_t rate, const uint8_t *s, uint32_t c)
{
    (void)ctx; (void)rate; (void)s; (void)c;
    return 0;
}

static int32_t host_track(void *ctx, uint32_t tr, uint32_t vol)
{
    (void)ctx; (void)tr; (void)vol;
    return 0;
}

static int32_t host_engine(void *ctx, uint32_t spd, uint32_t thr)
{
    (void)ctx; (void)spd; (void)thr;
    return 0;
}

static int32_t host_effect(void *ctx, uint32_t inst)
{
    (void)ctx; (void)inst;
    return 0;
}

static void push_key(struct test_host *h, wrf_key key)
{
    h->queue[h->q_tail % 64] = (wrf_key_event){key, 1};
    ++h->q_tail;
    h->queue[h->q_tail % 64] = (wrf_key_event){key, 0};
    ++h->q_tail;
}

static void reset_saves(struct test_host *h, uint8_t unlock_mask)
{
    char full[512];
    snprintf(full, sizeof(full), "%s/data/HISCORE/HISCORE.DAT", h->save_root);
    unlink(full);

    uint8_t cfg[68] = {0};
    cfg[0] = 11;
    cfg[1] = 1;
    cfg[10] = 64;
    cfg[11] = 1;
    cfg[12] = 1;
    cfg[0x15] = 0x48;
    cfg[0x16] = 0x50;
    cfg[0x17] = 0x4b;
    cfg[0x18] = 0x4d;
    cfg[0x19] = 0x1c;
    cfg[0x1a] = 0x36;
    cfg[0x39] = unlock_mask;
    host_write(h, "data/SETUP/SETUP.CFG", cfg, sizeof(cfg));
}

static wrf_result_v2 step_ticks(const wrf_scene_v3 *sc, void *inst, const wrf_host_v2 *host,
                                wrf_state_v2 *st, int max_ticks)
{
    wrf_result_v2 res = {WRF_CONTINUE, 0};
    for (int i = 0; i < max_ticks; ++i) {
        if (sc->update(inst, host, st, &res) != 0) {
            fprintf(stderr, "update failed at tick %d\n", i);
            exit(1);
        }
        if (res.action != WRF_CONTINUE)
            return res;
    }
    return res;
}

#define CHECK(cond, msg) do { \
    if (!(cond)) { \
        fprintf(stderr, "FAIL: %s (%s:%d)\n", msg, __FILE__, __LINE__); \
        return 1; \
    } \
} while (0)

static void init_grid(wrf_state_v2 *st, uint32_t course, uint32_t player_drv)
{
    memset(st, 0, sizeof(*st));
    st->course = course;
    st->lap_limit = 4;
    memcpy(st->driver_name, "arm", 3);
    st->grid_ready = 1;
    unsigned pos = 0;
    for (uint32_t d = 0; d < WRF_RACER_COUNT; ++d) {
        if (d == player_drv)
            continue;
        st->grid[pos++] = (wrf_grid_entry_v2){d, 0, 0};
    }
    st->grid[7] = (wrf_grid_entry_v2){player_drv, 1, 0};
}

static int put_profile(struct test_host *th, const char *text)
{
    return host_write(th, "data/profile.ini", (const uint8_t *)text, (uint32_t)strlen(text));
}

static int profile_is(struct test_host *th, const char *expected)
{
    char text[256] = "";
    uint32_t size = 0;
    if (host_read(th, "data/profile.ini", 0, (uint8_t *)text, sizeof(text) - 1, &size))
        return 0;
    if (size != strlen(expected) || memcmp(text, expected, size)) {
        fprintf(stderr, "profile.ini:\n%s\nexpected:\n%s\n", text, expected);
        return 0;
    }
    return 1;
}

/* Finish a race in place rank (0 is first, -1 is LOSE or timeout), then press Enter on the rank page. */
static wrf_result_v2 finish(const wrf_scene_v3 *sc, struct test_host *th, const wrf_host_v2 *host, wrf_state_v2 *st,
                            uint32_t course, int rank, const char *shot, void **inst)
{
    init_grid(st, course, 0);
    st->race_result.course = course;
    st->race_result.result_ready = 1;
    st->race_result.finish_status = rank < 0 ? 2 : 1;
    int other = 0;
    for (uint32_t i = 0; i < 8; ++i) {
        wrf_race_entry_v2 *e = &st->race_result.entries[i];
        if (i < 7 && other == rank)
            ++other;
        e->driver = st->grid[i].driver;
        e->is_player = st->grid[i].is_player;
        e->finish_rank = i == 7 ? rank : other++;
        e->total_ticks = e->finish_rank < 0 ? 0 : 18000 + (uint32_t)e->finish_rank * 500;
    }
    wrf_result_v2 res = {WRF_FINISH, 0};
    th->q_head = th->q_tail = 0;
    if (sc->enter(host, st, WRF_SCENE_GOV, inst))
        return res;
    if (shot)
        save_png(shot, th->frame, th->palette);
    push_key(th, WRF_KEY_ENTER);
    return step_ticks(sc, *inst, host, st, 2);
}

/* The left edge of the ring around the chosen stage. */
static unsigned marker_x(const struct test_host *th)
{
    for (unsigned x = 0; x < 320; ++x)
        for (unsigned y = 0; y < 200; ++y)
            if (th->frame[y * 320 + x] == 48)
                return x;
    return 320;
}

/* Whether SELECT CUP starts the stage, with the cursor left on it. */
static int can_start(const wrf_scene_v3 *sc, struct test_host *th, const wrf_host_v2 *host,
                     unsigned cup, unsigned stage, const char *shot)
{
    wrf_state_v2 st = {0};
    void *inst = NULL;
    th->q_head = th->q_tail = 0;
    if (sc->enter(host, &st, WRF_SCENE_CUP, &inst))
        return -1;
    for (unsigned i = 0; i < cup; ++i)
        push_key(th, WRF_KEY_RIGHT);
    for (unsigned i = 0; i < stage; ++i)
        push_key(th, WRF_KEY_DOWN);
    step_ticks(sc, inst, host, &st, 2);
    if (shot)
        save_png(shot, th->frame, th->palette);
    push_key(th, WRF_KEY_ENTER);
    const wrf_result_v2 res = step_ticks(sc, inst, host, &st, 2);
    sc->leave(inst, host, &st);
    if (res.action == WRF_CONTINUE && !st.course)
        return 0;
    return res.next_scene == WRF_SCENE_DRIVER && st.course == cup * 4 + stage + 1 ? 1 : -1;
}

int main(int argc, char **argv)
{
    if (argc < 4) {
        fprintf(stderr, "usage: %s <install_root> <save_tmp_root> <out_dir>\n", argv[0]);
        return 2;
    }
    const char *install_root = argv[1];
    const char *save_root = argv[2];
    const char *out_dir = argv[3];

    char so_path[512];
    snprintf(so_path, sizeof(so_path), "%s/modules/selection.so", install_root);
    void *lib = dlopen(so_path, RTLD_NOW);
    CHECK(lib != NULL, dlerror());
    const wrf_scene_v3 *(*get_scene)(void) = NULL;
    void *sym = dlsym(lib, "wrf_get_scene");
    memcpy(&get_scene, &sym, sizeof(get_scene));
    CHECK(get_scene != NULL, "dlsym wrf_get_scene");
    const wrf_scene_v3 *sc = get_scene();
    CHECK(sc && sc->abi_version == WRF_SCENE_ABI_V3, "ABI match");

    struct test_host th = {0};
    th.asset_root = install_root;
    th.save_root = save_root;
    wrf_host_v2 host = {
        WRF_SCENE_ABI_V3, sizeof(wrf_host_v2), &th,
        host_read, host_present, host_poll, host_submit, host_write,
        host_track, host_engine, host_effect
    };

    char png_path[512];

    /* 1. Test HISORT (Top-3 & Best Lap + c2 timeout total_ticks=0, best_lap>0) */
    reset_saves(&th, 0x00);
    wrf_state_v2 st;
    init_grid(&st, WRF_COURSE_SCOTLAND, 0);
    st.race_result.course = WRF_COURSE_SCOTLAND;
    st.race_result.result_ready = 1;
    st.race_result.finish_status = 1;
    for (uint32_t i = 0; i < 8; ++i) {
        st.race_result.entries[i].driver = st.grid[i].driver;
        st.race_result.entries[i].is_player = st.grid[i].is_player;
        st.race_result.entries[i].finish_rank = (i == 7) ? 0 : (int32_t)(i + 1);
        st.race_result.entries[i].total_ticks = (i == 7) ? 18000 : (20500 + i * 1500);
        st.race_result.entries[i].best_lap_ticks = (i == 7) ? 4200 : (4800 + i * 200);
    }

    void *inst = NULL;
    CHECK(sc->enter(&host, &st, WRF_SCENE_HISORT, &inst) == 0, "enter HISORT A");
    wrf_result_v2 res = step_ticks(sc, inst, &host, &st, 5);
    CHECK(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_GOV, "HISORT -> GOV");
    sc->leave(inst, &host, &st);

    uint8_t hi[512];
    uint32_t rd = 0;
    CHECK(host_read(&th, "data/HISCORE/HISCORE.DAT", 0, hi, 512, &rd) == 0 && rd == 512, "read HISCORE A");
    CHECK(hi[0] == 0 && memcmp(hi + 1, "arm", 3) == 0 && get_le32(hi + 4) == 18000, "slot0 player 18000");
    CHECK(get_le32(hi + 12) == 20500, "slot1 AI 20500");
    CHECK(memcmp(hi + 17, "gin", 3) == 0 && get_le32(hi + 20) == 21000, "slot2 default gin 21000");
    CHECK(hi[24] == 0 && memcmp(hi + 25, "arm", 3) == 0 && get_le32(hi + 28) == 4200, "slot3 best_lap 4200");

    /* c2 timeout: total_ticks=0, finish_rank=-1, best_lap_ticks=3900 */
    st.race_result.finish_status = 2;
    st.race_result.entries[7].finish_rank = -1;
    st.race_result.entries[7].total_ticks = 0;
    st.race_result.entries[7].best_lap_ticks = 3900;
    for (int i = 0; i < 7; ++i) {
        st.race_result.entries[i].finish_rank = -1;
        st.race_result.entries[i].total_ticks = 0;
        st.race_result.entries[i].best_lap_ticks = 0;
    }
    CHECK(sc->enter(&host, &st, WRF_SCENE_HISORT, &inst) == 0, "enter HISORT timeout");
    res = step_ticks(sc, inst, &host, &st, 5);
    CHECK(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_GOV, "HISORT timeout -> GOV");
    sc->leave(inst, &host, &st);
    CHECK(host_read(&th, "data/HISCORE/HISCORE.DAT", 0, hi, 512, &rd) == 0, "read HISCORE B");
    CHECK(get_le32(hi + 4) == 18000, "slot0 unchanged on timeout");
    CHECK(get_le32(hi + 28) == 3900, "slot3 best_lap updated to 3900 on timeout");
    printf("[PASS] Test 1 HISORT (Top-3 + Best Lap + timeout best_lap preservation)\n");

    /* 2. What follows a race. */
#define FINISH(course, rank, shot) finish(sc, &th, &host, &st, course, rank, shot, &inst)
#define LEAVE() sc->leave(inst, &host, &st)
#define SELECTS(res, course_) (res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_CUP && st.course == (course_))
#define SHOT(name) (snprintf(png_path, sizeof(png_path), "%s/" name ".png", out_dir), png_path)
    reset_saves(&th, 0x00);
    CHECK(put_profile(&th, "[player]\nname=arm\n") == 0, "write profile");
    res = FINISH(1, -1, SHOT("gov-not-ranked"));
    CHECK(SELECTS(res, 1), "LOSE on a new stage -> SELECT CUP on that stage");
    LEAVE();
    CHECK(profile_is(&th, "[player]\nname=arm\n"), "LOSE saves nothing");
    res = FINISH(1, 3, NULL);
    CHECK(SELECTS(res, 1), "fourth does not pass");
    LEAVE();
    res = FINISH(1, 2, SHOT("gov-rank"));
    CHECK(SELECTS(res, 2), "third -> SELECT CUP on the next stage");
    LEAVE();
    CHECK(profile_is(&th, "[player]\nname=arm\nrookie=1 0 0 0\namateur=0 0 0 0\npro-am=0 0 0 0\npro=0 0 0 0\n"),
          "one star beside the name");
    res = FINISH(1, 0, NULL);
    LEAVE();
    res = FINISH(1, 1, NULL);
    LEAVE();
    CHECK(profile_is(&th, "[player]\nname=arm\nrookie=3 0 0 0\namateur=0 0 0 0\npro-am=0 0 0 0\npro=0 0 0 0\n"),
          "the best result stays");
    res = FINISH(1, -1, NULL);
    CHECK(SELECTS(res, 1), "LOSE on a passed stage stays on it");
    LEAVE();
    /* The rank page goes on by itself. */
    init_grid(&st, 1, 0);
    CHECK(sc->enter(&host, &st, WRF_SCENE_GOV, &inst) == 0, "enter GOV without a result");
    res = step_ticks(sc, inst, &host, &st, 497);
    CHECK(res.action == WRF_CONTINUE, "RANK stays for 498 ticks");
    res = step_ticks(sc, inst, &host, &st, 1);
    CHECK(SELECTS(res, 1), "RANK ends by itself");
    LEAVE();
    /* A save that cannot be read stops the scene. A new result must not replace it. */
    static const char kept[] = "[player]\nname=arm\nrookie=3 3 3 3\namateur=2 2 0 0\npro-am=0 0 0 0\npro=0 0 0 0\n";
    CHECK(put_profile(&th, kept) == 0, "write profile");
    th.unreadable = "data/profile.ini";
    for (uint32_t id = WRF_SCENE_CUP; id <= WRF_SCENE_PRERACE; ++id) {
        init_grid(&st, 1, 0);
        CHECK(sc->enter(&host, &st, id, &inst) != 0 && !inst, "no menu without the save");
    }
    CHECK(FINISH(7, 0, NULL).action == WRF_FINISH && !inst, "no result page without the save");
    th.unreadable = NULL;
    CHECK(profile_is(&th, kept), "an unreadable save stays as it was");

    /* The average that wins each cup: one star less is not enough, wherever it is missing. */
    static const char *const keys[4] = {"rookie", "amateur", "pro-am", "pro"};
    static const uint8_t enough[4][4] = {{2, 2, 2, 2}, {3, 1, 1, 1}, {1, 1, 1, 1}, {1, 1, 1, 1}};
    for (unsigned cup = 0; cup < 4; ++cup) {
        for (unsigned stage = 0; stage < 4; ++stage) {
            char text[64];
            uint8_t before[4];
            memcpy(before, enough[cup], 4);
            before[stage] = 0;
            snprintf(text, sizeof(text), "[player]\n%s=%u %u %u %u\n", keys[cup], before[0], before[1], before[2], before[3]);
            const uint32_t course = cup * 4 + stage + 1;
            if (enough[cup][stage] > 1) { /* passing with one star less does not win it */
                CHECK(put_profile(&th, text) == 0, "write profile");
                res = FINISH(course, 4 - enough[cup][stage], stage == 3 ? SHOT("gov-more-stars") : NULL);
                CHECK(SELECTS(res, stage < 3 ? course + 1 : course), "average too low");
                LEAVE();
            }
            CHECK(put_profile(&th, text) == 0, "write profile");
            CHECK(cup == 3 || can_start(sc, &th, &host, cup + 1, 0, NULL) == 0, "next cup locked");
            res = FINISH(course, 3 - enough[cup][stage], NULL);
            CHECK(res.action == WRF_CONTINUE, "WINNER page");
            if (stage == 3 && cup == 0)
                save_png(SHOT("gov-winner"), th.frame, th.palette);
            res = step_ticks(sc, inst, &host, &st, 360);
            CHECK(cup == 3 ? res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_CREDITS
                           : SELECTS(res, (cup + 1) * 4 + 1), "WINNER -> the next cup, or CREDITS after the last");
            LEAVE();
            CHECK(cup == 3 || can_start(sc, &th, &host, cup + 1, 0, NULL) == 1, "next cup open");
        }
    }
    uint8_t cfg_after[68];
    CHECK(host_read(&th, "data/SETUP/SETUP.CFG", 0, cfg_after, 68, &rd) == 0 && cfg_after[0x39] == 0, "SETUP.CFG untouched");
    printf("[PASS] Test 2 GOV (best result kept, SELECT CUP on the next or the same stage, averages 2.00 1.50 1.00, WINNER)\n");

    /* 3. What SELECT CUP lets the player start. */
    CHECK(put_profile(&th, "[player]\nname=arm\n") == 0, "write profile");
    for (unsigned course = 0; course < 16; ++course)
        CHECK(can_start(sc, &th, &host, course / 4, course % 4,
                        course == 3 ? SHOT("cup-new-game") : course == 8 ? SHOT("cup-locked") : NULL) == (course == 0),
              "a new game opens the first stage only");
    static const unsigned rings[4] = {131, 101, 138, 76};
    for (unsigned stage = 0; stage < 4; ++stage)
        CHECK(can_start(sc, &th, &host, 0, stage, NULL) == (stage == 0) && marker_x(&th) == rings[stage], "ring under the flag");
    CHECK(put_profile(&th, "[player]\nrookie=3 2 2 1\namateur=2 1 0 0\n") == 0, "write profile");
    for (unsigned course = 0; course < 16; ++course)
        CHECK(can_start(sc, &th, &host, course / 4, course % 4,
                        course == 0 ? SHOT("cup-won") : course == 7 ? SHOT("cup-stage-locked") : NULL) == (course < 7),
              "stages up to the first one not passed");
    CHECK(put_profile(&th, "[player]\nrookie=3 2 2 1\namateur=2 1 1 1\n") == 0, "write profile");
    CHECK(can_start(sc, &th, &host, 1, 3, SHOT("cup-repair")) == 1 && can_start(sc, &th, &host, 2, 0, NULL) == 0, "passed, too few stars");
    CHECK(put_profile(&th, "[player]\nrookie=3 3 1 1\namateur=3 3 3 3\npro-am=1 1 1 1\npro=3 2 1 3\n") == 0, "write profile");
    for (unsigned course = 0; course < 16; ++course)
        CHECK(can_start(sc, &th, &host, course / 4, course % 4, course == 12 ? SHOT("cup-pro-stars") : NULL) == 1, "all won");
    for (const char *const *bad = (const char *const[]){"", "rookie=3 3 3 3", "[player]\nrookie=\n", "[player]\nrookie=3 3\n\n3 3x\n",
                                                        "[player]\nrookie=9 9 9 9\n", "[player]\nrookie=-1 3 3 3\n", NULL}; *bad; ++bad) {
        CHECK(put_profile(&th, *bad) == 0, "write profile");
        CHECK(can_start(sc, &th, &host, 0, 0, NULL) == 1 && can_start(sc, &th, &host, 1, 0, NULL) == 0, "broken profile");
    }
    /* Cups won in SETUP.CFG before stars were counted stay won. */
    for (unsigned mask = 0; mask < 16; ++mask) {
        reset_saves(&th, (uint8_t)mask);
        CHECK(put_profile(&th, "[player]\n") == 0, "write profile");
        for (unsigned course = 0; course < 16; ++course) {
            const unsigned cup = course / 4;
            const int won = mask >> cup & 1, open = won || cup == 0 || (mask >> (cup - 1) & 1);
            CHECK(can_start(sc, &th, &host, cup, course % 4, NULL) == (open && (won || course % 4 == 0)), "old save");
        }
    }

    /* The cheat opens the last cup until the page is left. */
    reset_saves(&th, 0x00);
    memset(&st, 0, sizeof(st));
    th.q_head = th.q_tail = 0;
    CHECK(sc->enter(&host, &st, WRF_SCENE_CUP, &inst) == 0, "enter CUP cheat");
    for (int i = 0; i < 3; ++i) push_key(&th, WRF_KEY_RIGHT);
    const wrf_key cheat[9] = {
        WRF_KEY_R, WRF_KEY_F, WRF_KEY_T, WRF_KEY_O, WRF_KEY_S,
        WRF_KEY_C, WRF_KEY_A, WRF_KEY_N, WRF_KEY_A
    };
    for (int i = 0; i < 9; ++i) push_key(&th, cheat[i]);
    step_ticks(sc, inst, &host, &st, 2);
    push_key(&th, WRF_KEY_ENTER);
    res = step_ticks(sc, inst, &host, &st, 2);
    CHECK(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_DRIVER && st.course == 13, "rftoscana opens the last cup");
    LEAVE();
    CHECK(can_start(sc, &th, &host, 3, 0, NULL) == 0, "rftoscana is not kept");
    printf("[PASS] Test 3 CUP (stages, stars, broken profiles, 16 old saves, rftoscana)\n");

    dlclose(lib);
    return 0;
}
