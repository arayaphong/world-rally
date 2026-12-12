"""Link SETUP control state and calibration math to the shipped DOS input paths."""

SOURCES = ("setup_controls_platform_abi.S", "setup_controls_platform.c")
DEFINITIONS = {
    "setup_legacy_sample_gameport": 0x311D7,
    "setup_legacy_calibration_finish": 0x313B4,
    "setup_legacy_controls_redraw": 0x34304,
    "setup_legacy_encode_return": 0x32BDA,
}
HOOKS = (
    (0x32ABA, "0f85aa000000", 0xE9, "setup_encode_controls_abi"),
    (0x3408F, "e8d1d1ffff", 0xE8, "setup_gameport_thresholds_abi"),
    (0x34270, "e8f0cfffff", 0xE8, "setup_gameport_thresholds_abi"),
    (0x34DF4, "e86cc4ffff", 0xE8, "setup_gameport_thresholds_abi"),
    (0x38A71, "e8ef87ffff", 0xE8, "setup_gameport_thresholds_abi"),
)
