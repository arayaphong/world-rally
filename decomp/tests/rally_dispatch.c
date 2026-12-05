/* Compare all original handlers with the C dispatcher using scripted child state. */
#include "rally.h"

#include <assert.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <x86emu.h>

enum {
    shared_size = 219, shared_offset = 0x610, result_offset = 0xcb,
    game_segment = 0x1000, game_base = game_segment * 16, vga_state = 0xafa00,
    dos_root = 0x974, dos_exec = 0x9eb, table = 0x4f3, stage_offset = 0x4f1,
    initial_gov = 0x8fb, sentinel = 0x2000, ram_size = 0xb0000, image_size = 0x1260
};

struct capture {
    char filename[32];
    char calls[4];
    unsigned call_count;
    uint8_t outgoing[shared_size];
};

uint8_t rally_shared[shared_size];
static uint8_t child_state[shared_size];
static uint8_t original_ram[ram_size];
static struct capture original_call, translated_call;

static void record(struct capture *capture, char operation)
{
    assert(capture->call_count < sizeof capture->calls - 1);
    capture->calls[capture->call_count++] = operation;
}

static void record_exec(struct capture *capture, const char *name)
{
    assert(strlen(name) < sizeof capture->filename);
    strcpy(capture->filename, name);
    record(capture, 'E');
}

void rally_exec_scene(const char *name, uint8_t shared)
{
    record(&translated_call, 'C');
    record_exec(&translated_call, name);
    if (shared) {
        memcpy(translated_call.outgoing, rally_shared, shared_size);
        memcpy(rally_shared, child_state, shared_size);
    }
}

void rally_set_video_mode(uint8_t mode)
{
    assert(mode == 0x13);
    record(&translated_call, 'V');
}

static int observe_original(x86emu_t *emu)
{
    assert(emu->x86.R_CS == game_segment);
    switch (emu->x86.R_IP) {
    case dos_root:
        record(&original_call, 'C');
        break;
    case dos_exec:
        record_exec(&original_call, (char *)original_ram + game_base + emu->x86.R_DX);
        /* The original copy routines carry these bytes in and out of VGA RAM. */
        memcpy(original_call.outgoing, original_ram + vga_state, shared_size);
        memcpy(original_ram + vga_state, child_state, shared_size);
        break;
    case sentinel:
        return 1;
    }
    return 0;
}

static int observe_video(x86emu_t *emu, uint8_t vector, unsigned type)
{
    (void)type;
    assert(vector == 0x10 && emu->x86.R_AX == 0x13);
    record(&original_call, 'V');
    return 1;
}

static uint16_t read_u16(const uint8_t *address)
{
    return address[0] | (address[1] << 8);
}

static void store_result(uint32_t value)
{
    for (unsigned i = 0; i < 4; ++i) {
        child_state[result_offset + i] = value;
        value >>= 8;
    }
}

static void initialize_original(const char *executable)
{
    uint8_t header[0x200];
    FILE *file = fopen(executable, "rb");
    assert(file && fread(header, 1, sizeof header, file) == sizeof header);
    assert(header[0] == 'M' && header[1] == 'Z' && read_u16(header + 8) * 16 == sizeof header);
    assert(read_u16(header + 6) == 0);
    assert(fread(original_ram + game_base, 1, image_size, file) == image_size && fgetc(file) == EOF);
    fclose(file);
    assert(original_ram[game_base + dos_root] == 0x53);
    assert(original_ram[game_base + dos_exec] == 0xbf);
    /* Observe these service entries, then return without invoking DOS. */
    original_ram[game_base + dos_root] = 0xc3;
    original_ram[game_base + dos_exec] = 0xc3;
    original_ram[game_base + initial_gov] = 1;
}

static uint8_t run_original(uint8_t stage)
{
    x86emu_t *emu = x86emu_new(0, 0);
    assert(emu);
    for (unsigned offset = 0; offset < sizeof original_ram; offset += X86EMU_PAGE_SIZE) {
        x86emu_set_page(emu, offset, original_ram + offset);
        x86emu_set_perm(emu, offset, offset + X86EMU_PAGE_SIZE - 1,
                        X86EMU_PERM_RWX | X86EMU_PERM_VALID);
    }
    x86emu_set_seg_register(emu, emu->x86.R_CS_SEL, game_segment);
    x86emu_set_seg_register(emu, emu->x86.R_DS_SEL, game_segment);
    x86emu_set_seg_register(emu, emu->x86.R_ES_SEL, game_segment);
    x86emu_set_seg_register(emu, emu->x86.R_SS_SEL, game_segment);
    emu->x86.R_SP = 0x7ffe;
    emu->x86.R_IP = read_u16(original_ram + game_base + table + 2 * stage);
    emu->x86.R_EFLG = 0x202;
    emu->max_instr = 10000;
    x86emu_write_word(emu, game_base + 0x7ffe, sentinel);
    x86emu_set_code_handler(emu, observe_original);
    x86emu_set_intr_handler(emu, observe_video);
    const unsigned stop = x86emu_run(emu, X86EMU_RUN_MAX_INSTR);
    assert((stop & X86EMU_RUN_NO_CODE) && emu->x86.R_IP == sentinel && emu->x86.R_SP == 0x8000);
    x86emu_done(emu);
    return original_ram[game_base + stage_offset];
}

static unsigned cases;
static void check(uint8_t stage, uint32_t result)
{
    memset(&original_call, 0, sizeof original_call);
    memset(&translated_call, 0, sizeof translated_call);
    for (unsigned i = 0; i < shared_size; ++i) {
        rally_shared[i] = i * 37 + cases * 53;
        child_state[i] = i * 17 + cases * 23;
    }
    store_result(result);
    memcpy(original_ram + game_base + shared_offset, rally_shared, shared_size);
    memset(original_ram + vga_state, 0, shared_size);
    const uint8_t original_next = run_original(stage);
    const uint8_t translated_next = rally_dispatch(stage);
    if (original_next != translated_next
            || strcmp(original_call.filename, translated_call.filename)
            || strcmp(original_call.calls, translated_call.calls)
            || memcmp(original_call.outgoing, translated_call.outgoing, shared_size)
            || memcmp(original_ram + game_base + shared_offset, rally_shared, shared_size)) {
        fprintf(stderr, "Mismatch in case %u: stage=%u child_result=%08x next=%u/%u call=%s/%s\n",
                cases, stage, result, original_next, translated_next, original_call.calls,
                translated_call.calls);
        abort();
    }
    ++cases;
}

int main(int argc, char **argv)
{
    if (argc != 2) {
        fprintf(stderr, "Usage: %s RALLY.EXE\n", argv[0]);
        return 2;
    }
    initialize_original(argv[1]);
    check(6, 0);
    const uint32_t outcomes[] = {0, 1, 2, 3, 4, 5, 6, 12, 13, 14, 15, 0xff,
                                 0xffffff01, 0x11110006, 0x11110005};
    for (uint8_t stage = 0; stage < 16; ++stage) {
        for (unsigned i = 0; i < sizeof outcomes / sizeof outcomes[0]; ++i)
            check(stage, outcomes[i]);
    }
    for (unsigned i = 0; i < 11; ++i)
        check(1, 5);
    printf("PASS %u original-vs-C dispatch cases across 16 table entries\n", cases);
    puts("Compared next stage, child path, service order, 219 outgoing and 219 returned bytes");
}
