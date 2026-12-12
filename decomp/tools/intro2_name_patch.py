"""Install the INTRO2 three-character editor beneath the shipped name display."""

SOURCES = ("intro2_name_abi.S", "intro2_name.c")
DEFINITIONS = {"intro2_draw_name": 0x2c890, "intro2_name_legacy_sound": 0x4a481}
HOOKS = ((0x2c834, "e8d2030000", 0xe8, "intro2_name_frame_abi"),)
