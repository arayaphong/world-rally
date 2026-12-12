"""Route the six DOS joystick sample handlers through the same C binding code."""

SOURCES = ("setup_button_binding_abi.S", "setup_button_binding.c")
CALLBACK_STRIDE = 0x167
CALLBACK_COUNT = 6
SAMPLE = 0x35b4c
WAIT = 0x35b14
DISABLED = 0x35bf4
GRIP = 0x35b75
ANALOG = 0x35baf
TRAMPOLINE = 0x35b9c

DEFINITIONS = {
    f"setup_binding_{index}_{name}": address + index * CALLBACK_STRIDE
    for index in range(CALLBACK_COUNT)
    for name, address in (("wait", WAIT), ("disabled", DISABLED), ("grip", GRIP), ("analog", ANALOG))
}
HOOKS = tuple((TRAMPOLINE + index * CALLBACK_STRIDE, "0f8472ffffff", 0xe9, f"setup_button_binding_{index}_abi")
              for index in range(CALLBACK_COUNT))
# The original GrIP status check starts with a two-byte opcode and an LE fixup.
# The original near conditional branch supplies six fixup-free bytes for a JMP.
RAW_EDITS = tuple((SAMPLE + index * CALLBACK_STRIDE, "833d", "eb4e") for index in range(CALLBACK_COUNT))
