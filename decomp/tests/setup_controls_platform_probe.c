#include "setup_menu.h"

enum { CONFIG_START = 0x0d, CONFIG_END = 0x39, SNAPSHOT_START = 0x51, SNAPSHOT_END = 0x7d };

typedef struct {
    uint8_t identity, step, grip, phase;
    uint8_t config[CONFIG_END - CONFIG_START], snapshot[SNAPSHOT_END - SNAPSHOT_START];
    uint16_t axes[10];
    uint32_t targets[4];
    uint32_t selection, exit_menu, flags, label, calibrate_flags, binding_labels[6];
} Record;

_Static_assert(sizeof(Record) == 172, "control probe wire format");

extern void probe_activate(uint8_t *base, const MenuRow *row);
extern void probe_set_sample(uint8_t *base, uint32_t present, uint32_t x, uint32_t y);
extern void probe_encode(void);
extern void probe_thresholds(void);
extern void probe_emit(uint8_t *base, const void *bytes, unsigned count);
extern void probe_menu_keys(const MenuRow *controls);

static void emit(uint8_t *base, unsigned identity, unsigned step, const MenuRow *bindings)
{
    const MenuRow *controls = (const MenuRow *)(base + 0x9f0);
    Record r;
    r.identity = identity;
    r.step = step;
    r.grip = read32(base, 0x324d0);
    r.phase = base[0x30fcb];
    for (unsigned i = 0; i < sizeof(r.config); ++i)
        r.config[i] = base[CONFIG_START + i];
    for (unsigned i = 0; i < sizeof(r.snapshot); ++i)
        r.snapshot[i] = base[SNAPSHOT_START + i];
    for (unsigned i = 0; i < 10; ++i)
        r.axes[i] = *(const Word *)(base + 0x30fe7 + i * 2);
    for (unsigned i = 0; i < 4; ++i)
        r.targets[i] = read32(base, 0x31001 + i * 4);
    r.selection = read32(base, MENU_SELECTION);
    r.exit_menu = read32(base, MENU_EXIT);
    r.flags = controls[2].flags;
    r.label = (uintptr_t)controls[3].label - (uintptr_t)base;
    r.calibrate_flags = controls[4].flags;
    for (unsigned i = 0; i < 6; ++i) {
        uintptr_t label = (uintptr_t)bindings[7 + i].label;
        r.binding_labels[i] = label ? label - (uintptr_t)base : 0;
    }
    probe_emit(base, &r, sizeof(r));
}

static void activate(uint8_t *base, unsigned action, MenuRow *child)
{
    MenuRow row;
    row.action = (uintptr_t)base + action;
    row.submenu = (uintptr_t)child;
    probe_activate(base, &row);
}

static void seed(uint8_t *base)
{
    for (unsigned i = CONFIG_START; i < CONFIG_END; ++i)
        base[i] = i + 0x30;
    for (unsigned i = SNAPSHOT_START; i < SNAPSHOT_END; ++i)
        base[i] = 0xee;
    for (unsigned i = 0; i < 10; ++i)
        *(Word *)(base + 0x30fe7 + i * 2) = 0;
    for (unsigned i = 0; i < 4; ++i)
        write32(base, 0x31001 + i * 4, 0x100 + i);
    write32(base, 0x30fc3, 0x80);
    write32(base, 0x30fc7, 1000);
    *(Word *)(base + 0x24164) = 2500;
    base[0x30fcb] = 0x7b;
    write32(base, MENU_SELECTION, 0x1234);
    write32(base, MENU_EXIT, 0);
}

