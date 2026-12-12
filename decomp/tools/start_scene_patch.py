"""START menu initialization and all display-frame dispatches in the DOS LE."""
SOURCES = ("start_scene.c", "start_scene_abi.S")
HOOKS = (
    (0x24a14, "e8cffeffff", 0xe9, "start_open_abi"),
    (0x4fe70, "e9c34dfdff", 0xe9, "start_tick_abi"),
)
DEFINITIONS = {
    "start_dos_open": 0x8c2, "start_dos_size": 0x933,
    "start_dos_read": 0x974, "start_dos_close": 0x921, "start_handoff_stores": 0x24fd3,
}
