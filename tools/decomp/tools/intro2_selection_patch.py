"""Connect the two legacy selectors to the C input and state routines."""

SOURCES = ("intro2_selection.c", "intro2_selection_abi.S")
DEFINITIONS = {"intro2_selection_sound": 0x4a481, "intro2_shortcut_notice": 0x2e0be}

# Move/accept entries start with PUSHAD or PUSH EDX and an absolute CMP.
# Its relocated operand is retained. The old guard at entry + 8 is dead
# after the short jump and has room for a near jump to the compiled payload.
RAW_EDITS = (
    (0x2d5a7, "6083", "eb06"),
    (0x2d722, "5283", "eb06"),
    (0x2c198, "6083", "eb06"),
    (0x2c401, "5283", "eb06"),
)
HOOKS = (
    (0x2d5af, "0f855f010000", 0xe9, "intro2_cup_move_abi"),
    (0x2d72a, "0f85e4000000", 0xe9, "intro2_cup_accept_abi"),
    (0x2c1a0, "0f8551020000", 0xe9, "intro2_driver_move_abi"),
    (0x2c409, "0f85c9000000", 0xe9, "intro2_driver_accept_abi"),
    (0x2df3a, "81c3c0000000", 0xe9, "intro2_cup_commit_abi"),
    (0x2df66, "60e4600fbae007", 0xe9, "intro2_track_shortcut_abi"),
    (0x2c866, "83c01c8b00", 0xe9, "intro2_driver_commit_abi"),
)
