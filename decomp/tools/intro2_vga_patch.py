"""Install C VGA operations below the existing INTRO2 menu."""
SOURCES = ("intro2_vga_abi.S", "intro2_vga.c")
DEFINITIONS = {"intro2_advance_background": 0x24bbd}
HOOKS = (
    (0x2ed9b, "b9803e0000f3a5", 0xe8, "intro2_frame_copy_abi"),
    (0x2edaf, "b9803e00002bc0f3ab", 0xe8, "intro2_frame_clear_abi"),
    (0x9ba, "665266bac803", 0xe9, "intro2_rgb8_dac_abi"),
    (0x2e59a, "665266bac803", 0xe9, "intro2_rgb6_dac_abi"),
    (0x2e5b8, "60b900030000", 0xe9, "intro2_quantize_abi"),
    (0x2d553, "e87b100000", 0xe8, "intro2_fade_reset_abi"),
    (0x2f07b, "e88ff5ffff", 0xe8, "intro2_fade_step_abi"),
    (0x2f08a, "e8cf53ffff", 0xe8, "intro2_background_abi"),
)
