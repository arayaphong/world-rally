#!/usr/bin/env python3
"""Verify the Scotland work-item map against ROAD's LE bytes and saved DOSBox evidence."""

import argparse
from collections import Counter
from hashlib import sha256
import json
from pathlib import Path
import re
from runpy import run_path

from le_image import load_le


EVIDENCE = Path(__file__).resolve().parents[1]
ROAD_SHA256 = "3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a"
ROW = re.compile(r"^([0-9a-f]+):\s+([0-9a-f]+)\s+(\S.*)$")

# File offsets, half-open ranges. Integers denote work items; strings denote retained callers or helpers.
OWNERS = (
    (0xe36e, 0xe3ac, "DOS timing"), (0x308f0, 0x30918, "DOS timing"),
    (0xa6a62, 0xa6a75, "WAV playback"), (0x7244c, 0x7253c, "scene dispatch"),
    (0x5ded8, 0x5defa, "car loop and previous-position copy"), (0x5defa, 0x5dfb7, 1),
    (0x5dfb7, 0x5dfe7, "car loop and opposing driver dispatch"),
    (0x31881, 0x31894, "effect output reset"), (0x319fe, 0x31a2a, "brake effect helper"),
    (0x5dfe7, 0x5e0b7, 4), (0x5e0b7, 0x5e37b, 6),
    (0x5e37b, 0x5e539, 3), (0x5e539, 0x5e57b, 5),
    (0x5e57b, 0x5e643, "car presentation and effect setup"), (0x5e643, 0x5e6c6, 12),
    (0x5e6c6, 0x5e6ec, 14), (0x5e6ec, 0x5e6f7, 5), (0x5e6f7, 0x5ea32, 6),
    (0x5ea32, 0x5ea5f, "car presentation timers"), (0x5ea5f, 0x5eb58, 5),
    (0x5eb58, 0x5eb73, 6), (0x5eb73, 0x5eb93, 9), (0x5eb93, 0x5eed6, 6),
    (0x5eed6, 0x5ef58, 14), (0x5ef58, 0x5ef77, 11), (0x5ef77, 0x5f03d, 2),
    (0x5f03d, 0x5f2e5, 5), (0x5f2e5, 0x5f341, 14), (0x5f341, 0x5f36e, 6),
    (0x5f36e, 0x5f62a, 9), (0x5f62a, 0x5f820, "car presentation and effect output"),
    (0x5f820, 0x5f8c6, 10), (0x5f8c6, 0x5f9c9, 11), (0x5f9c9, 0x5fbbd, 12),
    (0x5fbbd, 0x5fbd8, 6), (0x5fbd8, 0x5fbf2, 14), (0x5fbf2, 0x5fc64, 15),
    (0x5fc64, 0x5fc7c, "car icon"), (0x5fc7c, 0x5fc82, 14),
    (0x5fc82, 0x5fca6, "car icon"),
    (0x6084c, 0x60d24, 13), (0x60d24, 0x60dec, 14),
    (0x5ada6, 0x5b066, 7), (0x5a06e, 0x5ab98, 8),
    (0x72548, 0x7260e, "impact rendering"),
    (0x6a085, 0x6a164, 11), (0x64394, 0x648fa, 16),
    (0x6491c, 0x64a80, "shared object pool operations"),
    (0x6a224, 0x6a25d, "opposing driver scheduling"),
    (0x6a286, 0x6a36a, "opposing driver scheduling"),
    (0x60ebc, 0x60ee5, 14), (0x60ee5, 0x60f8e, "scene palette and shake"),
)
EXTRA = (
    ("Build rank list", 0x6a085, 0x6a164), ("Update moving objects", 0x64394, 0x648fa),
    ("Reserve object entries", 0x6491c, 0x6494a), ("Remove object entry", 0x6494a, 0x6496f),
    ("Wrap and sort object entry", 0x6496f, 0x64a80),
    ("Deliver scheduled command", 0x6a224, 0x6a25d), ("Schedule opposing car command", 0x6a286, 0x6a36a),
    ("Target expiry and palette", 0x60ebc, 0x60f8e),
)


def checked_saved_sites(binary, maps):
    sites = {}
    for line in (maps / "call-sites.asm").read_text().splitlines():
        match = ROW.fullmatch(line)
        if match:
            position, encoding, instruction = match.groups()
            address, encoded = int(position, 16), bytes.fromhex(encoding)
            if binary[address:address + len(encoded)] != encoded:
                raise ValueError(f"Saved instruction differs at {address:#x}")
            sites[address] = (encoding, instruction)
    return sites


