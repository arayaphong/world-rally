/* Run the COM's test body and record the return state and both data segments. */
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <x86emu.h>

enum { psp = 0x1000, com_origin = 0x100, com_size = 0xb00, ram_size = 0x40000 };

struct checkpoint {
    unsigned return_ip;
    bool failed;
};

static bool load(const char *path, uint8_t *target, size_t size)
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

static int at_return(x86emu_t *emu)
{
    const struct checkpoint *checkpoint = emu->_private;
    return emu->x86.R_CS == psp && emu->x86.R_IP == checkpoint->return_ip;
}

static int unexpected_interrupt(x86emu_t *emu, uint8_t vector, unsigned type)
{
    struct checkpoint *checkpoint = emu->_private;
    fprintf(stderr, "interrupt %02x type %x at %04x:%04x\n", vector, type,
            emu->x86.saved_cs, emu->x86.saved_eip);
    checkpoint->failed = true;
    x86emu_stop(emu);
    return 1;
}

static bool capture(uint8_t *ram, unsigned start, unsigned return_ip)
{
    x86emu_t *emu = x86emu_new(0, 0);
    if (!emu) {
        return false;
    }
    struct checkpoint checkpoint = {.return_ip = return_ip};
    emu->_private = &checkpoint;
    for (unsigned offset = 0; offset < ram_size; offset += X86EMU_PAGE_SIZE) {
        x86emu_set_page(emu, offset, ram + offset);
        x86emu_set_perm(emu, offset, offset + X86EMU_PAGE_SIZE - 1,
                        X86EMU_PERM_RWX | X86EMU_PERM_VALID);
    }
    x86emu_set_seg_register(emu, emu->x86.R_CS_SEL, psp);
    x86emu_set_seg_register(emu, emu->x86.R_DS_SEL, psp);
    x86emu_set_seg_register(emu, emu->x86.R_SS_SEL, psp);
    emu->x86.R_IP = start;
    emu->x86.R_EFLG = 0x202;
    emu->max_instr = 12000000;
    x86emu_set_code_handler(emu, at_return);
    x86emu_set_intr_handler(emu, unexpected_interrupt);
    const unsigned stop = x86emu_run(emu, X86EMU_RUN_MAX_INSTR);
    const bool returned = !checkpoint.failed && (stop & X86EMU_RUN_NO_CODE) && at_return(emu);
    if (!returned) {
        fprintf(stderr, "fixture stop=%x CS:IP=%04x:%04x\n", stop, emu->x86.R_CS, emu->x86.R_IP);
    }
    const uint32_t registers[] = {
        emu->x86.R_EAX, emu->x86.R_EBX, emu->x86.R_ECX, emu->x86.R_EDX,
        emu->x86.R_ESI, emu->x86.R_EDI, emu->x86.R_EBP, emu->x86.R_ESP,
    };
    const uint16_t segments_and_flags[] = {
        emu->x86.R_CS, emu->x86.R_DS, emu->x86.R_ES, emu->x86.R_FS, emu->x86.R_FLG,
    };
    x86emu_done(emu);
    return returned && fwrite(registers, sizeof(registers), 1, stdout) == 1 &&
           fwrite(segments_and_flags, sizeof(segments_and_flags), 1, stdout) == 1 &&
           fwrite(ram + 0x20000, 0x20000, 1, stdout) == 1 && fflush(stdout) == 0;
}

int main(int argc, char **argv)
{
    if (argc != 6) {
        fprintf(stderr, "Usage: %s COM INPUT START_IP RETURN_IP INPUT_IP\n", argv[0]);
        return 2;
    }
    const unsigned start = strtoul(argv[3], NULL, 16);
    const unsigned return_ip = strtoul(argv[4], NULL, 16);
    const unsigned input = strtoul(argv[5], NULL, 16);
    uint8_t *ram = calloc(1, ram_size);
    uint8_t *program = ram ? ram + (psp << 4) : NULL;
    const bool ok = program && input >= com_origin && input <= com_origin + com_size - 12 &&
                    load(argv[1], program + com_origin, com_size) &&
                    load(argv[2], program + input, 12) && capture(ram, start, return_ip);
    free(ram);
    return !ok;
}
