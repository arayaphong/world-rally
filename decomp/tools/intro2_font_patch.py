"""Use the shared COD interpreter for text supplied by the existing DOS menus."""

SOURCES = ("intro2_font_abi.S", "hiscore.c")
CPPFLAGS = {"hiscore.c": ("-DWRF_INTRO2_COD",)}
PRUNE = {"hiscore.c": ("hiscore_draw_text",)}
DEFINITIONS = {}
HOOKS = ((0x14957, "6057500fb600", 0xe9, "intro2_draw_text_abi"),)
