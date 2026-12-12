"""Route DOS sound validation and warning acknowledgment through C."""

SOURCES = ("setup_sound_platform_abi.S", "setup_sound_platform.c")
DEFINITIONS = {"setup_sound_warning_frame": 0x3388a}
HOOKS = ((0x33862, "e8c1ff0200", 0xe9, "setup_accept_sound_abi"),)
# The first absolute operand at +2 belongs to an LE fixup. Jump over
# it to the old GF1 call slot, which has room for the relative branch.
RAW_EDITS = (
    (0x3381c, "50a0", "eb44"),
    # Return after drawing a single warning frame, before reading the last
    # keyboard byte. The four-byte operand of the replaced MOV is an LE fixup.
    (0x33981, "a0", "c3"),
)
