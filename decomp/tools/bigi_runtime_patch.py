"""Shared PMODE/W runtime, file setup, IRQs and the BIGI scene lifecycle."""

SOURCES = ("bigi_runtime.c", "bigi_runtime_abi.S", "hiscore_runtime.c", "hiscore_grip.c", "hiscore.c")
CPPFLAGS = {name: ("-DWRF_BIGI_RUNTIME",) for name in SOURCES if name.endswith(".c")}
PRUNE = {"hiscore.c": (
    "hiscore_asset_error", "hiscore_load_fonts", "hiscore_key_event", "hiscore_timer_irq",
    "hiscore_timer_start", "hiscore_timer_stop", "hiscore_timer_prime", "hiscore_timer_wait",
    "hiscore_measure_display", "hiscore_configure_split",
)}
DEFINITIONS = {
    "bigi_le_prepare_frame": 0x6b974, "bigi_le_poll_frame": 0x6c676,
    "bigi_le_calibrate": 0x21611, "bigi_le_restore_state": 0x6b86d,
    "bigi_le_timer_irq": 0x22dad, "bigi_le_timer_chain": 0x22f02,
    "bigi_le_keyboard_ack": 0x819, "bigi_le_grip_link": 0x21a06, "bigi_le_grip_unlink": 0x21c33,
    "bigi_play_wav": 0x22071, "bigi_stop_wav": 0x2208e,
}
HOOKS = (
    (0x22b79, "e8e2d7fdff", 0xe8, "bigi_runtime_abi"),
    (0x22b95, "e8fd090000", 0xe8, "bigi_setup_abi"),
    (0x22bbe, "e8511cffff", 0xe9, "bigi_run_abi"),
    (0x22d41, "fbb000e621", 0xe9, "bigi_exit_abi"),
    (0x7ab, "60e460803d", 0xe9, "bigi_keyboard_irq"),
    (0x22ea8, "e8a7efffff", 0xe8, "bigi_grip_poll_abi"),
)
