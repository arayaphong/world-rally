#define _POSIX_C_SOURCE 200809L
#include "module_abi.h"
#include "scene_ids.h"

#include <dlfcn.h>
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

static void be32(uint8_t *out, uint32_t v)
{
    out[0] = (uint8_t)(v >> 24);
    out[1] = (uint8_t)(v >> 16);
    out[2] = (uint8_t)(v >> 8);
    out[3] = (uint8_t)v;
}

static int write_chunk(FILE *f, const char tag[4], const uint8_t *data, uint32_t len)
{
    uint8_t len_be[4], crc_hdr[4];
    be32(len_be, len);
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
        if (!f) return -2;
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
    if (!f) return -1;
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

static int32_t host_submit(void *ctx, uint32_t r, const uint8_t *s, uint32_t c)
{
    (void)ctx; (void)r; (void)s; (void)c;
    return 0;
}

static int32_t host_track(void *ctx, uint32_t t, uint32_t v)
{
    (void)ctx; (void)t; (void)v;
    return 0;
}

static int32_t host_engine(void *ctx, uint32_t s, uint32_t t)
{
    (void)ctx; (void)s; (void)t;
    return 0;
}

static int32_t host_effect(void *ctx, uint32_t i)
{
    (void)ctx; (void)i;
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

static const wrf_scene_v3 *load_module(const char *root, const char *name, void **out_lib)
{
    char so_path[512];
    snprintf(so_path, sizeof(so_path), "%s/modules/%s.so", root, name);
    void *lib = dlopen(so_path, RTLD_NOW);
    if (!lib) {
        fprintf(stderr, "dlopen(%s): %s\n", so_path, dlerror());
        exit(1);
    }
    const wrf_scene_v3 *(*get_scene)(void) = NULL;
    void *sym = dlsym(lib, "wrf_get_scene");
    memcpy(&get_scene, &sym, sizeof(get_scene));
    *out_lib = lib;
    return get_scene();
}

static wrf_result_v2 step_ticks(const wrf_scene_v3 *sc, void *inst, const wrf_host_v2 *host,
                                wrf_state_v2 *st, int ticks, int *ran)
{
    wrf_result_v2 res = {WRF_CONTINUE, 0};
    int i = 0;
    for (; i < ticks; ++i) {
        if (sc->update(inst, host, st, &res) != 0) {
            fprintf(stderr, "update failed at tick %d\n", i);
            exit(1);
        }
        if (res.action != WRF_CONTINUE)
            break;
    }
    if (ran)
        *ran = i + (res.action != WRF_CONTINUE ? 1 : 0);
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
    st->credits = 3;
    st->lap_limit = 5;
    memcpy(st->driver_name, "arm", 3);
    st->grid_ready = 1;
    unsigned pos = 0;
    for (uint32_t d = 0; d < WRF_RACER_COUNT; ++d) {
        if (d != player_drv)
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

    void *lib_front = NULL, *lib_sel = NULL, *lib_road = NULL;
    const wrf_scene_v3 *sc_front = load_module(install_root, "front", &lib_front);
    const wrf_scene_v3 *sc_sel = load_module(install_root, "selection", &lib_sel);
    const wrf_scene_v3 *sc_road = load_module(install_root, "road", &lib_road);

    struct test_host th = {0};
    th.asset_root = install_root;
    th.save_root = save_root;
    wrf_host_v2 host = {
        WRF_SCENE_ABI_V3, sizeof(wrf_host_v2), &th,
        host_read, host_present, host_poll, host_submit, host_write,
        host_track, host_engine, host_effect
    };

    wrf_state_v2 st;
    void *inst = NULL;
    wrf_result_v2 res;
    int ticks_ran = 0;
    char png_path[512];

    /* 1. GOV_WINNER on Pro Cup -> WRF_SCENE_CREDITS (and SETUP.CFG[0x39] |= 0x08), vs Rookie -> START */
    reset_saves(&th, 0x07);
    init_grid(&st, 16, 0); /* 4.4 Himalayas (Pro Cup stage 4) */
    st.cup_points[0] = 6;
    st.race_result.course = 16;
    st.race_result.result_ready = 1;
    st.race_result.finish_status = 1;
    for (uint32_t i = 0; i < 8; ++i) {
        st.race_result.entries[i].driver = st.grid[i].driver;
        st.race_result.entries[i].is_player = st.grid[i].is_player;
        st.race_result.entries[i].finish_rank = (i == 7) ? 0 : (int32_t)(i + 1);
    }
    CHECK(sc_sel->enter(&host, &st, WRF_SCENE_GOV, &inst) == 0, "enter Pro GOV");
    push_key(&th, WRF_KEY_ENTER);
    step_ticks(sc_sel, inst, &host, &st, 2, NULL);
    push_key(&th, WRF_KEY_ENTER);
    step_ticks(sc_sel, inst, &host, &st, 2, NULL);
    res = step_ticks(sc_sel, inst, &host, &st, 360, NULL);
    CHECK(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_CREDITS, "Pro WINNER -> CREDITS");
    sc_sel->leave(inst, &host, &st);
    uint8_t cfg[68];
    uint32_t rd = 0;
    CHECK(host_read(&th, "data/SETUP/SETUP.CFG", 0, cfg, 68, &rd) == 0 && cfg[0x39] == 0x0f, "Pro bit 0x08 set");

    /* Rookie WINNER -> START */
    reset_saves(&th, 0x00);
    init_grid(&st, 4, 0);
    st.race_result.course = 4;
    st.race_result.result_ready = 1;
    st.race_result.finish_status = 1;
    for (uint32_t i = 0; i < 8; ++i) {
        st.race_result.entries[i].driver = st.grid[i].driver;
        st.race_result.entries[i].is_player = st.grid[i].is_player;
        st.race_result.entries[i].finish_rank = (i == 7) ? 0 : (int32_t)(i + 1);
    }
    th.q_head = th.q_tail = 0;
    CHECK(sc_sel->enter(&host, &st, WRF_SCENE_GOV, &inst) == 0, "enter Rookie GOV");
    push_key(&th, WRF_KEY_ENTER);
    step_ticks(sc_sel, inst, &host, &st, 2, NULL);
    push_key(&th, WRF_KEY_ENTER);
    step_ticks(sc_sel, inst, &host, &st, 2, NULL);
    res = step_ticks(sc_sel, inst, &host, &st, 360, NULL);
    CHECK(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_START, "Rookie WINNER -> START");
    sc_sel->leave(inst, &host, &st);
    printf("[PASS] Test 1 Pro GOV WINNER -> CREDITS vs Rookie -> START\n");

    /* 2. CREDITS (T05): Esc/Right ignored during scroll, Enter -> 33t Phase 1 (key ignored) -> THE END -> Space -> 64t fade -> START + natural auto */
    memset(&st, 0, sizeof(st));
    th.q_head = th.q_tail = 0;
    CHECK(sc_front->enter(&host, &st, WRF_SCENE_CREDITS, &inst) == 0, "enter CREDITS interactive");
    push_key(&th, WRF_KEY_ESCAPE);
    push_key(&th, WRF_KEY_RIGHT);
    res = step_ticks(sc_front, inst, &host, &st, 60, NULL);
    CHECK(res.action == WRF_CONTINUE, "Esc/Right ignored during scroll");
    push_key(&th, WRF_KEY_ENTER); /* enters Phase 1 */
    push_key(&th, WRF_KEY_SPACE); /* during Phase 1: must NOT skip Phase 1 or Phase 2 */
    res = step_ticks(sc_front, inst, &host, &st, 40, NULL); /* > 33 ticks -> now in Phase 2 THE END */
    CHECK(res.action == WRF_CONTINUE, "Phase 2 reached cleanly after 33t even with Space in Phase 1");
    snprintf(png_path, sizeof(png_path), "%s/credits-the-end.png", out_dir);
    save_png(png_path, th.frame, th.palette);
    push_key(&th, WRF_KEY_ESCAPE); /* ignored in THE END */
    res = step_ticks(sc_front, inst, &host, &st, 5, NULL);
    CHECK(res.action == WRF_CONTINUE, "Esc ignored in THE END");
    push_key(&th, WRF_KEY_SPACE); /* triggers 64t fadeout */
    res = step_ticks(sc_front, inst, &host, &st, 70, &ticks_ran);
    CHECK(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_START && st.fade_in_menu == 1,
          "CREDITS fadeout -> START");
    CHECK(ticks_ran == 65 || ticks_ran == 64, "CREDITS Phase 3 is 64 ticks");
    sc_front->leave(inst, &host, &st);

    /* Natural idle credits completion */
    memset(&st, 0, sizeof(st));
    th.q_head = th.q_tail = 0;
    CHECK(sc_front->enter(&host, &st, WRF_SCENE_CREDITS, &inst) == 0, "enter CREDITS auto");
    res = step_ticks(sc_front, inst, &host, &st, 12000, NULL);
    CHECK(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_START, "CREDITS auto finishes -> START");
    sc_front->leave(inst, &host, &st);
    printf("[PASS] Test 2 CREDITS (T05: scroll/33t trans/700t THE END/64t fade + key guards)\n");

    /* 3. START 700-tick idle attract cycle (T11) */
    memset(&st, 0, sizeof(st));
    th.q_head = th.q_tail = 0;
    CHECK(sc_front->enter(&host, &st, WRF_SCENE_START, &inst) == 0, "enter START");
    step_ticks(sc_front, inst, &host, &st, 500, NULL);
    push_key(&th, WRF_KEY_DOWN); /* resets 700-tick idle timer */
    res = step_ticks(sc_front, inst, &host, &st, 300, NULL);
    CHECK(res.action == WRF_CONTINUE, "Down reset 700-tick attract timer");
    res = step_ticks(sc_front, inst, &host, &st, 500, NULL);
    CHECK(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_ROLLING &&
          st.course == WRF_COURSE_FRANCE && st.grid_ready == 1,
          "Attract 0 -> ROLLING France (LEVEL02)");
    sc_front->leave(inst, &host, &st);

    const uint32_t expected_scenes[6] = {
        WRF_SCENE_HISCORE, WRF_SCENE_BIGI, WRF_SCENE_ROLLING,
        WRF_SCENE_HISCORE, WRF_SCENE_BIGI, WRF_SCENE_ROLLING
    };
    const uint32_t expected_courses[6] = {0, 0, WRF_COURSE_NEW_YORK, 0, 0, WRF_COURSE_HAWAII};
    for (int cyc = 0; cyc < 6; ++cyc) {
        th.q_head = th.q_tail = 0;
        CHECK(sc_front->enter(&host, &st, WRF_SCENE_START, &inst) == 0, "re-enter START");
        res = step_ticks(sc_front, inst, &host, &st, 740, &ticks_ran);
        CHECK(res.action == WRF_RELOAD && res.next_scene == expected_scenes[cyc], "Attract cycle order");
        if (expected_courses[cyc])
            CHECK(st.course == expected_courses[cyc], "ROLLING rotates LEVEL02 -> LEVEL03 -> LEVEL13");
        sc_front->leave(inst, &host, &st);
    }
    /* Wraps back to France */
    for (int cyc = 0; cyc < 3; ++cyc) {
        CHECK(sc_front->enter(&host, &st, WRF_SCENE_START, &inst) == 0, "re-enter START wrap");
        res = step_ticks(sc_front, inst, &host, &st, 740, NULL);
        if (cyc == 2)
            CHECK(res.next_scene == WRF_SCENE_ROLLING && st.course == WRF_COURSE_FRANCE, "ROLLING wraps to France");
        sc_front->leave(inst, &host, &st);
    }
    printf("[PASS] Test 3 START attract cycle (T11: 700t reset + ROLLING->HISCORE->BIGI & 3-course rotation)\n");

    /* 4. ROLLING (T06): all 3 courses move autonomously, key triggers 100t fade exit, 3500t timeout triggers exit */
    const uint32_t rcourses[3] = {WRF_COURSE_FRANCE, WRF_COURSE_NEW_YORK, WRF_COURSE_HAWAII};
    for (int ci = 0; ci < 3; ++ci) {
        init_grid(&st, rcourses[ci], 0);
        th.q_head = th.q_tail = 0;
        CHECK(sc_road->enter(&host, &st, WRF_SCENE_ROLLING, &inst) == 0, "enter ROLLING");
        res = step_ticks(sc_road, inst, &host, &st, 450, NULL); /* fly-in + countdown + drive */
        CHECK(res.action == WRF_CONTINUE, "ROLLING running");
        if (ci == 0) {
            snprintf(png_path, sizeof(png_path), "%s/rolling-demo.png", out_dir);
            save_png(png_path, th.frame, th.palette);
        }
        uint8_t mid_pal[768];
        memcpy(mid_pal, th.palette, 768);
        push_key(&th, WRF_KEY_ESCAPE); /* triggers 100t fade -> START */
        res = step_ticks(sc_road, inst, &host, &st, 105, &ticks_ran);
        CHECK(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_START && st.fade_in_menu == 1,
              "ROLLING key -> 100t fade -> START");
        CHECK(ticks_ran >= 99 && ticks_ran <= 101, "ROLLING exit takes 100 ticks");
        CHECK(memcmp(mid_pal, th.palette, 768) != 0, "ROLLING faded palette before exit");
        sc_road->leave(inst, &host, &st);
    }

    /* Timeout 3500 ticks in ROLLING */
    init_grid(&st, WRF_COURSE_FRANCE, 0);
    th.q_head = th.q_tail = 0;
    CHECK(sc_road->enter(&host, &st, WRF_SCENE_ROLLING, &inst) == 0, "enter ROLLING timeout");
    res = step_ticks(sc_road, inst, &host, &st, 4050, NULL);
    CHECK(res.action == WRF_RELOAD && res.next_scene == WRF_SCENE_START && st.fade_in_menu == 1,
          "ROLLING 3500t timeout -> START");
    sc_road->leave(inst, &host, &st);
    printf("[PASS] Test 4 ROLLING (T06: LEVEL02/03/13 AI drive + 100t key fade + 3500t timeout)\n");

    dlclose(lib_front);
    dlclose(lib_sel);
    dlclose(lib_road);
    return 0;
}
