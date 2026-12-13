"""Object-1 bindings for START's DOS runtime, tracker and prepared WAV engine."""

from bigi_audio_patch import rebuild_scene_wav

SOURCES = ("start_runtime.c", "start_runtime_abi.S", "bigi_audio.c", "hiscore_runtime.c",
           "hiscore_grip.c", "hiscore.c")
CPPFLAGS = {name: ("-DWRF_START_RUNTIME",) for name in SOURCES if name.endswith(".c")}
PRUNE = {"hiscore.c": (
    "hiscore_asset_error", "hiscore_load_fonts", "hiscore_key_event", "hiscore_timer_irq",
    "hiscore_timer_start", "hiscore_timer_stop", "hiscore_timer_prime", "hiscore_timer_wait",
    "hiscore_measure_display", "hiscore_configure_split",
)}
DEFINITIONS = {
    "start_le_prepare_frame": 0x24a14, "start_le_poll_frame": 0x4fe62,
    "start_le_calibrate": 0x219d5, "start_le_restore_state": 0x2490e,
    "start_le_timer_irq": 0x232eb, "start_le_timer_chain": 0x2345e,
    "start_le_keyboard_ack": 0xbde, "start_le_grip_link": 0x21e0a, "start_le_grip_unlink": 0x22037,
    "start_play_wav": 0x22475, "start_stop_wav": 0x22492, "start_volume": 0x226f9,
    "bigi_audio_retrace": 0xa57, "bigi_audio_set_volume": 0x226f9,
    "start_le_mixer_open": 0x3fa61, "start_le_mixer_close": 0x3faaa,
    "start_le_mixer_start": 0x3faf3, "start_le_mixer_stop": 0x3fb8f,
    "start_le_decode_song": 0x3fc55, "start_le_decode_effects": 0x3fd76,
    "start_le_mod_start": 0x40240, "start_le_mod_stop": 0x402e2,
}
HOOKS = (
    (0x22f7d, "e8a3d7fdff", 0xe8, "start_runtime_abi"),
    (0x22f99, "e8550b0000", 0xe8, "start_setup_abi"),
    (0x22fc2, "e8111cffff", 0xe9, "start_run_abi"),
    (0x2327f, "fbb000e621", 0xe9, "start_exit_abi"),
    (0xb70, "60e460803d", 0xe9, "start_keyboard_irq"),
    (0x233e4, "e86feeffff", 0xe8, "start_grip_poll_abi"),
)


def rebuild_wav(reference):
    values = dict(GAME_TRACK=0x22503, GAME_VOLUME=0x227b6, GAME_SCENE=0x24c38,
                  GAME_MIXER=0x40e08, GAME_DMA=0x38f38, GAME_RATE=0x39887,
                  GAME_CARD=0x39883, GAME_FRAMES=0x38f3c)
    hooks = {0x22475: (0xe9, "hook_play"), 0x22492: (0xe9, "hook_stop"),
             0x225d3: (0xe9, "hook_pause"), 0x22637: (0xe9, "hook_resume"),
             0x226f9: (0xe9, "hook_volume"), 0x231ef: (0xe8, "hook_scene"),
             0x400b8: (0xe8, "hook_mixer")}
    return rebuild_scene_wav(reference, 0x4fe00, values, hooks)
