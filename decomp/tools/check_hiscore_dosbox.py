#!/usr/bin/env python3
"""Compare HISCORE score data, VGA frames and the RALLY menu route in DOSBox."""

import argparse
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
import json
import os
from pathlib import Path
import re
from shutil import copyfile
import struct
import subprocess
import sys
from time import monotonic, sleep

from PIL import Image

from build_hiscore import HISCORE, REFERENCE_SHA256
from build_road_surface import append_payload
from check_boink_dosbox_handoff import RALLY, RALLY_SHA256, SOUND_CONFIG, digest, watch_assets
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import patch_road
from le_image import load_le

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "scripts"))
from verify_runner import HISCORE_FILES, start_fixture


START = "WorldRal/START/START.EXE"
SCORE = HISCORE_FILES[0]
PAGE = 320 * 200
DAC = 3 * 256
COPY_RECORD = struct.Struct("<IIBB")
PALETTE_HEADER = struct.Struct("<BBBBI")
PALETTE_RECORD = PALETTE_HEADER.size + DAC
KEY_RECORD = struct.Struct("<IIIIii")
TIMER_SAMPLE = struct.Struct("<IHBBIHHIIB")
ASSETS = (START, HISCORE, *HISCORE_FILES)
COD_ASSETS = {
    "FONT8X82.COD": (0x14944, 9711), "FONT8X16.COD": (0x16f34, 2211),
    "FON16X16.COD": (0x177d8, 13748), "SPD16X16.COD": (0x1ad90, 3779),
    "FNT32X32.COD": (0x1bc54, 21310),
}
PROBE_CALLS = {
    0x45a6a: ("observe_pages", "original_compose"),
    0x4e6ce: ("observe_initial_palette", "original_initial_palette"),
    0x4e6fb: ("observe_palette_start", "original_palette_start"),
    0x4e701: ("observe_palette_tick", "original_palette_tick"),
    0x4e706: ("observe_vga", "original_vga"),
    0x4e715: ("observe_update", "original_update"),
}
SCENE_PROBE_ENTRIES = {
    0x22bf0: "hiscore_prepare_scene",
    0x22c11: "hiscore_measure_display",
    0x22c2d: "hiscore_music_start",
    0x22c6f: "hiscore_timer_start",
    0x22c87: "hiscore_configure_split",
    0x22cf2: "hiscore_timer_stop",
    0x22d09: "hiscore_music_fade",
    0x22d0e: "hiscore_music_stop",
    0x45a4b: "hiscore_load_scores",
    0x45a50: "hiscore_load_portraits",
    0x45a6a: "hiscore_compose",
    0x4e69c: "hiscore_begin_scene",
    0x4e6ce: "hiscore_initial_palette",
    0x4e6fb: "hiscore_palette_start",
    0x4e701: "hiscore_palette_tick",
    0x4e706: "hiscore_present",
    0x4e70b: "hiscore_clear_frame",
    0x4e715: "hiscore_update",
    0x4e71f: "hiscore_end_scene",
}
TIMES = (0, 1, 69, 70, 71, 4199, 4200, 4201, 420000, 0xffffffff)


def varied_scores():
    return b"".join(struct.pack("<B3sI", i % 8, f"{i:03}".encode(), TIMES[i % len(TIMES)])
                    for i in range(64))


def malformed_scores():
    scores = varied_scores()
    # A fixed-width name can include an early terminator or a control byte.
    odd_names = b"\x00A\x00B" + scores[4:8] + b"\x01\x00??" + scores[12:]
    return {"empty": b"", "partial-record": scores[:19], "short-table": scores[:-1],
            "odd-names": odd_names, "invalid-country": b"\xff" + scores[1:],
            "trailing-bytes": scores + b"TRAILER"}


