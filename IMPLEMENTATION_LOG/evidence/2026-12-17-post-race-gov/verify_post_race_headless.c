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

static void init_grid(wrf_state_v2 *st, uint32_t course, uint32_t credits, uint32_t player_drv)
{
    memset(st, 0, sizeof(*st));
    st->course = course;
    st->credits = credits;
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
    init_grid(&st, WRF_COURSE_SCOTLAND, 1, 0);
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

    /* 2. Test GOV branches */
    /* 2a: RANK 3/2/1 pts -> stage advance -> PRERACE */
    reset_saves(&th, 0x00);
    init_grid(&st, WRF_COURSE_SCOTLAND, 1, 0);
    st.race_result.course = WRF_COURSE_SCOTLAND;
    st.race_result.result_ready = 1;
    st.race_result.finish_status = 1;
    for (uint32_t i = 0; i < 8; ++i) {
        st.race_result.entries[i].driver = st.grid[i].driver;
        st.race_result.entries[i].is_player = st.grid[i].is_player;
        st.race_result.entries[i].finish_rank = (i == 7) ? 0 : (int32_t)(i + 1);
        st.race_result.entries[i].total_ticks = 18000 + i * 500;
    }
    th.q_head = th.q_tail = 0;
    CHECK(sc->enter(&host, &st, WRF_SCENE_GOV, &inst) == 0, "enter GOV 2a");
    CHECK(st.cup_points[0] == 3 && st.cup_points[1] == 2 && st.cup_points[2] == 1 && st.cup_points[3] == 0,
          "RANK 3/2/1 points awarded");
    snprintf(png_path, sizeof(png_path), "%s/gov-rank.png", out_dir);
    save_png(png_path, th.frame, th.palette);
    res = step_ticks(sc, inst, &host, &st, 505);
    CHECK(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_PRERACE && st.course == 2,
          "GOV_RANK 498t -> next course PRERACE");
    sc->leave(inst, &host, &st);

    /* 2b: NOT RANKED + point rollback on CONTINUE */
    th.q_head = th.q_tail = 0;
    st.credits = 1;
    st.course = WRF_COURSE_SCOTLAND;
    st.cup_points[1] = 3;
    st.race_result.course = WRF_COURSE_SCOTLAND;
    st.race_result.result_ready = 1;
    st.race_result.finish_status = 2;
    for (uint32_t i = 0; i < 8; ++i) {
        st.race_result.entries[i].driver = st.grid[i].driver;
        st.race_result.entries[i].is_player = st.grid[i].is_player;
        st.race_result.entries[i].finish_rank = (i == 7) ? -1 : (int32_t)i;
    }
    CHECK(sc->enter(&host, &st, WRF_SCENE_GOV, &inst) == 0, "enter GOV 2b");
    CHECK(st.cup_points[1] == 6, "AI driver 1 received +3 during failed stage");
    push_key(&th, WRF_KEY_ENTER); /* skip RANK -> GOV_CONTINUE */
    res = step_ticks(sc, inst, &host, &st, 2);
    CHECK(res.action == WRF_CONTINUE, "entered GOV_CONTINUE");
    snprintf(png_path, sizeof(png_path), "%s/gov-continue.png", out_dir);
    save_png(png_path, th.frame, th.palette);
    push_key(&th, WRF_KEY_ENTER); /* accept CONTINUE */
    res = step_ticks(sc, inst, &host, &st, 2);
    CHECK(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_PRERACE && st.credits == 0 && st.cup_points[1] == 3,
          "CONTINUE decremented credits & rolled back AI points");
    sc->leave(inst, &host, &st);

    /* 2c: CONTINUE Escape / Right / Countdown / credits=0 -> GAMEOVER -> START */
    /* Esc in CONTINUE */
    th.q_head = th.q_tail = 0;
    st.credits = 2;
    st.race_result.finish_status = 2;
    CHECK(sc->enter(&host, &st, WRF_SCENE_GOV, &inst) == 0, "enter GOV 2c-esc");
    push_key(&th, WRF_KEY_ENTER); /* -> CONTINUE */
    step_ticks(sc, inst, &host, &st, 2);
    push_key(&th, WRF_KEY_ESCAPE); /* -> GAMEOVER */
    res = step_ticks(sc, inst, &host, &st, 370);
    CHECK(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_START, "CONTINUE Esc -> GAMEOVER -> START");
    sc->leave(inst, &host, &st);

    /* Right x10 in CONTINUE */
    th.q_head = th.q_tail = 0;
    st.credits = 2;
    CHECK(sc->enter(&host, &st, WRF_SCENE_GOV, &inst) == 0, "enter GOV 2c-right");
    push_key(&th, WRF_KEY_ENTER); /* -> CONTINUE */
    step_ticks(sc, inst, &host, &st, 2);
    for (int k = 0; k < 10; ++k) push_key(&th, WRF_KEY_RIGHT);
    res = step_ticks(sc, inst, &host, &st, 370);
    CHECK(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_START, "CONTINUE Right x10 -> GAMEOVER -> START");
    sc->leave(inst, &host, &st);

    /* Countdown timeout (750t) in CONTINUE */
    th.q_head = th.q_tail = 0;
    st.credits = 2;
    CHECK(sc->enter(&host, &st, WRF_SCENE_GOV, &inst) == 0, "enter GOV 2c-timeout");
    push_key(&th, WRF_KEY_ENTER); /* -> CONTINUE */
    step_ticks(sc, inst, &host, &st, 2);
    res = step_ticks(sc, inst, &host, &st, 755);
    CHECK(res.action == WRF_CONTINUE, "still in GAMEOVER waiting 358t");
    res = step_ticks(sc, inst, &host, &st, 365);
    CHECK(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_START, "CONTINUE timeout -> GAMEOVER -> START");
    sc->leave(inst, &host, &st);

    /* credits=0 -> skips CONTINUE -> GAMEOVER */
    th.q_head = th.q_tail = 0;
    st.credits = 0;
    CHECK(sc->enter(&host, &st, WRF_SCENE_GOV, &inst) == 0, "enter GOV 2c-zero");
    push_key(&th, WRF_KEY_ENTER); /* -> GAMEOVER directly */
    step_ticks(sc, inst, &host, &st, 2);
    res = step_ticks(sc, inst, &host, &st, 360);
    CHECK(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_START, "credits=0 -> GAMEOVER -> START");
    sc->leave(inst, &host, &st);

    /* 2d: FINAL RANK tie-wins-for-player -> WINNER -> SETUP.CFG[0x39] |= 1<<cup */
    reset_saves(&th, 0x00);
    init_grid(&st, 4, 1, 0); /* Stage 4 Rookie (New York) */
    st.cup_points[0] = 3; /* player will get +3 = 6 */
    st.cup_points[1] = 4; /* AI 1 will get +2 = 6 (tie!) */
    st.race_result.course = 4;
    st.race_result.result_ready = 1;
    st.race_result.finish_status = 1;
    for (uint32_t i = 0; i < 8; ++i) {
        st.race_result.entries[i].driver = st.grid[i].driver;
        st.race_result.entries[i].is_player = st.grid[i].is_player;
        st.race_result.entries[i].finish_rank = (i == 7) ? 0 : (int32_t)(i + 1);
        st.race_result.entries[i].total_ticks = 19000 + i * 300;
    }
    th.q_head = th.q_tail = 0;
    CHECK(sc->enter(&host, &st, WRF_SCENE_GOV, &inst) == 0, "enter GOV 2d FINAL");
    push_key(&th, WRF_KEY_ENTER); /* RANK -> FINAL RANK */
    res = step_ticks(sc, inst, &host, &st, 2);
    CHECK(res.action == WRF_CONTINUE, "entered FINAL RANK");
    snprintf(png_path, sizeof(png_path), "%s/gov-final-rank.png", out_dir);
    save_png(png_path, th.frame, th.palette);
    push_key(&th, WRF_KEY_ENTER); /* FINAL RANK -> WINNER */
    res = step_ticks(sc, inst, &host, &st, 2);
    CHECK(res.action == WRF_CONTINUE, "entered WINNER on tie-break");
    snprintf(png_path, sizeof(png_path), "%s/gov-winner.png", out_dir);
    save_png(png_path, th.frame, th.palette);
    res = step_ticks(sc, inst, &host, &st, 360);
    CHECK(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_START && st.fade_in_menu == 1,
          "WINNER 358t -> START");
    sc->leave(inst, &host, &st);

    uint8_t cfg_after[68];
    CHECK(host_read(&th, "data/SETUP/SETUP.CFG", 0, cfg_after, 68, &rd) == 0 && cfg_after[0x39] == 0x01,
          "SETUP.CFG[0x39] |= 0x01 after Rookie cup win");
    printf("[PASS] Test 2 GOV (RANK, rollback, CONTINUE, GAMEOVER, FINAL tie-break, WINNER, SETUP.CFG[0x39])\n");

    /* 3. Test CUP (T04): all 16 masks x 4 cups = 64 pairs + rftoscana cheat */
    static const uint32_t expected_credits[4] = {1, 2, 3, 3};
    int pairs_checked = 0;
    for (unsigned mask = 0; mask < 16; ++mask) {
        for (unsigned cup = 0; cup < 4; ++cup) {
            reset_saves(&th, (uint8_t)mask);
            memset(&st, 0, sizeof(st));
            th.q_head = th.q_tail = 0;
            CHECK(sc->enter(&host, &st, WRF_SCENE_CUP, &inst) == 0, "enter CUP");
            for (unsigned c = 0; c < cup; ++c)
                push_key(&th, WRF_KEY_RIGHT);
            step_ticks(sc, inst, &host, &st, 2);
            if (mask == 0 && cup == 3) {
                snprintf(png_path, sizeof(png_path), "%s/cup-pro-locked.png", out_dir);
                save_png(png_path, th.frame, th.palette);
            }
            push_key(&th, WRF_KEY_ENTER);
            res = step_ticks(sc, inst, &host, &st, 2);
            int pro_ok = ((mask & 8u) != 0) || ((mask & 7u) == 7u);
            if (cup == 3 && !pro_ok) {
                CHECK(res.action == WRF_CONTINUE, "Pro cup locked as expected");
            } else {
                CHECK(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_DRIVER, "Cup unlocked");
                CHECK(st.credits == expected_credits[cup], "Cup initial credits match");
            }
            sc->leave(inst, &host, &st);
            ++pairs_checked;
        }
    }
    CHECK(pairs_checked == 64, "64 CUP pairs tested");

    /* Cheat code rftoscana (in-memory only, SETUP.CFG[0x39] remains 0x00) */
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
    CHECK(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_DRIVER && st.credits == 3,
          "rftoscana cheat enabled Pro Cup");
    sc->leave(inst, &host, &st);
    CHECK(host_read(&th, "data/SETUP/SETUP.CFG", 0, cfg_after, 68, &rd) == 0 && cfg_after[0x39] == 0x00,
          "rftoscana did NOT modify SETUP.CFG[0x39]");
    printf("[PASS] Test 3 CUP (64 mask x cup pairs + rftoscana in-memory cheat)\n");

    dlclose(lib);
    return 0;
}