def progress():
    keyboard = json.loads((EVIDENCE / "2026-12-06-road-keyboard-c/keyboard-report.json").read_text())
    cases = keyboard["cases"]
    observed = cases["road-c-observed"]
    plain = cases["road-c"]
    masks = {row["mask"] for row in observed["motion"]["events"]}
    if (set(cases) != {"road-c", "road-c-observed"} or any("failure" in phase for phase in cases.values())
            or "road_keyboard_read" not in plain["build"]["symbols"]
            or not {"0x20000000", "0x10000000", "0xa0000000", "0x60000000"} <= masks):
        raise ValueError("Keyboard evidence does not establish acceptance of work 1")
    speed = json.loads((EVIDENCE / "2026-12-06-road-scotland-speed-fixture/speed-report.json").read_text())
    finish = json.loads((EVIDENCE / "2026-12-06-road-finish-dosbox/first.json").read_text())
    if (speed["source_road_sha256"] != ROAD_SHA256 or not speed["passed"] or len(speed["cases"]) != 15
            or finish["road_probe"]["original_sha256"] != ROAD_SHA256 or finish["finish"]["transition"] != 6):
        raise ValueError("Missing speed or finish reference result")
    states = dict.fromkeys(range(1, 17), "planned")
    states.update({1: "C accepted", 2: "LE speed fixture passed", 11: "LE finish reference passed"})
    accepted = Counter(states.values())["C accepted"]
    return {"work_states": states, "accepted": accepted, "total": len(states),
            "percent_by_work_item": 100 * accepted / len(states),
            "keyboard_build": plain["build"]["road_sha256"], "speed_reference": speed["run"]["road_sha256"],
            "finish_reference": finish["road_probe"]["patched_sha256"]}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("road", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    binary = args.road.read_bytes()
    if sha256(binary).hexdigest() != ROAD_SHA256:
        raise SystemExit("Expected the prepared WAV ROAD.EXE")
    base = load_le(binary).data_file_offset
    maps = EVIDENCE / "2026-12-06-road-drive-call-map"
    evidence = json.loads((maps / "call-map.json").read_text())
    if evidence["road_sha256"] != ROAD_SHA256 or len(evidence["action_table"]) != 9 or len(evidence["impact_table"]) != 4:
        raise ValueError("Unexpected LE evidence or table sizes")
    sites = checked_saved_sites(binary, maps)
    if len(sites) != sum(item["instructions"] for item in evidence["routines"]):
        raise ValueError("Saved call-map instructions have changed")
    walk = run_path(str(maps / "inspect-road-drive-calls.py"))["walk"]
    args.output.mkdir(parents=True, exist_ok=True)
    extra_edges = []
    with (args.output / "audit-sites.asm").open("w") as listing:
        for title, start, stop in EXTRA:
            instructions, edges = walk(args.road, start, stop, {})
            if sites.keys() & instructions.keys():
                raise ValueError(f"Duplicate analyzed instructions at {start:#x}")
            sites.update(instructions)
            listing.write(f"\n# {title} · LE object 1 {start - base:#x}, file {start:#x}\n")
            for site, (encoding, instruction) in sorted(instructions.items()):
                listing.write(f"{site:05x}: {encoding:30} {instruction}\n")
            for site, kind, target, operand in edges:
                if target is None:
                    raise ValueError(f"New unresolved transfer at {site:#x}: {operand}")
                if kind == "call" or not start <= target < stop:
                    extra_edges.append({"caller_le": hex(start - base), "site_file": hex(site),
                                        "site_le": hex(site - base), "kind": kind, "target_le": hex(target - base)})

    counts = Counter()
    for site, (encoding, _) in sites.items():
        end = site + len(bytes.fromhex(encoding))
        owners = [owner for first, last, owner in OWNERS if first <= site and end <= last]
        if len(owners) != 1:
            raise ValueError(f"Expected one owner for instruction at {site:#x}; got {owners!r}")
        counts[str(owners[0])] += 1
    if not {str(task) for task in range(1, 17)} <= counts.keys():
        raise ValueError("At least one work item has no mapped instructions")

    status = progress()
    report = {"road_sha256": ROAD_SHA256, "scoped_instruction_count": len(sites),
              "instruction_counts_by_owner": dict(sorted(counts.items())), "progress": status,
              "intervals": [{"file_start": hex(start), "file_end_exclusive": hex(end),
                             "le_start": hex(start - base), "le_end_exclusive": hex(end - base), "owner": owner}
                            for start, end, owner in sorted(OWNERS)],
              "added_call_and_boundary_edges": extra_edges}
    (args.output / "scotland-audit.json").write_text(json.dumps(report, indent=2) + "\n")
    print(f"Mapped {len(sites)} scoped instructions. "
          f"{status['accepted']} of {status['total']} work items accepted in C "
          f"({status['percent_by_work_item']:.2f}%).")


if __name__ == "__main__":
    main()
