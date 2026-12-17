"""Convert World Rally Fever BGM tracks to Ogg Vorbis and MOD SFX to RIFF WAV."""
from pathlib import Path
import ctypes
import os
import struct
import subprocess

EXTRA_SFX = (
    (1, "assets/SFX/menu_click.wav", 10432),
    (2, "assets/SFX/menu_select.wav", 10432),
    (3, "assets/SFX/select_appear.wav", 10644),
    (4, "assets/SFX/select_whoosh.wav", 10644),
    (5, "assets/SFX/select_move.wav", 10644),
    (6, "assets/SFX/select_confirm.wav", 10644),
    (7, "assets/SFX/select_bounce.wav", 8447),
)

ENGLAND_SFX = (
    (1, "assets/SFX/engine_startup.wav", 8363),
    (2, "assets/SFX/engine.wav", 8363),
    (3, "assets/SFX/lap_beep.wav", 8448),
    (5, "assets/SFX/hit_wall.wav", 10044),
    (6, "assets/SFX/jump_up.wav", 8448),
    (7, "assets/SFX/landing.wav", 11024),
    (8, "assets/SFX/skid_turn.wav", 12049),
    (9, "assets/SFX/skid_brake.wav", 12914),
    (10, "assets/SFX/car_impact.wav", 8447),
    (11, "assets/SFX/ai_weapon.wav", 8448),
    (12, "assets/SFX/crash_rock.wav", 10044),
    (13, "assets/SFX/crash_wood.wav", 10044),
    (14, "assets/SFX/crash_tree.wav", 10044),
    (15, "assets/SFX/crash_pole.wav", 10044),
    (16, "assets/SFX/crash_bush.wav", 10044),
    (17, "assets/SFX/crash_iron.wav", 10044),
    (19, "assets/SFX/use_weapon.wav", 13007),
    (20, "assets/SFX/hit_crate.wav", 10044),
    (21, "assets/SFX/bomb_explode.wav", 10044),
    (22, "assets/SFX/reverse_hit.wav", 10044),
    (23, "assets/SFX/collect_weapon.wav", 10044),
    (28, "assets/SFX/finish_boo.wav", 10331),
    (29, "assets/SFX/finish_cheer.wav", 10331),
    (30, "assets/SFX/countdown_red.wav", 8363),
    (31, "assets/SFX/countdown_green.wav", 8363),
)

NEWYORK_SFX = (
    (4, "assets/SFX/long_fall.wav", 8448),
)

DESERT_SFX = (
    (18, "assets/SFX/crash_special.wav", 10044),
)

_OV_HOLE = -3


class _VorbisInfo(ctypes.Structure):
    _fields_ = [
        ("version", ctypes.c_int),
        ("channels", ctypes.c_int),
        ("rate", ctypes.c_long),
    ]


def _chunk(tag: bytes, payload: bytes) -> bytes:
    pad = b"\x00" if len(payload) & 1 else b""
    return tag + struct.pack("<I", len(payload)) + payload + pad


