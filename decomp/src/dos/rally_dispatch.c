#include "rally.h"

enum {
    STAGE_ROAD,
    STAGE_START,
    STAGE_SETUP,
    STAGE_INTRO2,
    STAGE_BOINK,
    STAGE_BIGI,
    STAGE_GOV,
    STAGE_CREDITS,
    STAGE_SPLIT,
    STAGE_FADE_TO_MENU,
    STAGE_FADE_TO_SPLIT,
    STAGE_HISORT,
    STAGE_HISCORE,
    STAGE_ROLLING,
    STAGE_TRACKER_INIT,
    STAGE_TRACKER_UNINIT,
    STAGE_EXIT = 0xff
};

enum {
    CAR_BYTES = 24,
    CONTROL = 8 * CAR_BYTES,
    CONTROL_CIRCUIT = CONTROL + 7,
    CONTROL_RESULT = CONTROL + 11,
    CONTROL_SPLIT_VALUE = CONTROL + 15,
    CONTROL_MARKER = CONTROL + 19
};

static const char *const scene_paths[] = {
    "road.exe", "start\\start.exe", "setup\\setup.exe", "go\\intro2.exe",
    "go\\boink.exe", "bigi\\bigi.exe", "go\\gov.exe", "credits\\credits.exe",
    "logo\\split.exe", "logo\\fade.exe", "logo\\fade.exe", "hiscore\\hisort.exe",
    "hiscore\\hiscore.exe", "rolling.exe", "tracker\\scinit.exe", "tracker\\scuninit.exe"
};

static uint8_t attract_stage_index;
static uint8_t attract_circuit_index;
static uint8_t gov_initial_records = 1;

static uint32_t state_dword(unsigned offset)
{
    return (uint32_t)rally_shared[offset] | ((uint32_t)rally_shared[offset + 1] << 8)
        | ((uint32_t)rally_shared[offset + 2] << 16) | ((uint32_t)rally_shared[offset + 3] << 24);
}

static void set_state_dword(unsigned offset, uint32_t value)
{
    for (unsigned i = 0; i < 4; ++i) {
        rally_shared[offset + i] = (uint8_t)value;
        value >>= 8;
    }
}

static uint8_t next_from_start(void)
{
    /* The idle sequence and demo circuit table start at original image offset 0x0bcc. */
    static const uint8_t attract_stages[] = {STAGE_ROLLING, STAGE_HISCORE, STAGE_BIGI};
    static const uint16_t attract_circuits[] = {2, 3, 0x0103};
    uint8_t next = rally_shared[CONTROL_RESULT];

    switch (next) {
    case STAGE_SETUP:
        set_state_dword(CONTROL_RESULT, 0);
        break;
    case STAGE_HISCORE:
        attract_stage_index = 2;
        set_state_dword(CONTROL_RESULT, 1);
        break;
    case STAGE_BIGI:
        next = attract_stages[attract_stage_index];
        if (++attract_stage_index == sizeof attract_stages / sizeof attract_stages[0])
            attract_stage_index = 0;
        if (next == STAGE_ROLLING) {
            set_state_dword(CONTROL_CIRCUIT, ~(uint32_t)attract_circuits[attract_circuit_index]);
            set_state_dword(CONTROL_MARKER, UINT32_C(0x12345678));
            if (++attract_circuit_index == sizeof attract_circuits / sizeof attract_circuits[0])
                attract_circuit_index = 0;
        } else if (next == STAGE_HISCORE) {
            set_state_dword(CONTROL_RESULT, 0);
        }
        break;
    }
    return next;
}

static void seed_initial_gov_records(void)
{
    /* The GOV handler at 0x0cbe seeds these records until ROAD has run. */
    static const uint8_t ranks[] = {9, 9, 8, 1, 5, 2, 7, 8};
    static const uint16_t times[] = {0x1369, 0x13f6, 0x1400, 0, 0x1428, 0, 0, 0};

    for (unsigned i = 0; i < sizeof ranks / sizeof ranks[0]; ++i) {
        const unsigned offset = i * CAR_BYTES;
        set_state_dword(offset, i);
        rally_shared[offset + 4] = (rally_shared[offset + 4] & 0xfe) | (i == 0);
        set_state_dword(offset + 8, ranks[i]);
        set_state_dword(offset + 16, times[i]);
    }
    set_state_dword(20, 0x582);
    set_state_dword(CONTROL + 3, UINT32_C(0xffffffff));
    set_state_dword(CONTROL_CIRCUIT, UINT32_C(0xfffffcfc));
    set_state_dword(CONTROL_RESULT, 3);
}

uint8_t rally_dispatch(uint8_t stage)
{
    if (stage >= sizeof scene_paths / sizeof scene_paths[0])
        return STAGE_EXIT;

    if (stage == STAGE_GOV && gov_initial_records)
        seed_initial_gov_records();

    const uint8_t use_shared = stage != STAGE_FADE_TO_SPLIT && stage != STAGE_TRACKER_INIT
        && stage != STAGE_TRACKER_UNINIT;
    rally_exec_scene(scene_paths[stage], use_shared);

    switch (stage) {
    case STAGE_ROAD:
        gov_initial_records = 0;
        return rally_shared[CONTROL_RESULT] == STAGE_GOV ? STAGE_HISORT : rally_shared[CONTROL_RESULT];
    case STAGE_START:
        return next_from_start();
    case STAGE_SETUP:
        if (state_dword(CONTROL_RESULT) == 1) {
            set_state_dword(CONTROL_RESULT, 0);
            return STAGE_FADE_TO_SPLIT;
        }
        set_state_dword(CONTROL_RESULT, 1);
        return STAGE_START;
    case STAGE_INTRO2:
        switch (state_dword(CONTROL_RESULT)) {
        case 0: return STAGE_BOINK;
        case 1: return STAGE_START;
        default: return STAGE_EXIT;
        }
    case STAGE_BOINK:
        return STAGE_ROAD;
    case STAGE_BIGI:
        return state_dword(CONTROL_RESULT) <= 1 ? STAGE_START : STAGE_EXIT;
    case STAGE_GOV:
        if (gov_initial_records)
            return STAGE_EXIT;
        switch (state_dword(CONTROL_RESULT)) {
        case 0: return STAGE_BOINK;
        case 1: return STAGE_START;
        case 2: return STAGE_CREDITS;
        default: return STAGE_EXIT;
        }
    case STAGE_SPLIT:
        set_state_dword(CONTROL_SPLIT_VALUE, UINT32_C(0xffffffff));
        return STAGE_BIGI;
    case STAGE_FADE_TO_MENU:
        rally_set_video_mode(0x13);
        return STAGE_START;
    case STAGE_FADE_TO_SPLIT:
        rally_set_video_mode(0x13);
        return STAGE_SPLIT;
    case STAGE_HISORT:
        return STAGE_GOV;
    case STAGE_HISCORE:
    case STAGE_ROLLING:
        set_state_dword(CONTROL_RESULT, 1);
        return STAGE_START;
    case STAGE_TRACKER_UNINIT:
        return STAGE_EXIT;
    case STAGE_TRACKER_INIT:
    case STAGE_CREDITS:
        return STAGE_START;
    }
    return STAGE_EXIT;
}
