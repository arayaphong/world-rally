#!/usr/bin/env python3
"""Recreate the BOINK reference mixer report from the original executable and assets."""

import argparse
import hashlib
import json
import math
from pathlib import Path
from shutil import copy2, copytree
import struct
import subprocess
import sys
from tempfile import TemporaryDirectory
import wave

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "scripts"))
from build_boink import BOINK, REFERENCE_SHA256
from check_boink_game import run_case
from le_image import load_le


PROBE = r"""
    if (!intro2 && (offset == 0x23bfa || offset == 0x68c7a || offset == 0x68cad)) {
        const auto now = device_tick(ctx, x.R_TSC);
        const auto samples = ctx.audio->presented_samples_at(now);
        std::cout << std::hex << "boink_mixer_probe=" << offset << " tick=" << now
                  << " sample=" << samples;
        if (offset != 0x23bfa) {
            const auto ptr = x86emu_read_dword(emu, scene.object_base + 0x51d38) + x.R_DS_BASE;
            const auto size = x86emu_read_dword(emu, scene.object_base + 0x51d3c);
            if (size != 317 || ptr + size > ctx.machine.memory.size()) {
                throw std::runtime_error("BOINK original DMA mixer block is outside memory");
            }
            constexpr std::string_view digits = "0123456789abcdef";
            std::cout << " bytes=";
            for (unsigned i = 0; i < size; ++i) {
                const auto value = ctx.machine.memory[ptr + i];
                std::cout << digits[value >> 4] << digits[value & 15];
            }
        }
        std::cout << '\n';
    }
"""


def instrument_reference(work):
    runner = work / "src/runner"
    copytree(ROOT / "src/runner", runner)
    copytree(ROOT / "src/shared", work / "src/shared")
    build = work / "scripts/build_runner.sh"
    build.parent.mkdir()
    copy2(ROOT / "scripts/build_runner.sh", build)
    source = runner / "protected_mode.cpp"
    text = source.read_text()
    start = text.index("void observe_prerace_progress")
    marker = text.index("    if (!intro2", start)
    source.write_text(text[:marker] + PROBE + text[marker:])
    program = work / "reference-probe"
    subprocess.run([build, program], check=True)
    return program


def original_events(trace):
    before, after, bounces = [], [], []
    for line in trace.splitlines():
        if not line.startswith("boink_mixer_probe="):
            continue
        fields = dict(field.split("=", 1) for field in line.split())
        address = int(fields["boink_mixer_probe"], 16)
        tick = int(fields["tick"], 16)
        sample = int(fields["sample"], 16)
        if address == 0x23bfa:
            bounces.append({"device_tick": tick, "sound_sample": sample})
        else:
            target = before if address == 0x68c7a else after
            target.append((tick, bytes.fromhex(fields["bytes"])))
    if not bounces or not before or len(before) != len(after):
        raise ValueError("reference did not record bounce events and synchronized mixer blocks")
    return before, after, bounces


def mod_instrument(path, slot):
    data = path.read_bytes()
    if data[1080:1084] != b"M.K.":
        raise ValueError(f"expected 31-instrument ProTracker module: {path}")
    pattern_count = max(data[952:1080]) + 1
    offset = 1084 + 1024 * pattern_count
    for index in range(1, slot + 1):
        record = 20 + 30 * (index - 1)
        size, = struct.unpack_from(">H", data, record + 22)
        size *= 2
        if index < slot:
            offset += size
    sample = data[offset:offset + size]
    if len(sample) != size or data[record + 28:record + 30] != b"\0\0":
        raise ValueError("BOINK reference Bounce2 sample is incomplete or looped")
    return offset, sample, data[record + 25]


