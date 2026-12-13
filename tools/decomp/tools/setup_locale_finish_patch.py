"""Connect the shipped locale rows to C configuration and label updates."""

SOURCES = ("setup_locale_finish_abi.S", "setup_locale_finish.c")
DEFINITIONS = {"setup_locale_abort": 0x38bf0}
HOOKS = (
    # The original A2 opcode is the fifth byte. Its operand starts a fixup
    # immediately after the jump, so leave the now unreachable operand intact.
    (0x367fd, "508b4608a2", 0xe9, "setup_accept_language_abi"),
    (0x37d5f, "508b4608a2", 0xe9, "setup_accept_keyboard_abi"),
    (0x38ba0, "e87aa6ffff", 0xe8, "setup_refresh_locale_abi"),
)