def complete_scores(fixture, defaults):
    records = bytearray(defaults)
    for offset in range(0, min(len(fixture), len(defaults)) // 8 * 8, 8):
        record = fixture[offset:offset + 8]
        if record[0] < 8:
            records[offset:offset + 8] = record
    return bytes(records)


def read_scene_symbols(executable, source):
    if load_le(source).image[0x22bc2] != 0xe9:
        return None
    patch = json.loads(executable.with_name("patch.json").read_text())
    if patch["hiscore_sha256"] != sha256(source).hexdigest():
        raise ValueError("HISCORE.EXE does not match the build's patch.json")
    return {name: int(value, 16) for name, value in patch["symbols"].items()}


def scene_probe_sites(layout, work, legacy_sites, scene_symbols):
    if scene_symbols is None:
        return dict(zip(legacy_sites, legacy_sites))
    # Resolve only decoded CALL and tail JMP instructions in the C dispatcher.
    image = work / "scene-code.bin"
    image.write_bytes(layout.image)
    start = scene_symbols["hiscore_run_scene_abi"]
    disassembly = subprocess.check_output(
        ["objdump", "-D", "-Mintel", "-b", "binary", "-m", "i386", "--insn-width=16",
         f"--start-address={start}", f"--stop-address={layout.file_backed_bytes}", image], text=True)
    targets = {}
    for site, target in re.findall(r"^[ \t]*([0-9a-f]+):[^\n]*\t(?:call|jmp)[ \t]+0x([0-9a-f]+)[ \t]*$",
                                  disassembly, re.MULTILINE):
        address = int(site, 16)
        if layout.image[address] in (0xe8, 0xe9):
            targets.setdefault(int(target, 16), []).append(address)
    sites = {}
    for legacy in legacy_sites:
        symbol = SCENE_PROBE_ENTRIES[legacy]
        matches = targets.get(scene_symbols[symbol], [])
        if len(matches) != 1:
            raise ValueError(f"Expected one direct transfer to {symbol}, found {matches}")
        sites[legacy] = matches[0]
    return sites


def guest_probe(source, work, force_pages, keyboard, *, score_audit=False, asset_audit=False,
                lifecycle=False, timer_audit=False, retrace_audit=False, irq0_fault=None,
                grip_irq_audit=False, scene_symbols=None, record_patches=False):
    layout = load_le(source)
    targets = {"text_entry": 0x14649, "number_entry": 0x145c1, "rgb8_writer": 0x6b9, "dac_writer": 0x23b48}
    calls = dict(PROBE_CALLS)
    if score_audit:
        calls.update({0x45a4b: ("observe_score_load", "original_score_load"),
                      0x4e69c: ("observe_shared_in", "original_shared_in"),
                      0x4e71f: ("observe_shared_out", "original_shared_out")})
    if asset_audit:
        calls[0x45a50] = ("observe_assets", "original_portrait_load")
    if lifecycle:
        calls.update({0x22bf0: ("observe_scene_begin", "original_scene_begin"),
                      0x4e70b: ("observe_scene_clear", "original_scene_clear"),
                      0x4e71f: ("observe_scene_end", "original_scene_end")})
    if timer_audit:
        calls.update({0x22c6f: ("observe_timer_start", "original_timer_start"),
                      0x22cf2: ("observe_timer_stop", "original_timer_stop")})
    if retrace_audit:
        calls.update({0x22c11: ("observe_display_measurement", "original_measure_display"),
                      0x22c87: ("observe_split_configuration", "original_configure_split"),
                      0x22cf2: ("observe_split_stop", "original_timer_stop")})
    sites = scene_probe_sites(layout, work, calls, scene_symbols)
    for legacy, (_, original) in calls.items():
        site = sites[legacy]
        opcode, relative = struct.unpack_from("<Bi", layout.image, site)
        if opcode not in (0xe8, 0xe9):
            raise ValueError(f"Expected CALL or JMP at {site:#x}")
        targets[original] = site + 5 + relative
    defines = ("FORCE_PAGES=1",) if force_pages else ("KEY_TRACE=1",) if keyboard else ()
    if score_audit:
        defines += ("SCORE_AUDIT=1",)
    if asset_audit:
        defines += ("ASSET_AUDIT=1",)
    if lifecycle:
        defines += ("LIFECYCLE_AUDIT=1",)
    if timer_audit:
        defines += ("TIMER_AUDIT=1",)
    if retrace_audit:
        defines += ("RETRACE_AUDIT=1",)
    if grip_irq_audit:
        defines += ("GRIP_IRQ_AUDIT=1",)
    if irq0_fault is not None:
        function, count = irq0_fault
        defines += (f"IRQ0_FAULT_FUNCTION={function:#x}", f"IRQ0_FAULT_COUNT={count}")
    if scene_symbols is not None:
        defines += ("C_DISPATCH=1",)
    payload, symbols = assemble("hiscore_probe.S", "hiscore-probe", work, layout.file_backed_bytes,
                                targets, defines=defines)
    edits = [(layout.data_file_offset + site, layout.image[site:site + 5].hex(),
              branch(layout.image[site:site + 1], site, layout.file_backed_bytes + symbols[calls[legacy][0]]))
             for legacy, site in sites.items()]
    if irq0_fault is not None:
        service = bytes.fromhex("cd310f93c0")
        site = layout.image.find(service, scene_symbols["hiscore_run_scene_abi"], layout.file_backed_bytes)
        if site == -1 or layout.image.find(service, site + 1, layout.file_backed_bytes) != -1:
            raise ValueError("Expected a unique C IRQ0 INT 31h/SETNC AL sequence")
        target = layout.file_backed_bytes + symbols["simulate_irq0_result"]
        edits.append((layout.data_file_offset + site, service.hex(), branch(b"\xe8", site, target)))
    patched, hooks = patch_road(source, layout, edits)
    result, append = append_payload(patched, payload)
    if record_patches:
        shift = load_le(result).data_file_offset - layout.data_file_offset
        for hook in hooks:
            hook["output_file_offset"] = hex(int(hook["file_offset"], 16) + shift)
        report = {"source_sha256": sha256(source).hexdigest(), "probe_sha256": sha256(result).hexdigest(),
                  "edits": hooks, "payload": append}
        (work / "probe.json").write_text(json.dumps(report, indent=2) + "\n")
    return result


def rally_probe(source, work, start_at_menu, *, capture_hiscore_audio=False, start_at_hiscore=False):
    if sha256(source).hexdigest() != RALLY_SHA256:
        raise ValueError("Expected the prepared RALLY.EXE")
    binary = bytearray(source)
    header = struct.unpack_from("<H", source, 8)[0] * 16
    payload_at = len(binary) - header
    defines = ("EXIT_AFTER_HISCORE=1",) if capture_hiscore_audio else ()
    payload, symbols = assemble("rally_hiscore_probe.S", "rally-probe", work, payload_at,
                                {"rally_status": 0xaa2}, defines=defines)
    site = 0x1009
    if binary[header + site:header + site + 3] != bytes.fromhex("e896fa"):
        raise ValueError("Unexpected RALLY Get Child Exit Code call")
    if payload_at + len(payload) + 0x100 > 0x282 * 16:
        raise ValueError("RALLY observer exceeds retained DOS memory")
    binary[header + site:header + site + 3] = b"\xe8" + struct.pack(
        "<h", payload_at + symbols["observe_hiscore_status"] - site - 3)
    if start_at_menu or capture_hiscore_audio or start_at_hiscore:
        menu = header + 0xfe2
        if binary[menu:menu + 5] != bytes.fromhex("c606f10402"):
            raise ValueError("Unexpected RALLY initial stage")
        binary[menu + 4] = 12 if capture_hiscore_audio or start_at_hiscore else 1
    binary.extend(payload)
    struct.pack_into("<HH", binary, 2, len(binary) % 512, (len(binary) + 511) // 512)
    return bytes(binary)


def png(raw, output):
    image = Image.frombytes("P", (320, 200), raw[DAC:])
    image.putpalette(bytes(channel << 2 | channel >> 4 for channel in raw[:DAC]))
    image.save(output)


def palette_trace(path):
    trace = path.read_bytes()
    if len(trace) != 36 * PALETTE_RECORD:
        raise ValueError(f"{path}: expected two setup writes and 17 updates per fade")
    records = [trace[i:i + PALETTE_RECORD] for i in range(0, len(trace), PALETTE_RECORD)]
    first, setup, *fades = records
    full = setup[PALETTE_HEADER.size:]
    if (PALETTE_HEADER.unpack_from(first) != (255, 0, 0, 0, 0) or
            first[PALETTE_HEADER.size:] != bytes(DAC) or
            PALETTE_HEADER.unpack_from(setup) != (0, 1, 0, 0, 0) or max(full) != 63):
        raise ValueError(f"{path}: unexpected initial black or score palette")
    changed = bytearray(full)
    changed[11 * 3:13 * 3] = bytes((0, 1, 63, 32, 8, 0))
    changed[250 * 3:252 * 3] = bytes((63, 17, 3, 4, 2, 1))
    if path.with_name("PALTEST.OUT").read_bytes() != changed:
        raise ValueError(f"{path}: partial palette writes changed the wrong colors")
    incoming = [63, *range(59, 0, -4), 0]
    outgoing = [0, *range(4, 64, 4), 63]
    for mode, shades in ((1, incoming), (2, outgoing)):
        for index, shade in enumerate(shades):
            row = fades[(mode - 1) * 17 + index]
            active = int(index != len(shades) - 1)
            expected_header = (mode, mode * active, shade, active, int(index != 0))
            expected_dac = bytes(max(0, component - shade) for component in full)
            if PALETTE_HEADER.unpack_from(row) != expected_header or row[PALETTE_HEADER.size:] != expected_dac:
                raise ValueError(f"{path}: incorrect DAC or state in phase {mode}, update {index}")
    return {"sha256": sha256(trace).hexdigest(), "initial_writes": 2,
            "fade_in_shades": incoming, "fade_out_shades": outgoing,
            "dac_components_per_write": DAC, "partial_rgb8_range": [11, 12], "partial_dac_range": [250, 251]}


def play(dosbox, work, watched, wait, start_at_menu, natural, keyboard, *, start_at_hiscore=False):
    if keyboard:
        keys = "-w 3 -p 0.5 down down enter , , right , , , , , , esc"
    elif start_at_menu:
        keys = "-w 3 -p 0.5 down down enter " + ", " * (16 if natural else 8) + "esc"
    else:
        # Skip the opening animations before making a selection in START.
        keys = "-w 10 -p 0.5 enter , enter " + ", " * 5 + "down down enter " + ", " * 8 + "esc"
    lines = (r"cd \WorldRal", "rally.exe") if start_at_hiscore else (r"cd \WorldRal", f"autotype {keys}", "rally.exe")
    (work / "PLAY.BAT").write_bytes(("\r\n".join(lines) + "\r\n").encode("ascii"))
    command = [dosbox, "--noprimaryconf", "--nolocalconf"]
    for setting in SOUND_CONFIG:
        command.extend(("--set", setting))
    command.extend(("-c", "mount c .", "-c", "c:", "-c", "call play.bat", "-c", "exit"))
    environment = dict(os.environ, SDL_VIDEODRIVER="offscreen", SDL_AUDIODRIVER="dummy")
    opened = []
    status = None
    with watch_assets(work, watched) as pending, (work / "dosbox.log").open("w") as log:
        process = subprocess.Popen(command, cwd=work, env=environment, stdout=log, stderr=subprocess.STDOUT)
        start = monotonic()
        try:
            while process.poll() is None and monotonic() - start < wait:
                for path, event in pending():
                    if event != "open":
                        continue
                    if path == START and any(row["path"] == HISCORE for row in opened):
                        status = (work / "CHILD.OUT").read_bytes()
                        opened.append({"path": path, "seconds": round(monotonic() - start, 3)})
                        break
                    if not any(row["path"] == path for row in opened):
                        opened.append({"path": path, "seconds": round(monotonic() - start, 3)})
                if status is not None:
                    break
                sleep(.02)
        finally:
            if process.poll() is None:
                process.terminate()
                try:
                    process.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    process.kill()
                    process.wait()
    (work / "opens.json").write_text(json.dumps(opened, indent=2) + "\n")
    if status is None or len(status) < (3 if start_at_hiscore else 6) or status[-3:] != b"\0\0\1":
        raise ValueError(f"{work}: HISCORE did not return DOS 0 followed by START. Opens: {opened}")
    if not {HISCORE, *HISCORE_FILES[1:]}.issubset(row["path"] for row in opened):
        raise ValueError(f"{work}: missing score scene resource reads")
    log = (work / "dosbox.log").read_text()
    if "Illegal read" in log or "Illegal write" in log:
        raise ValueError(f"{work}: DOSBox reported an illegal memory access")
    return {"asset_opens": opened, "child_status_hex": status.hex(), "next_stage": 1}


def read_keyboard(work, second_page_frame, escape_frame):
    fields = ("guest_frame", "scan", "key_state", "top_row", "delay_before", "delay_after")
    events = [dict(zip(fields, record)) for record in KEY_RECORD.iter_unpack((work / "KEYS.OUT").read_bytes())]
    if len(events) != 3 or [(event["scan"], event["key_state"]) for event in events] != [
            (0x4d, 0x80), (0xcd, 0), (0x01, 0x80)]:
        raise ValueError(f"{work}: unexpected Right make, Right break or Escape state: {events}")
    make, release, escape = events
    if not (make["top_row"] == 0 and make["delay_before"] > 0 and make["delay_after"] == 0 and
            make["guest_frame"] < second_page_frame < 350 < escape_frame and
            make["guest_frame"] < release["guest_frame"] < escape_frame == escape["guest_frame"]):
        raise ValueError(f"{work}: Right did not advance the page before the timer expired: {events}")
    return events


def read_assets(game, work, source):
    cod = (work / "CODS.OUT").read_bytes()
    assets = {name: (game / "wrf" / "DATA" / name, cod[offset - 0x14944:offset - 0x14944 + size])
              for name, (offset, size) in COD_ASSETS.items()}
    assets["FLG_TILE.RAW"] = game / HISCORE_FILES[1], (work / "FLAGS.OUT").read_bytes()
    assets["PORT16.RAW"] = game / HISCORE_FILES[2], (work / "PORT.OUT").read_bytes()
    for name, (path, loaded) in assets.items():
        if loaded != path.read_bytes():
            raise ValueError(f"{work}: {name} differs from its on-disk resource")

    image = load_le(source).image
    expected_map = bytearray(image[0x146b1:0x147b1])
    for index, character in enumerate(image[0x147b1:0x14814]):
        expected_map[character] = index
    if (work / "GLYPHMAP.OUT").read_bytes() != expected_map:
        raise ValueError(f"{work}: incorrect character-to-glyph table")
    fields = struct.unpack("<20I", (work / "LAYOUT.OUT").read_bytes())
    tile_offsets = (800, 1056, 1312, 1568, 1824, 2080, 2336, 2592, 2848, 2848, 2848, 3104, 3360, 3872)
    if fields != (*tile_offsets, 4384, 0x485bc, *([0x45d8c] * 4)):
        raise ValueError(f"{work}: incorrect portrait or background layout: {fields}")
    return {"files": {name: {"bytes": len(data), "sha256": sha256(data).hexdigest()}
                      for name, (_, data) in assets.items()},
            "glyph_map_sha256": sha256(expected_map).hexdigest(), "port_tile_offsets": tile_offsets,
            "port_arena_bytes": fields[14], "background_buffer_offset": fields[15], "wave_offsets": fields[16:]}


def mount_fixture(game, work):
    work.mkdir(parents=True)
    start_fixture(game, work)
    for name in HISCORE_FILES[1:]:
        target = work / name
        target.parent.mkdir(parents=True, exist_ok=True)
        copyfile(game / name, target)
    (work / HISCORE).parent.mkdir(parents=True, exist_ok=True)


def observe_early_hiscore_exit(dosbox, work, timeout):
    rally = work / RALLY
    rally.write_bytes(rally_probe(rally.read_bytes(), work, False, capture_hiscore_audio=True))
    command = [dosbox, "--noprimaryconf", "--nolocalconf"]
    for setting in SOUND_CONFIG:
        command.extend(("--set", setting))
    command.extend(("-c", "mount c .", "-c", "c:", "-c", r"cd \WorldRal", "-c", r"rally.exe > C:\CONSOLE.OUT"))
    environment = dict(os.environ, SDL_VIDEODRIVER="offscreen", SDL_AUDIODRIVER="dummy")
    with (work / "dosbox.log").open("w") as log:
        process = subprocess.Popen(command, cwd=work, env=environment, stdout=log, stderr=subprocess.STDOUT)
        start = monotonic()
        child = work / "CHILD.OUT"
        try:
            while process.poll() is None and monotonic() - start < timeout:
                if child.exists() and child.stat().st_size >= 3:
                    break
                sleep(.02)
        finally:
            if process.poll() is None:
                process.terminate()
                process.wait(timeout=5)

    status = child.read_bytes()[:3] if child.is_file() else b""
    console_file = work / "CONSOLE.OUT"
    console = console_file.read_text(encoding="ascii", errors="replace") if console_file.is_file() else ""
    log = (work / "dosbox.log").read_text()
    if "Illegal read" in log or "Illegal write" in log or len(status) != 3:
        raise ValueError(f"{work}: expected an early HISCORE return, got {status.hex()}")
    return status, console.strip()


def asset_failure(game, dosbox, work, source, name, defect, timeout):
    mount_fixture(game, work)
    (work / HISCORE).write_bytes(source)
    asset = work / name
    if defect == "missing":
        asset.unlink()
    elif defect == "short":
        with asset.open("r+b") as stream:
            stream.truncate(asset.stat().st_size - 1)
    else:
        with asset.open("ab") as stream:
            stream.write(bytes(2))
    status, console = observe_early_hiscore_exit(dosbox, work, timeout)
    if status[:2] != bytes((2, 0)) or "Could not open file" not in console or asset.name.lower() not in console.lower():
        raise ValueError(f"{work}: expected DOS exit 2 and a diagnostic naming {asset.name}, got {status.hex()}")
    return {"asset": name, "defect": defect, "child_status_hex": status.hex(), "console": console}


def read_lifecycle(work):
    shared = bytes(range(219, 0, -1))
    checks = {
        "initial_vga": ("INITVGA.OUT", bytes(PAGE) + shared + bytes((0x7a, 0x3d))),
        "saved_shared": ("SAVED.OUT", shared),
        "cleared_frame": ("CLEAR.OUT", bytes((0x69,)) + bytes(PAGE) + bytes((0x96,))),
        "restored_shared": ("RESTORE.OUT", shared + bytes((0xa2, 0x4b))),
    }
    results = {}
    for key, (path, expected) in checks.items():
        actual = (work / path).read_bytes()
        if actual != expected:
            raise ValueError(f"{work}: unexpected data in {path}")
        results[key] = {"bytes": len(actual), "sha256": sha256(actual).hexdigest()}
    return results


def read_timer(work, source, fault=None):
    fields = ("vector_offset", "vector_selector", "pit_status", "irq0_masked",
              "bios_ticks", "period", "pending_ticks", "frame_ticks", "le_base", "virtual_irqs")
    data = (work / "TIMER.OUT").read_bytes()
    sample_bytes = 3 * TIMER_SAMPLE.size
    before, active, restored = [dict(zip(fields, values)) for values in
                                TIMER_SAMPLE.iter_unpack(data[:sample_bytes])]
    report = {"before": before, "active": active, "restored": restored}
    if fault is not None:
        function, count = fault
        calls, rejections = struct.unpack("<II", data[sample_bytes:])
        expected_calls = 3 if function == 0x205 and count == 1 else 2
        if (calls, rejections) != (expected_calls, count):
            raise ValueError(f"{work}: unexpected IRQ0 attempt counts: {calls}, {rejections}")
        report["fault"] = {"dpmi_function": hex(function), "calls": calls, "rejections": rejections}
        if count == 2:
            state = ("vector_offset", "vector_selector", "pit_status", "irq0_masked", "period", "virtual_irqs")
            if any(before[k] != active[k] for k in state) or any(restored.values()):
                raise ValueError(f"{work}: exhausted IRQ0 setup changed vector, PIT, or PIC: {report}")
            return report
    vector = "vector_offset", "vector_selector"
    active_entry = active["vector_offset"] - active["le_base"]
    if (any(before[k] != restored[k] for k in vector) or active["vector_selector"] == 0 or
            not any(active[k] != before[k] for k in vector) or active["pit_status"] != 0x30 or
            restored["pit_status"] != 0x36 or active["irq0_masked"] != 0 or
            not 15000 <= active["period"] <= 18000 or not 1 <= restored["frame_ticks"] <= 4 or
            not 1 <= (restored["bios_ticks"] - active["bios_ticks"]) % 0x1800b0 < 1500):
        raise ValueError(f"{work}: IRQ0 failed to advance or restore: {before}, {active}, {restored}")
    layout = load_le(source)
    if sha256(source).hexdigest() == REFERENCE_SHA256 or fault is not None:
        if active_entry != 0x22db1:
            raise ValueError(f"{work}: expected the original IRQ0 entry, got {active_entry:#x}")
    elif not 0x14f820 <= active_entry < layout.file_backed_bytes:
        raise ValueError(f"{work}: C IRQ0 entry is outside the appended payload: {active_entry:#x}")
    report["active_entry"] = hex(active_entry)
    return report


def read_retrace(work):
    fields = ("frame_ticks", "copy_ticks", "ratio", "pit_period", "split_delay",
              "ram_zero", "vga_zero", "pic_before", "pic_after", "irq_before", "irq_after")
    report = dict(zip(fields, struct.unpack("<IIIHH6B", (work / "RETRACE.OUT").read_bytes())))
    frame_ticks, copy_ticks = report["frame_ticks"], report["copy_ticks"]
    if not (15000 <= frame_ticks <= 18000 and 0 < copy_ticks <= frame_ticks):
        raise ValueError(f"{work}: invalid retrace or copy duration: {report}")
    ratio = max(0x10000, min(0xe1000, (frame_ticks << 16) // copy_ticks))
    half_period = report["pit_period"] // 2
    delay = half_period - half_period * (ratio - 0x10000) // 0xd3800
    if (report["ratio"] != ratio or report["split_delay"] != delay or not 15000 <= report["pit_period"] <= 18000
            or report["ram_zero"] != 1 or report["vga_zero"] != 1
            or report["pic_before"] != report["pic_after"] or report["irq_before"] != report["irq_after"]):
        raise ValueError(f"{work}: unexpected split calculation or VGA/IRQ state: {report}")
    return report


def run(game, dosbox, work, source, fixture, *, instrumented, natural, keyboard, timeout,
        expected_scores=None, asset_audit=False, lifecycle=False, timer_audit=False,
        retrace_audit=False, irq0_fault=None, scene_symbols=None, start_at_menu=False):
    mount_fixture(game, work)
    start_at_menu = start_at_menu or instrumented
    target = work / HISCORE
    target.write_bytes(guest_probe(source, work, not (natural or keyboard), keyboard,
                                   score_audit=expected_scores is not None, asset_audit=asset_audit,
                                   lifecycle=lifecycle, timer_audit=timer_audit,
                                   retrace_audit=retrace_audit, irq0_fault=irq0_fault, scene_symbols=scene_symbols)
                       if instrumented else source)
    (work / RALLY).write_bytes(rally_probe((work / RALLY).read_bytes(), work, start_at_menu))
    if fixture is not None:
        (work / SCORE).write_bytes(fixture)
    watched = ASSETS if fixture is not None else tuple(p for p in ASSETS if p != SCORE)
    report = play(dosbox, work, watched, timeout, start_at_menu, natural, keyboard)
    scores = next(path for path in (work / SCORE).parent.iterdir()
                  if path.name.upper() == "HISCORE.DAT").read_bytes()
    expected_size = 512 if expected_scores is None else len(fixture)
    if len(scores) != expected_size or (fixture is not None and scores != fixture):
        raise ValueError(f"{work}: score table missing or changed")
    report.update({"hiscore_sha256": sha256(source).hexdigest(), "mounted_sha256": digest(target),
                   "rally_sha256": digest(work / RALLY), "starts_at_menu": start_at_menu,
                   "score_sha256": sha256(scores).hexdigest(), "score_bytes": len(scores)})
    if instrumented:
        if asset_audit:
            report["resources"] = read_assets(game, work, source)
        if lifecycle:
            report["lifecycle"] = read_lifecycle(work)
        if timer_audit:
            report["timer"] = read_timer(work, source, irq0_fault)
        if retrace_audit:
            report["retrace"] = read_retrace(work)
        readback = (work / "SCORE.IN").read_bytes()
        pages = (work / "PAGES.OUT").read_bytes()
        if expected_scores is not None:
            loaded = (work / "LOAD.IN").read_bytes()
            span, = struct.unpack("<I", (work / "LOAD.OUT").read_bytes())
            if (span != len(expected_scores) or loaded != expected_scores or
                    not any(item["path"] == SCORE for item in report["asset_opens"])):
                raise ValueError(f"{work}: score load did not produce the expected table and arena span")
            report["score_load"] = {"arena_bytes": span, "before_compose_sha256": sha256(loaded).hexdigest(),
                                    "after_compose_sha256": sha256(readback).hexdigest()}
            shared = (work / "SHARED.IN").read_bytes()
            if len(shared) != 219 or shared != (work / "SHARED.OUT").read_bytes():
                raise ValueError(f"{work}: High Scores did not restore the RALLY shared state")
            report["restored_shared_state"] = {"bytes": len(shared), "sha256": sha256(shared).hexdigest()}
        expected_score_memory = scores if expected_scores is None else expected_scores
        if readback != expected_score_memory or len(pages) != 4 * PAGE:
            raise ValueError(f"{work}: guest score data or composed sheet is incomplete")
        report["escape_guest_frame"], = struct.unpack("<I", (work / "ESCAPE.OUT").read_bytes())
        if natural or keyboard:
            report["second_page_guest_frame"], = struct.unpack("<I", (work / "SCROLL.OUT").read_bytes())
            if keyboard:
                report["keyboard_events"] = read_keyboard(work, report["second_page_guest_frame"],
                                                         report["escape_guest_frame"])
            elif not 350 < report["second_page_guest_frame"] < report["escape_guest_frame"]:
                raise ValueError(f"{work}: expected the timer-driven second page before Escape")
        report["pages_sha256"] = [sha256(pages[i:i + PAGE]).hexdigest() for i in range(0, len(pages), PAGE)]
        if len(set(report["pages_sha256"])) != 4:
            raise ValueError(f"{work}: expected four distinct score pages")
        glyphs = (work / "GLYPHS.OUT").read_bytes()
        if len(glyphs) != PAGE or glyphs.count(0x7d) == PAGE:
            raise ValueError(f"{work}: glyph probe did not render into a complete RAM canvas")
        report["glyph_fixture_sha256"] = sha256(glyphs).hexdigest()
        report["palette_trace"] = palette_trace(work / "PALTRACE.OUT")
    return report


def compare(output, dosbox, reference, candidate, *, instrumented, natural, keyboard):
    result = {"reference": reference, "candidate": candidate}
    if "score_load" not in reference and reference["score_sha256"] != candidate["score_sha256"]:
        raise ValueError(f"{output}: score files differ between builds")
    if reference.get("score_load") != candidate.get("score_load"):
        raise ValueError(f"{output}: guest score data or arena span differs between builds")
    if reference.get("resources") != candidate.get("resources"):
        raise ValueError(f"{output}: resource data or memory layout differs between builds")
    if reference.get("lifecycle") != candidate.get("lifecycle"):
        raise ValueError(f"{output}: scene start, frame clear or handoff differs between builds")
    if "timer" in reference:
        delta = candidate["second_page_guest_frame"] - reference["second_page_guest_frame"]
        if abs(delta) > 2:
            raise ValueError(f"{output}: timed page transition differed by {delta} VGA frames")
        result["second_page_delta_frames"] = delta
    if instrumented:
        if reference["palette_trace"]["sha256"] != candidate["palette_trace"]["sha256"]:
            raise ValueError(f"{output}: DAC and fade state traces differ between builds")
        a, b = ((output / variant / "GLYPHS.OUT").read_bytes() for variant in ("reference", "candidate"))
        result["glyph_fixture_pixel_diff"] = sum(left != right for left, right in zip(a, b))
        frames = []
        samples = {0: 0, 5: 200 if keyboard else 0} if natural or keyboard else dict(enumerate((0, 200, 400, 600, 4, 0)))
        for frame, y in samples.items():
            name = f"PAGE{frame}.VGA"
            a, b = ((output / variant / name).read_bytes() for variant in ("reference", "candidate"))
            if len(a) != len(b) or len(a) != DAC + PAGE:
                raise ValueError(f"{output}: incomplete VGA or DAC data at row {y}")
            guest_frame = 350 if frame == 5 else 40 + frame
            transfer = {}
            for variant in ("reference", "candidate"):
                record = (output / variant / f"COPY{frame}.OUT").read_bytes()
                observed_frame, address, pixels, shared = COPY_RECORD.unpack(record)
                if observed_frame != guest_frame or pixels != 1 or shared != 1:
                    raise ValueError(f"{output}: {variant} did not copy the full frame while preserving scene state"
                                     f" at guest frame {guest_frame}")
                transfer[variant] = {"vga_pointer": hex(address), "ram_equals_vga": bool(pixels),
                                     "shared_state_bytes_unchanged": 219}
            png(b, output / f"page-{frame}.png")
            frames.append({"top_row": y, "guest_frame": guest_frame, "presentation": transfer,
                           "index_sha256": sha256(b[DAC:]).hexdigest(),
                           "dac_sha256": sha256(b[:DAC]).hexdigest(),
                           "index_diff": sum(left != right for left, right in zip(a[DAC:], b[DAC:])),
                           "dac_diff": sum(left != right for left, right in zip(a[:DAC], b[:DAC]))})
        result["frames"] = frames
        escape = (output / "candidate/PAGE6.VGA").read_bytes()
        if len(escape) != DAC + PAGE:
            raise ValueError(f"{output}: incomplete VGA capture at Escape")
        png(escape, output / "escape.png")
        result["candidate_escape_vga_sha256"] = sha256(escape).hexdigest()
        fading = (output / "candidate/PAGE7.VGA").read_bytes()
        if len(fading) != DAC + PAGE:
            raise ValueError(f"{output}: incomplete VGA capture during fade-out")
        png(fading, output / "fade-out.png")
    else:
        times = [run["asset_opens"][-1]["seconds"] - next(
            asset["seconds"] for asset in run["asset_opens"] if asset["path"] == HISCORE)
                 for run in (reference, candidate)]
        if min(times) < 7 or abs(times[0] - times[1]) > 1.5:
            raise ValueError(f"{output}: a score scene exited ahead of the scripted Escape: {times}")
    result["dosbox"] = subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0]
    report = output / "report.json"
    report.write_text(json.dumps(result, indent=2) + "\n")
    if instrumented and (reference["pages_sha256"] != candidate["pages_sha256"] or
                         result["glyph_fixture_pixel_diff"] or
                         any(frame["index_diff"] or frame["dac_diff"] for frame in frames)):
        raise ValueError(f"{output}: glyphs, composed pages, indexed VGA or DAC differ. See {report}")


def irq0_fault_cases(game, dosbox, output, source, scene_symbols, timeout):
    report = {"cases": {}, "hiscore_sha256": sha256(source).hexdigest(),
              "dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0]}
    fixture = varied_scores()
    for label, function in (("lookup", 0x204), ("install", 0x205)):
        recovered = f"{label}-retry"
        work = output / recovered
        report["cases"][recovered] = run(game, dosbox, work, source, fixture, instrumented=True, natural=True,
                                         keyboard=False, timeout=timeout, timer_audit=True,
                                         irq0_fault=(function, 1), scene_symbols=scene_symbols)
        png((work / "PAGE6.VGA").read_bytes(), work / "escape.png")
        print(f"PASS IRQ0 {recovered}: DOS 0", flush=True)

        exhausted = f"{label}-exhausted"
        work = output / exhausted
        mount_fixture(game, work)
        fault = (function, 2)
        target = work / HISCORE
        target.write_bytes(guest_probe(source, work, False, False, timer_audit=True,
                                       irq0_fault=fault, scene_symbols=scene_symbols))
        status, console = observe_early_hiscore_exit(dosbox, work, timeout)
        if status[:2] != bytes((10, 0)) or "HISCORE: unable to install IRQ0 timer." not in console:
            raise ValueError(f"{work}: expected IRQ0 error 10 and diagnostic, got {status.hex()} {console}")
        if (work / "PAGE0.VGA").exists():
            raise ValueError(f"{work}: the scene presented a frame after IRQ0 setup failed")
        report["cases"][exhausted] = {"child_status_hex": status.hex(), "console": console,
                                     "mounted_sha256": digest(target), "timer": read_timer(work, source, fault)}
        print(f"PASS IRQ0 {exhausted}: DOS 10", flush=True)
    (output / "report.json").write_text(json.dumps(report, indent=2) + "\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "candidate", "output"):
        parser.add_argument(name, type=Path)
    malformed = malformed_scores()
    cases = parser.add_mutually_exclusive_group()
    cases.add_argument("--case", choices=("existing", "varied", "missing", "natural", "keyboard", "release", "menu-release",
                                         "assets", "lifecycle", "timer", "retrace", *malformed))
    cases.add_argument("--malformed", action="store_true", help="compare only malformed score-file fixtures")
    cases.add_argument("--asset-errors", action="store_true", help="exercise missing and wrong-sized HISCORE assets")
    cases.add_argument("--irq0-faults", action="store_true", help="reject the C IRQ0 vector services under DOSBox")
    parser.add_argument("--timeout", type=float, default=45)
    args = parser.parse_args()
    game, dosbox, candidate, output = map(Path.resolve, (args.game, args.dosbox, args.candidate, args.output))
    reference = (game / HISCORE).read_bytes()
    if sha256(reference).hexdigest() != REFERENCE_SHA256:
        parser.error("Expected the prepared reference HISCORE.EXE")
    sources = {"reference": reference, "candidate": candidate.read_bytes()}
    if args.irq0_faults:
        irq0_fault_cases(game, dosbox, output, sources["candidate"], read_scene_symbols(candidate, sources["candidate"]),
                         args.timeout)
        return
    if args.asset_errors:
        checks = {"missing-reference": ("reference", HISCORE_FILES[2], "missing"),
                  "missing-candidate": ("candidate", HISCORE_FILES[2], "missing"),
                  "short-background": ("candidate", HISCORE_FILES[1], "short"),
                  "oversize-font": ("candidate", "wrf/DATA/FONT8X82.COD", "long")}
        report = {label: asset_failure(game, dosbox, output / label, sources[build], name, defect, args.timeout)
                  for label, (build, name, defect) in checks.items()}
        if report["missing-reference"] != report["missing-candidate"]:
            raise ValueError("missing-file behavior differs between builds")
        (output / "report.json").write_text(json.dumps(report, indent=2) + "\n")
        print(f"PASS asset-errors: {output / 'report.json'}", flush=True)
        return
    defaults = load_le(reference).image[0x24335:0x24535]
    saved = (game / SCORE).read_bytes() if (game / SCORE).is_file() else None
    fixtures = {"existing": saved if saved is not None else varied_scores(), "varied": varied_scores(),
                "missing": None, "natural": saved, "keyboard": saved, "release": saved}
    selected = (args.case,) if args.case else malformed if args.malformed else tuple(fixtures)
    release_cases = {"release", "menu-release"}
    scene_symbols = (read_scene_symbols(candidate, sources["candidate"])
                     if any(label not in release_cases for label in selected) else None)
    fixtures.update(assets=varied_scores(), lifecycle=varied_scores(), timer=saved,
                    retrace=varied_scores(), **{"menu-release": saved}, **malformed)
    for label in selected:
        work = output / label
        instrumented = label not in release_cases
        natural = label in ("natural", "timer")
        keyboard = label == "keyboard"
        fixture = fixtures[label]
        expected_scores = complete_scores(fixture, defaults) if label in malformed else None
        with ThreadPoolExecutor(2) as pool:
            jobs = {name: pool.submit(run, game, dosbox, work / name, source,
                                      expected_scores if name == "reference" and expected_scores is not None else fixture,
                                      instrumented=instrumented, natural=natural, keyboard=keyboard, timeout=args.timeout,
                                      expected_scores=expected_scores, asset_audit=label == "assets",
                                      lifecycle=label == "lifecycle", timer_audit=label == "timer",
                                      retrace_audit=label == "retrace",
                                      start_at_menu=label == "menu-release",
                                      scene_symbols=scene_symbols if name == "candidate" else None)
                    for name, source in sources.items()}
            pair = {name: job.result() for name, job in jobs.items()}
        compare(work, dosbox, **pair, instrumented=instrumented, natural=natural, keyboard=keyboard)
        print(f"PASS {label}: {work / 'report.json'}", flush=True)


if __name__ == "__main__":
    main()
