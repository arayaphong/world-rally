"""Route generic INTRO2 scene startup, stage dispatch and exit through C."""

SOURCES = ("intro2_lifecycle_abi.S", "intro2_lifecycle.c")
DEFINITIONS = {
    "intro2_scene_load_state": 0x2ed3b,
    "intro2_scene_save_state": 0x2ed61,
    "intro2_scene_load_background": 0x242e0,
    "intro2_scene_load_drivers": 0x2bc04,
    "intro2_scene_load_cups": 0x2d174,
    "intro2_scene_prepare_driver": 0x2bd85,
    "intro2_scene_prepare_cup": 0x2d444,
    "intro2_scene_frame_preamble": 0x2f07b,
    "intro2_legacy_cup_step": 0x2de53,
    "intro2_legacy_driver_step": 0x2c711,
    "intro2_legacy_set_lineup": 0x2ee68,
}
HOOKS = (
    (0x2eec6, "b800000000", 0xe9, "intro2_setup_scene_abi"),
    (0x2f0a3, "e8abedffff", 0xe9, "intro2_run_stage_abi"),
    (0x59f70, "e9be50fdff", 0xe9, "intro2_cancel_scene_abi"),
)
# The four bytes after CMP's opcode are covered by a loader fixup.
RAW_EDITS = ((0x2f08f, "833d", "eb12"),)