static void check_calibrate_navigation(uint8_t *base, unsigned mode, const MenuRow *bindings)
{
    const MenuRow *controls = (const MenuRow *)(base + 0x9f0);
    const unsigned actions[] = {0x50, 0x48, 0x1c};
    const unsigned positions[] = {3, 5, 4};
    *(Word *)(base + 0x30fcd) = 0;
    write32(base, 0x324d8, 0);
    for (unsigned i = 0; i < 3; ++i) {
        write32(base, 0x42ea, 0);
        write32(base, 0x42ee, 0);
        write32(base, 0x42f2, 0);
        write32(base, MENU_SELECTION, positions[i]);
        base[LAST_SCAN] = actions[i];
        probe_menu_keys(controls);
        emit(base, mode, 7 + i, bindings);
    }
    base[LAST_SCAN] = 0;
}

void observe_controls(uint8_t *base)
{
    MenuRow bindings[13];
    for (unsigned mode = 0; mode < 6; ++mode) {
        seed(base);
        for (unsigned i = 0; i < 6; ++i)
            bindings[7 + i].label = 0;
        write32(base, 0x324d0, mode >= 3 && mode < 5 ? 1 : mode == 5 ? 2 : 0);
        base[0x13] = mode == 4;
        base[0x14] = mode == 0 || mode == 2;
        for (unsigned i = 0; i < 6; ++i)
            *(Word *)(base + 0x21 + i * 2) = (i + 1) * 67;
        probe_set_sample(base, mode != 0, 380, 265);
        activate(base, 0x33f28, 0);
        emit(base, mode, 0, bindings);
        activate(base, 0x3411a, 0);
        emit(base, mode, 1, bindings);
        check_calibrate_navigation(base, mode, bindings);
        activate(base, 0x359c6, bindings);
        emit(base, mode, 2, bindings);
        for (unsigned i = 0; i < 6; ++i)
            *(Word *)(base + 0x2d + i * 2) = 0x800;
        activate(base, 0x362f9, 0);
        emit(base, mode, 3, bindings);
        for (unsigned i = CONFIG_START; i < CONFIG_END; ++i)
            base[i] = 0xaa;
        activate(base, 0x3520d, 0);
        emit(base, mode, 4, bindings);
    }
    /* Validate the callback marker with a selectable row in this test image. */
    MenuRow *controls = (MenuRow *)(base + 0x9f0);
    uint32_t calibrate_flags = controls[4].flags;
    controls[4].flags |= SELECTABLE;
    write32(base, 0x42f2, 0);
    write32(base, MENU_SELECTION, 4);
    base[LAST_SCAN] = 0x1c;
    probe_menu_keys(controls);
    emit(base, 0, 10, bindings);
    controls[4].flags = calibrate_flags;
    base[LAST_SCAN] = 0;
    for (unsigned mode = 0; mode < 4; ++mode) {
        seed(base);
        write32(base, 0x324d0, mode & 1);
        *(Word *)(base + 0x2d) = 4;
        *(Word *)(base + 0x2f) = 0x100;
        *(Word *)(base + 0x31) = 4;
        *(Word *)(base + 0x33) = mode < 2 ? 0x800 : 0;
        *(Word *)(base + 0x35) = 1;
        *(Word *)(base + 0x37) = mode < 2 ? 0x10 : 0xffff;
        probe_encode();
        emit(base, mode, 5, bindings);
    }
    for (unsigned mode = 0; mode < 3; ++mode) {
        seed(base);
        write32(base, 0x324d0, 0);
        probe_set_sample(base, mode != 1, 380, 265);
        write32(base, 0x30fc3, mode == 2 ? 0xffffffff : 0x180);
        *(Word *)(base + 0x30fe7) = mode == 1 ? 0xf00 : 0;
        *(Word *)(base + 0x30fe9) = mode == 2 ? 0xffff : 100;
        *(Word *)(base + 0x30feb) = mode == 2 ? 0xffff : 200;
        *(Word *)(base + 0x30fed) = mode == 1 ? 0xf00 : 0;
        *(Word *)(base + 0x30fef) = mode == 2 ? 0xffff : 100;
        *(Word *)(base + 0x30ff1) = mode == 2 ? 0xffff : 195;
        probe_thresholds();
        emit(base, mode, 6, bindings);
    }
}
