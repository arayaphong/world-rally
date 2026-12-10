#!/usr/bin/env python3
"""Build the C High Scores page renderer and scene update into the prepared DOS LE."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import subprocess

from build_rally import CC_FLAGS, SOURCE
from build_road_keyboard import link_payload
from build_road_surface import append_payload
from check_road_le_c_call import branch
from check_road_le_checkpoints import patch_road
from le_image import load_le


HISCORE = "WorldRal/HISCORE/HISCORE.EXE"
REFERENCE_SHA256 = "514f8130eb7bf63ee49fe9c77ada787f1989d23b5e4b9a6fe0f93beaf535175d"
CALLS = {
    0x22bc2: ("e8511cffff", "hiscore_load_fonts_abi"),
    0x22c6f: ("e86cdafdff", "hiscore_timer_start_abi"),
    0x22c7d: ("e80bdcfdff", "hiscore_timer_wait_abi"),
    0x22cd1: ("e8b7dbfdff", "hiscore_timer_wait_abi"),
    0x22cd6: ("e8bbba0200", "hiscore_music_frame_abi"),
    0x22cf2: ("e835dafdff", "hiscore_timer_stop_abi"),
    0x22d09: ("e879000000", "hiscore_music_fade_abi"),
    0x45a4b: ("e873efffff", "hiscore_load_abi"),
    0x45a50: ("e8d8eeffff", "hiscore_load_portraits_abi"),
    0x45a6a: ("e86df1ffff", "hiscore_compose_abi"),
    0x45a6f: ("e876feffff", "hiscore_index_abi"),
    0x45a7f: ("e8e2e0fdff", "hiscore_palette_seed_abi"),
    0x4e69c: ("e8485cfdff", "hiscore_begin_scene_abi"),
    0x4e6f1: ("e8d474ffff", "hiscore_load_background_abi"),
    0x4e6fb: ("e88673ffff", "hiscore_palette_start_abi"),
    0x4e701: ("e8b754fdff", "hiscore_palette_tick_abi"),
    0x4e70b: ("e8cbfeffff", "hiscore_clear_frame_abi"),
    0x4e710: ("e81d75ffff", "hiscore_background_abi"),
    0x4e715: ("e8f573ffff", "hiscore_update_abi"),
    0x4e71f: ("e8eb5bfdff", "hiscore_end_scene_abi"),
}
# The text entry's opening CMP has a loader relocation. Redirect the first
# instructions after it rather than overlapping the relocated operand.
ENTRY_JUMPS = {
    0x6b9: ("665266bac803", "hiscore_write_rgb8_abi"),
    0x7b0: ("60e460803d", "hiscore_keyboard_irq"),
    0x145c1: ("b930303030", "hiscore_number_abi"),
    0x14653: ("6057500fb600", "hiscore_text_abi"),
    0x22075: ("e9c6c60200", "hiscore_music_start_abi"),
    0x22092: ("e912c70200", "hiscore_music_stop_abi"),
    0x222f9: ("e972c40200", "hiscore_music_volume_abi"),
    0x23b48: ("665266bac803", "hiscore_write_dac_abi"),
    0x4e5bc: ("5156578b35", "hiscore_present_abi"),
}
# Inline state writes are now done by C. Jump over them without modifying
# loader-relocated operands or changing the call sites of the adjacent steps.
SHORT_JUMPS = {
    0x45a55: ("8b35", 0x45a6a),   # old raw palette copy
    0x4e6a1: ("c605", 0x4e6bf),   # VGA clear and retrace setup
    0x4e6d3: ("c705", 0x4e6f1),   # track, frame and arena pointers
    0x4e724: ("c605", 0x4e732),   # scene completion flags
}


def build(reference, output):
    source = reference.read_bytes()
    if sha256(source).hexdigest() != REFERENCE_SHA256:
        raise ValueError("Expected the prepared WAV HISCORE.EXE")
    layout = load_le(source)
    output.mkdir(parents=True)
    code = output / "hiscore.o"
    abi = output / "hiscore-abi.o"
    subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-c", SOURCE / "hiscore.c", "-o", code], check=True)
    subprocess.run(["as", "--32", "-o", abi, SOURCE / "hiscore_abi.S"], check=True)
    offset = layout.file_backed_bytes
    # The hash-validated reference already contains the shared freestanding
    # WAV engine. Call its cdecl entry points without adding another DMA ring.
    routines = {"hiscore_le_keyboard_ack": 0x81e, "hiscore_le_directory": 0x2352d, "hiscore_le_frame": 0x4e701,
                "hiscore_le_timer_start": 0x6e0, "hiscore_le_timer_irq": 0x22db1, "hiscore_le_timer_chain": 0x22f06,
                "hiscore_wait_retrace": 0x697, "wav_start": 0x4eb50, "wav_poll": 0x4edcc,
                "wav_volume": 0x4ee22, "wav_stop": 0x4eafb}
    payload, symbols = link_payload(output, [abi, code], offset, "hiscore_compose_abi", routines)
    edits = [(layout.data_file_offset + site, before, branch(b"\xe8", site, symbols[name]))
             for site, (before, name) in CALLS.items()]
    edits.extend((layout.data_file_offset + site, before,
                  branch(b"\xe9", site, symbols[name]) + "90" * (len(before) // 2 - 5))
                 for site, (before, name) in ENTRY_JUMPS.items())
    edits.extend((layout.data_file_offset + site, before, f"eb{target - site - 2:02x}")
                 for site, (before, target) in SHORT_JUMPS.items())
    patched, hooks = patch_road(source, layout, edits)
    binary, append = append_payload(patched, payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    for hook in hooks:
        hook["output_file_offset"] = hex(int(hook["file_offset"], 16) + shift)
    result = output / "HISCORE.EXE"
    result.write_bytes(binary)
    report = {"reference_sha256": REFERENCE_SHA256, "hiscore_sha256": sha256(binary).hexdigest(),
              "edits": hooks, "payload": append, "symbols": {name: hex(address)
              for name, address in symbols.items() if name.startswith("hiscore_")}}
    (output / "patch.json").write_text(json.dumps(report, indent=2) + "\n")
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("reference", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    print(build(args.reference, args.output))


if __name__ == "__main__":
    main()
