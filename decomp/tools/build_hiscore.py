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
# The text entry's opening CMP has a loader relocation. Redirect the first
# instructions after it rather than overlapping the relocated operand.
ENTRY_JUMPS = {
    0x6b9: ("665266bac803", "hiscore_write_rgb8_abi"),
    0x7b0: ("60e460803d", "hiscore_keyboard_irq"),
    0x145c1: ("b930303030", "hiscore_number_abi"),
    0x14653: ("6057500fb600", "hiscore_text_abi"),
    0x22bc2: ("e8511cffff", "hiscore_run_scene_abi"),
    0x22d45: ("fbb000e621", "hiscore_exit_runtime_abi"),
    0x23b48: ("665266bac803", "hiscore_write_dac_abi"),
}
CALL_REDIRECTS = {
    0x22b7d: ("e8e3d7fdff", "hiscore_start_runtime_abi"),
    0x22b99: ("e8fd090000", "hiscore_read_setup_abi"),
}


def build(reference, output):
    source = reference.read_bytes()
    if sha256(source).hexdigest() != REFERENCE_SHA256:
        raise ValueError("Expected the prepared WAV HISCORE.EXE")
    layout = load_le(source)
    output.mkdir(parents=True)
    objects = []
    abi = output / "hiscore-abi.o"
    for module in ("hiscore", "hiscore_scene", "hiscore_runtime"):
        target = output / f"{module}.o"
        subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-c", SOURCE / f"{module}.c", "-o", target], check=True)
        objects.append(target)
    subprocess.run(["as", "--32", "-o", abi, SOURCE / "hiscore_abi.S"], check=True)
    offset = layout.file_backed_bytes
    # The hash-validated reference already contains the shared freestanding
    # WAV engine. Call its cdecl entry points without adding another DMA ring.
    routines = {"hiscore_le_keyboard_ack": 0x81e, "hiscore_le_directory": 0x2352d, "hiscore_exit_entry": 0x22d45,
                "hiscore_le_close_input_driver": 0x21e3d,
                "hiscore_le_read_roots": 0x2354b, "hiscore_le_enable_input_driver": 0x21d08,
                "hiscore_le_enter_asset_root": 0x234fc,
                "hiscore_le_check_video_mode": 0x659, "hiscore_le_measure_display": 0x233fe,
                "hiscore_le_calibrate_joystick": 0x21615, "hiscore_le_configure_split": 0x237c6,
                "hiscore_le_timer_start": 0x6e0, "hiscore_le_timer_irq": 0x22db1, "hiscore_le_timer_chain": 0x22f06,
                "hiscore_wait_retrace": 0x697, "wav_start": 0x4eb50, "wav_poll": 0x4edcc,
                "wav_volume": 0x4ee22, "wav_stop": 0x4eafb}
    payload, symbols = link_payload(output, [abi, *objects], offset, "hiscore_run_scene_abi", routines)
    edits = [(layout.data_file_offset + site, before,
              branch(opcode, site, symbols[name]) + "90" * (len(before) // 2 - 5))
             for opcode, redirects in ((b"\xe9", ENTRY_JUMPS), (b"\xe8", CALL_REDIRECTS))
             for site, (before, name) in redirects.items()]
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
