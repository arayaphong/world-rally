"""Route all six joystick button callbacks through one C input loop."""

from check_road_le_c_call import branch


SOURCES = ("setup_button_binding_abi.S", "setup_button_binding.c")
DEFINITIONS = {}
CALLBACK = 0x35a8f
CALLBACK_STRIDE = 0x167
CALLBACK_COUNT = 6

CALLBACKS = tuple(CALLBACK + i * CALLBACK_STRIDE for i in range(CALLBACK_COUNT))
# PUSHAD, PUSH ESI, then CALL the frame wait. This prefix has no LE fixups.
HOOKS = tuple((offset, "6056" + branch(b"\xe8", offset + 2, 0x104de), 0xe9, "setup_button_binding_abi")
              for offset in CALLBACKS)
