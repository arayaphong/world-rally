"""Redirect BIGI's opening setup and per-frame driver into C."""
SOURCES = ("bigi_scene.c", "bigi_scene_draw.c", "bigi_scene_palette.c", "bigi_scene_abi.S")
DEFINITIONS = {"bigi_write_handoff": 0x6b86d}
HOOKS = (
    (0x6c684, "e917f4ffff", 0xe9, "bigi_scene_tick_abi"),
)
