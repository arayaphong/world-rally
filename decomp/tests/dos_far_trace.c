/* Execute the DOS fixture through its far return and record the CPU and I/O trace. */
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <x86emu.h>

enum { psp = 0x1000, data_seg = 0x2000, ram_size = 0x40000, state_words = 12 };

struct capture {
    FILE *output;
    x86emu_memio_handler_t previous_io;
    const uint8_t *inputs;
    size_t input_count;
    unsigned event_count;
    bool failed;
    uint16_t return_ip;
};

static unsigned memory_io(x86emu_t *emu, uint32_t address, uint32_t *value, unsigned type)
{
    struct capture *capture = emu->_private;
    const unsigned operation = type & 0xff00;
    const bool reading = operation == X86EMU_MEMIO_I;
    if (!reading && operation != X86EMU_MEMIO_O) {
        return capture->previous_io(emu, address, value, type);
    }
    if (reading && capture->event_count < capture->input_count) {
        *value = capture->inputs[capture->event_count];
    } else if (reading || capture->inputs) {
        fprintf(stderr, "unexpected %s at port %04x (event %u)\n",
                reading ? "IN" : "OUT", address, capture->event_count + 1);
        capture->failed = true;
        x86emu_stop(emu);
        return 1;
    }
    if ((type & 0xff) == X86EMU_MEMIO_8) {
        const uint8_t event[] = {address & 0xff, address >> 8, *value};
        if (fwrite(event, 1, 3, capture->output) == 3) {
            ++capture->event_count;
            return 0;
        }
    }
    capture->failed = true;
    x86emu_stop(emu);
    return 1;
}

static int stop_at_far_return(x86emu_t *emu)
{
    const struct capture *capture = emu->_private;
    return emu->x86.R_CS == psp && emu->x86.R_IP == capture->return_ip;
}

static int unexpected_interrupt(x86emu_t *emu, uint8_t vector, unsigned type)
{
    struct capture *capture = emu->_private;
    fprintf(stderr, "interrupt %02x type %x at %04x:%04x\n", vector, type,
            emu->x86.saved_cs, emu->x86.saved_eip);
    capture->failed = true;
    x86emu_stop(emu);
    return 1;
}

static bool load_file(const char *path, uint8_t *target, size_t size)
{
    FILE *file = fopen(path, "rb");
    if (!file) {
        perror(path);
        return false;
    }
    const bool ok = fread(target, 1, size, file) == size && fgetc(file) == EOF && !ferror(file);
    fclose(file);
    return ok;
}

static bool run_fixture(uint8_t *ram, struct capture *capture, uint16_t start)
{
    x86emu_t *emu = x86emu_new(0, 0);
    if (!emu) {
        return false;
    }
    capture->previous_io = emu->memio;
    emu->_private = capture;
    for (unsigned offset = 0; offset < ram_size; offset += X86EMU_PAGE_SIZE) {
        x86emu_set_page(emu, offset, ram + offset);
        x86emu_set_perm(emu, offset, offset + X86EMU_PAGE_SIZE - 1,
                        X86EMU_PERM_RWX | X86EMU_PERM_VALID);
    }
    x86emu_set_seg_register(emu, emu->x86.R_CS_SEL, psp);
    x86emu_set_seg_register(emu, emu->x86.R_DS_SEL, psp);
    x86emu_set_seg_register(emu, emu->x86.R_SS_SEL, psp);
    emu->x86.R_SP = 0x7ffc;
    emu->x86.R_IP = start;
    emu->x86.R_EFLG = 0x202;
    emu->max_instr = 12000000;
    x86emu_set_memio_handler(emu, memory_io);
    x86emu_set_code_handler(emu, stop_at_far_return);
    x86emu_set_intr_handler(emu, unexpected_interrupt);
    const unsigned stop = x86emu_run(emu, X86EMU_RUN_MAX_INSTR);
    if (capture->failed || !(stop & X86EMU_RUN_NO_CODE) || !stop_at_far_return(emu)) {
        fprintf(stderr, "fixture did not reach the far return, stop=%x CS:IP=%04x:%04x\n",
                stop, emu->x86.R_CS, emu->x86.R_IP);
        x86emu_done(emu);
        return false;
    }
    const uint32_t state[] = {
        emu->x86.R_EAX, emu->x86.R_EBX, emu->x86.R_ECX, emu->x86.R_EDX,
        emu->x86.R_ESI, emu->x86.R_EDI, emu->x86.R_EBP, emu->x86.R_ESP,
        emu->x86.R_DS, emu->x86.R_ES, emu->x86.R_EFLG & 0xed5, capture->event_count,
    };
    x86emu_done(emu);
    for (unsigned offset = 0; offset < 0x10000; ++offset) {
        if (ram[data_seg * 16 + offset] != ((offset ^ (offset >> 8) ^ 0x5a) & 0xff)) {
            fprintf(stderr, "source palette altered at %04x\n", offset);
            return false;
        }
    }
    return fseek(capture->output, 0, SEEK_SET) == 0 &&
           fwrite(state, sizeof(state[0]), state_words, capture->output) == state_words;
}

int main(int nargs, char **arg)
{
    if (nargs != 7 && nargs != 8) {
        fprintf(stderr, "Usage: %s COM INPUT START_IP RETURN_IP INPUT_IP TRACE [RETRACE]\n", arg[0]);
        return 2;
    }
    const unsigned input = strtoul(arg[5], NULL, 16);
    uint8_t *ram = calloc(1, ram_size);
    if (!ram || input < 0x100 || input > 0x9f8 ||
        !load_file(arg[1], ram + psp * 16 + 0x100, 0x900) ||
        !load_file(arg[2], ram + psp * 16 + input, 8)) {
        fprintf(stderr, "invalid test COM or input fixture\n");
        free(ram);
        return 1;
    }
    FILE *output = fopen(arg[6], "wb");
    if (!output) {
        perror(arg[6]);
        free(ram);
        return 1;
    }
    struct capture capture = {.output = output, .return_ip = strtoul(arg[4], NULL, 16)};
    uint8_t retrace[258];
    if (nargs == 8) {
        FILE *input_file = fopen(arg[7], "rb");
        const size_t size = input_file ? fread(retrace, 1, sizeof(retrace), input_file) : 0;
        const bool valid = input_file && size >= 4 && fgetc(input_file) == EOF && !ferror(input_file);
        if (input_file) {
            fclose(input_file);
        }
        if (!valid) {
            fprintf(stderr, "invalid CRT base and input samples\n");
            fclose(output);
            free(ram);
            return 1;
        }
        memcpy(ram + 0x463, retrace, 2);
        capture.inputs = retrace + 2;
        capture.input_count = size - 2;
    }
    const uint32_t placeholder[state_words] = {0};
    const bool ok = fwrite(placeholder, sizeof(placeholder[0]), state_words, output) == state_words &&
                    run_fixture(ram, &capture, strtoul(arg[3], NULL, 16));
    const int output_failed = fclose(output) != 0;
    free(ram);
    return !ok || output_failed;
}
