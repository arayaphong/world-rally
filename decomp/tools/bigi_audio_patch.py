"""Link BIGI's standalone WAV engine at its object address and install its hooks."""

from pathlib import Path
import struct
import sys
from tempfile import TemporaryDirectory

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "scripts"))
from apply_wav_patch import MAGIC, compile_c, extend_le, link, u32

PAYLOAD = 0x6c620
GAME_VOLUME = 0x223b2
GAME_TRACK = 0x220ff
GAME_SCENE = 0x6baa0
WAV_HOOKS = {
    0x22071: (0xe9, "hook_play"),
    0x2208e: (0xe9, "hook_stop"),
    0x221cf: (0xe9, "hook_pause"),
    0x22233: (0xe9, "hook_resume"),
    0x222f5: (0xe9, "hook_volume"),
    0x22cd2: (0xe8, "hook_scene"),
}

HOOKS = ((0x22d05, "e879000000", 0xe8, "bigi_audio_fade_abi"),)
SOURCES = ("bigi_audio.c", "bigi_audio_abi.S")
DEFINITIONS = {"bigi_audio_retrace": 0x692, "bigi_audio_set_volume": 0x222f5}


def rebuild_wav(reference):
    """The caller verifies the prepared BIGI hash before applying any changes."""
    values = dict(GAME_VOLUME=GAME_VOLUME, GAME_TRACK=GAME_TRACK, GAME_SCENE=GAME_SCENE)
    return rebuild_scene_wav(reference, PAYLOAD, values, WAV_HOOKS)


def rebuild_scene_wav(reference, payload_offset, values, hooks):
    le = u32(reference, 0x3c)
    data_start = u32(reference, le + 0x80)
    if not reference.endswith(MAGIC):
        raise ValueError("EXE lacks the prepared WAV image")
    with TemporaryDirectory(prefix="wrf-scene-wav-") as directory:
        work = Path(directory)
        compile_c(work)
        payload, symbols = link(work, payload_offset, 0, values)

    image = bytearray(reference[data_start:data_start + payload_offset])
    for site, (opcode, symbol) in hooks.items():
        if image[site] != opcode:
            raise ValueError(f"unexpected WAV branch at {site:#x}")
        struct.pack_into("<i", image, site + 1, symbols[symbol] - (site + 5))

    image.extend(payload)
    # Keep the existing page allocation when a compiler produces a smaller image.
    previous_end = len(reference) - data_start - len(MAGIC)
    if len(image) < previous_end:
        image.extend(bytes(previous_end - len(image)))
    image.extend(MAGIC)
    if len(image) == len(reference) - data_start:
        return reference[:data_start] + image
    return extend_le(reference, image)
