/* The VGA check takes the mode returned by BIOS INT 10h, AH=0Fh. */
#ifndef VGA_EXPECTED_MODE
#define VGA_EXPECTED_MODE 0x13
#endif

unsigned vga_mode_is_expected(unsigned mode)
{
    return mode == VGA_EXPECTED_MODE;
}