def arithmetic_model(game, reference_bytes, trace, pcm):
    before, after, bounces = original_events(trace)
    sound_blaster_rate, block_size = 22222, 317
    effect_period = 0x1ac
    source_step = ((0x372c00 << 16) // sound_blaster_rate) // effect_period
    settings = (game / "WorldRal/SETUP/SETUP.CFG").read_bytes()
    if settings[:13] != bytes.fromhex("0b212002070122560040ff0864"):
        raise ValueError("mixer report expects the prepared 22,222 Hz eight-channel Sound Blaster Pro config")

    table = load_le(reference_bytes).image[0x53200:0x53200 + 65 * 256]
    quarter_sine = [round((1 << 17) * math.sin(math.pi * i / 256)) for i in range(129)]

    def gain(sample, volume):
        signed = sample if sample < 128 else sample - 256
        base = (2 * min(volume, 63) * quarter_sine[abs(signed)] + (1 << 16)) >> 17
        return 128 + (base if signed >= 0 else -base)

    if bytes(gain(i, v) for v in range(65) for i in range(256)) != table:
        raise ValueError("derived sine gain table differs from the executable")
    mod_path = "wrf/SPL/EXTRA.MOD"
    source_offset, source, volume = mod_instrument(game / mod_path, 7)
    with wave.open(str(game / "wrf/MUSIC/TRACK15.WAV")) as wav:
        if (wav.getnchannels(), wav.getsampwidth(), wav.getframerate()) != (2, 2, 44100):
            raise ValueError("BOINK reference WAV must be 44,100 Hz stereo PCM16")
        music = tuple(struct.iter_unpack("<hh", wav.readframes(wav.getnframes())))

    pending = iter(bounces)
    event = next(pending, None)
    effect_position = music_position = music_phase = 0
    playing = sounded = False
    effect_blocks, mixed_blocks = [], []
    for (tick, effect), (end_tick, mixed) in zip(before, after):
        if tick != end_tick:
            raise ValueError("mixer advanced the device clock during an IRQ")
        if event and event["device_tick"] < tick:
            effect_position = 0
            playing = sounded = True
            event = next(pending, None)
        data = bytearray()
        fill = 128 >> 3 if sounded else 0
        if playing:
            count = min(block_size, ((len(source) - effect_position) << 16) // source_step)
            fraction = 0
            for _ in range(count):
                data.append(gain(source[effect_position], volume) >> 3)
                fraction += source_step
                effect_position += fraction >> 16
                fraction &= 65535
            if count < block_size:
                playing = False
                if source_step >> 16 <= effect_position < len(source):
                    fill = gain(source[effect_position - (source_step >> 16)], volume) >> 3
        data.extend(bytes([fill]) * (block_size - len(data)))
        if bytes(data) != effect:
            raise ValueError(f"incorrect bounce mix at reference device tick {tick}")
        effect_blocks.append(bytes(data))

        for i, value in enumerate(data):
            delta = math.trunc(sum(music[music_position]) * settings[10] / 1024) >> 8
            data[i] = max(0, min(255, value + delta))
            advance, music_phase = divmod(music_phase + 44100, sound_blaster_rate)
            music_position += advance
        if bytes(data) != mixed:
            raise ValueError(f"incorrect WAV mix at reference device tick {tick}")
        mixed_blocks.append(bytes(data))

    if event or (bytes([128]) * (2 * block_size) + b"".join(mixed_blocks))[:len(pcm)] != pcm:
        raise ValueError("reconstructed playback differs from the unsigned PCM captured from DMA")
    digest = lambda data: hashlib.sha256(data).hexdigest()
    return {
        "reference_sha256": digest(reference_bytes),
        "gain_table_entries": len(table),
        "dma_rate": sound_blaster_rate,
        "dma_block_bytes": block_size,
        "verified_mixer_blocks": len(before),
        "bounce_file": mod_path,
        "bounce_file_sha256": digest((game / mod_path).read_bytes()),
        "bounce_sample": 7,
        "bounce_file_offset": source_offset,
        "bounce_sample_bytes": len(source),
        "bounce_period": effect_period,
        "bounce_step_q16": source_step,
        "bounce_events": bounces,
        "premix_sha256": digest(b"".join(effect_blocks)),
        "mixed_blocks_sha256": digest(b"".join(mixed_blocks)),
        "dma_pcm_sha256": digest(pcm),
        "dma_pcm_samples": len(pcm),
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("game_root", type=Path, help="prepared game root")
    parser.add_argument("output", type=Path, help="new scratch directory for trace and result")
    args = parser.parse_args()
    game, output = (p.resolve() for p in (args.game_root, args.output))
    reference = (game / BOINK).read_bytes()
    if hashlib.sha256(reference).hexdigest() != REFERENCE_SHA256:
        parser.error(f"expected the prepared {BOINK}")
    output.mkdir(parents=True)
    with TemporaryDirectory(prefix="wrf-boink-mixer-") as directory:
        work = Path(directory)
        runner = instrument_reference(work)
        inspection = output / "reference"
        run_case(runner, game, work / "game", inspection, None, False)
        report = arithmetic_model(game, reference, (inspection / "startup.trace").read_text(),
                                  (inspection / "boink-full.u8").read_bytes())
    (output / "mixer-comparison.json").write_text(json.dumps(report, indent=2) + "\n")
    print(f"PASS: all {report['verified_mixer_blocks']} reference mixer blocks match the independent model")


if __name__ == "__main__":
    main()
