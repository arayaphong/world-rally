"""Bind SETUP's original call sites to C config and resource loaders."""

SOURCES = ("setup_config_io_abi.S", "setup_config_io.c")
DEFINITIONS = {
    "setup_dos_directory": 0x32983,
    "setup_dos_open": 0x1012a,
    "setup_dos_create": 0x10114,
    "setup_dos_close": 0x101b2,
    "setup_dos_size": 0x101c4,
    "setup_dos_read": 0x10205,
    "setup_dos_write": 0x10217,
    "setup_dos_cfg_exists": 0x1053b,
}
HOOKS = (
    (0x387da, "e80ea2ffff", 0xe8, "setup_load_config_abi"),
    (0x38b4e, "e8ff9effff", 0xe8, "setup_write_settings"),
    (0x36806, "e82d000000", 0xe8, "setup_language_abi"),
    (0x38820, "e813e0ffff", 0xe8, "setup_language_abi"),
    (0x37d68, "e82d000000", 0xe8, "setup_key_names_abi"),
    (0x3883c, "e859f5ffff", 0xe8, "setup_key_names_abi"),
)
