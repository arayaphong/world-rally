"""Link the INTRO2 configuration reader to the prepared DOS image."""

SOURCES = ("intro2_settings_abi.S", "intro2_settings.c")
DEFINITIONS = {
    "intro2_dos_open": 0x803,
    "intro2_read_roots": 0x239e7,
    "intro2_dos_select_directory": 0x23998,
    "intro2_start_grip": 0x2204c,
}
HOOKS = ((0x23a37, "60e8aaffffff", 0xe9, "intro2_read_settings_abi"),)