def encode_wav_u8(signed_pcm: bytes, rate: int, loop: tuple[int, int] | None = None) -> bytes:
    """Encode 8-bit signed mono PCM into a canonical 8-bit unsigned RIFF WAV (with optional smpl loop)."""
    if not signed_pcm:
        raise ValueError("empty PCM sample")
    unsigned_pcm = bytes((b + 128) & 0xFF for b in signed_pcm)
    fmt = struct.pack("<HHIIHH", 1, 1, rate, rate, 1, 8)
    chunks = [_chunk(b"fmt ", fmt), _chunk(b"data", unsigned_pcm)]
    if loop is not None:
        start, end_exclusive = loop
        if start < 0 or end_exclusive <= start or end_exclusive > len(unsigned_pcm):
            raise ValueError(f"invalid WAV loop bounds: {loop} for {len(unsigned_pcm)} samples")
        smpl_header = struct.pack("<9I", 0, 0, 1_000_000_000 // rate, 60, 0, 0, 0, 1, 0)
        smpl_loop = struct.pack("<6I", 0, 0, start, end_exclusive - 1, 0, 0)
        chunks.append(_chunk(b"smpl", smpl_header + smpl_loop))
    body = b"WAVE" + b"".join(chunks)
    return b"RIFF" + struct.pack("<I", len(body)) + body


def extract_mod_sfx(mod_bytes: bytes, specs) -> dict[str, bytes]:
    """Extract specified Amiga ProTracker MOD instruments into 8-bit unsigned WAV payloads."""
    if len(mod_bytes) < 1084 or mod_bytes[1080:1084] != b"M.K.":
        raise ValueError("invalid M.K. MOD header")
    song_length = mod_bytes[950]
    if not 1 <= song_length <= 128:
        raise ValueError(f"invalid MOD order table length: {song_length}")
    patterns = 1 + max(mod_bytes[952 : 952 + song_length])
    offset = 1084 + 1024 * patterns

    samples = {}
    for inst in range(1, 32):
        desc = mod_bytes[20 + (inst - 1) * 30 : 20 + inst * 30]
        length = struct.unpack_from(">H", desc, 22)[0] * 2
        if offset + length > len(mod_bytes):
            raise ValueError(f"truncated MOD sample {inst}")
        raw = mod_bytes[offset : offset + length]
        offset += length
        vol = desc[25]
        repeat = struct.unpack_from(">H", desc, 26)[0] * 2
        loop_len = struct.unpack_from(">H", desc, 28)[0] * 2
        loop = None
        if loop_len > 2:
            if repeat + loop_len > length:
                raise ValueError(f"invalid MOD loop bounds for sample {inst}")
            loop = (repeat, repeat + loop_len)
        samples[inst] = (raw, vol, loop)

    result = {}
    for inst_num, dest_path, rate in specs:
        raw, vol, loop = samples[inst_num]
        if vol != 64:
            raise ValueError(f"unexpected MOD volume {vol} on instrument {inst_num}")
        result[dest_path] = encode_wav_u8(raw, rate, loop)
    return result


def wav_to_ogg(wav_path: Path, ogg_path: Path, quality: float = 5.0) -> None:
    """Encode a PCM WAV file to Ogg Vorbis via ffmpeg."""
    ogg_path.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(
        [
            "ffmpeg", "-y", "-v", "error",
            "-i", str(wav_path),
            "-map_metadata", "-1",
            "-c:a", "libvorbis", "-q:a", str(quality),
            str(ogg_path),
        ],
        check=True,
    )
    if not ogg_path.is_file() or ogg_path.stat().st_size == 0:
        raise ValueError(f"failed to produce non-empty Ogg Vorbis file: {ogg_path}")


def _load_vorbisfile():
    lib = ctypes.CDLL("libvorbisfile.so.3")
    lib.ov_fopen.argtypes = [ctypes.c_char_p, ctypes.c_void_p]
    lib.ov_fopen.restype = ctypes.c_int
    lib.ov_info.argtypes = [ctypes.c_void_p, ctypes.c_int]
    lib.ov_info.restype = ctypes.POINTER(_VorbisInfo)
    lib.ov_read.argtypes = [
        ctypes.c_void_p, ctypes.c_char_p, ctypes.c_int,
        ctypes.c_int, ctypes.c_int, ctypes.c_int, ctypes.POINTER(ctypes.c_int),
    ]
    lib.ov_read.restype = ctypes.c_long
    lib.ov_clear.argtypes = [ctypes.c_void_p]
    lib.ov_clear.restype = ctypes.c_int
    return lib


def decode_ogg_pcm16(ogg_path: Path, max_frames: int | None = None) -> tuple[int, int, bytes]:
    """Decode an Ogg Vorbis file using libvorbisfile.so.3 to signed 16-bit little-endian PCM."""
    lib = _load_vorbisfile()
    vf = (ctypes.c_uint64 * 512)()
    rc = lib.ov_fopen(os.fsencode(ogg_path), ctypes.byref(vf))
    if rc != 0:
        raise RuntimeError(f"ov_fopen failed for {ogg_path}: {rc}")
    try:
        info_ptr = lib.ov_info(ctypes.byref(vf), -1)
        if not info_ptr:
            raise RuntimeError(f"ov_info returned NULL for {ogg_path}")
        channels = info_ptr.contents.channels
        sample_rate = info_ptr.contents.rate
        frame_bytes = channels * 2
        max_bytes = None if max_frames is None else max_frames * frame_bytes
        buf = ctypes.create_string_buffer(8192)
        section = ctypes.c_int()
        out = bytearray()
        while max_bytes is None or len(out) < max_bytes:
            to_read = len(buf) if max_bytes is None else min(len(buf), max_bytes - len(out))
            got = lib.ov_read(ctypes.byref(vf), buf, to_read, 0, 2, 1, ctypes.byref(section))
            if got == 0:
                break
            if got == _OV_HOLE:
                continue
            if got < 0:
                raise RuntimeError(f"ov_read failed for {ogg_path}: {got}")
            out.extend(buf.raw[:got])
        return channels, sample_rate, bytes(out[:max_bytes] if max_bytes is not None else out)
    finally:
        lib.ov_clear(ctypes.byref(vf))


def expected_ogg_mono_pcm(ogg_path: Path, rate: int, count: int) -> bytearray:
    """Decode an Ogg Vorbis track and resample to 8-bit unsigned mono PCM matching NativeMixer."""
    if count <= 0:
        return bytearray()
    max_frames = (count - 1) * 44100 // rate + 1
    channels, sample_rate, frames = decode_ogg_pcm16(ogg_path, max_frames=max_frames)
    if (channels, sample_rate) != (2, 44100):
        raise ValueError(f"expected 44.1 kHz stereo Ogg Vorbis audio in {ogg_path}, got {(channels, sample_rate)}")
    if len(frames) < max_frames * 4:
        raise ValueError(f"short Ogg Vorbis stream in {ogg_path}: {len(frames)} < {max_frames * 4}")
    expected = bytearray()
    for i in range(count):
        left, right = struct.unpack_from("<hh", frames, i * 44100 // rate * 4)
        scaled = (left + right) * 255
        mixed = abs(scaled) // 1024
        if scaled < 0:
            mixed = -mixed
        expected.append(max(0, min(255, 128 + (mixed >> 8))))
    return expected
