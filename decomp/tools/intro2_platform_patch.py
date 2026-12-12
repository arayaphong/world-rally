"""Replace INTRO2's IRQ1 and IRQ0 scan decoding with the shared keyboard C."""

SOURCES = ("intro2_platform_abi.S", "hiscore.c")
CPPFLAGS = {"hiscore.c": ("-DWRF_INTRO2_KEYBOARD",)}
PRUNE = {"hiscore.c": ("hiscore_key_event",)}
DEFINITIONS = {"intro2_keyboard_ack": 0xb1f, "intro2_timer_resume": 0x23328}
HOOKS = (
    (0xab1, "60e460803d", 0xe9, "intro2_keyboard_irq"),
    (0x23316, "0fb6d880e37f", 0xe9, "intro2_timer_keyboard"),
)
# The decoder's entry follows IN AL,60h and has a loader fixup at +2.
# Jump over that fixup to a dead instruction with room for the rel32 hook.
RAW_EDITS = ((0x232bd, "803d", "eb57"),)
