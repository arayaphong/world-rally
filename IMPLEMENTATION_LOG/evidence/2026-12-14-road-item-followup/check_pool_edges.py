#!/usr/bin/env python3
"""Exercise valid near-capacity inputs in the original POWERUP dispatch only."""

import argparse
import gzip
from hashlib import sha256
import json
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path.insert(0, str(ROOT / "tools/decomp/tools"))
from check_road_powerup_dosbox import CARS, CAR_SIZE, END, OBJECT, OBJECT_FIELDS, OUTPUT_HEADER, RECORD_SIZE
from check_road_powerup_dosbox import ROAD_SHA256, TESTS, build, build_fixture, fixture, run_case, scenario, thing

CASES = ((0, 252, [253, 254]), (0, 253, [254, 255]), (0, 254, [255]),
         (6, 246, [253, 254]), (6, 247, [254, 255]), (6, 248, [255]), (6, 249, []))
SAME_POSITION = (thing(499, id=12, lateral=420, type=3), thing(499, id=13, lateral=420, type=0), END, END)


def decode(raw):
    results = []
    for i, (selector, count, ends) in enumerate(CASES):
        record = raw[i * RECORD_SIZE:(i + 1) * RECORD_SIZE]
        header = OUTPUT_HEADER.unpack_from(record)
        inventory = int.from_bytes(record[OUTPUT_HEADER.size + 0x114:OUTPUT_HEADER.size + 0x118],
                                   "little", signed=True)
        pool = [dict(zip(OBJECT_FIELDS, row)) for row in
                OBJECT.iter_unpack(record[OUTPUT_HEADER.size + CARS * CAR_SIZE:])]
        sentinels = [i for i, row in enumerate(pool) if row["id"] == 0xffff and row["distance"] == 0xffffffff]
        original = [row["distance"] for row in pool if row["id"] == 12]
        new = [row for row in pool if row["id"] == 0 and row["type"] == 3]
        births = 7 if selector == 6 else 1
        assert len(new) == births and all(row["distance"] == 0 for row in new)
        assert sentinels == ends and header[6] == 0xd00dfeed and inventory == -1
        assert original == list(range(20, 20 + count))
        results.append({"selector": selector, "initial_objects": count, "created": len(new),
                        "original_objects_preserved": len(original), "terminator_indices": sentinels,
                        "consumed": inventory == -1, "after_pool_canary": hex(header[6])})
    return results


def decode_order(raw):
    record = raw[len(CASES) * RECORD_SIZE:]
    header = OUTPUT_HEADER.unpack_from(record)
    pool = [dict(zip(OBJECT_FIELDS, row)) for row in
            OBJECT.iter_unpack(record[OUTPUT_HEADER.size + CARS * CAR_SIZE:])]
    assert [row["id"] for row in pool[:11]] == [0] * 7 + [12, 13, 0xffff, 0xffff]
    assert all(row["distance"] == 499 for row in pool[:9])
    assert pool[0]["lateral"] == pool[7]["lateral"] == pool[8]["lateral"] == 420
    assert [row["type"] for row in pool[7:9]] == [3, 0] and header[6] == 0xd00dfeed
    return {"distance": 499, "ids_in_order": [row["id"] for row in pool[:9]],
            "lateral_in_order": [row["lateral"] for row in pool[:9]],
            "types_in_order": [row["type"] for row in pool[:9]], "terminator_indices": [9, 10]}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for field in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(field, type=Path)
    args = parser.parse_args()
    game, dosbox, handoff, output = [getattr(args, field).resolve() for field in ("game", "dosbox", "handoff", "output")]
    road = game / "WorldRal/ROAD.EXE"
    assert sha256(road.read_bytes()).hexdigest() == ROAD_SHA256
    state = bytes.fromhex(json.loads(handoff.read_text())["rebuilt"]["road_in_hex"])
    assert sha256(state).hexdigest() == "1b4f9352c2c3dff1e33fd8d5ed23ea5624c89455f36c0d381d65124d63d0fe2a"
    output.mkdir(parents=True)
    launcher, _ = build([TESTS / "road_replay_probe.c"])
    binary, patch = build_fixture(road, output)
    inputs = []
    for selector, count, _ in CASES:
        records = (*(thing(i + 20) for i in range(count)), END, END)
        _, header, cars, pool, _ = scenario("valid_pool", selector, {}, distance=1, pool=records)
        inputs.append(fixture(header, cars, pool))
    _, header, cars, pool, _ = scenario("same_position", 6, {}, pool=SAME_POSITION)
    inputs.append(fixture(header, cars, pool))
    raw_in = b"".join(inputs)
    work = output / "dosbox"
    status = run_case(game, dosbox, work, binary, launcher, state, False,
                      fixture_files=(("POWERUP.IN", raw_in),))
    raw_out = (work / "POWERUP.OUT").read_bytes()
    for name, raw in (("POWERUP.IN", raw_in), ("POWERUP.OUT", raw_out)):
        (output / f"{name}.gz").write_bytes(gzip.compress(raw, mtime=0))
    assert status["dosbox_exit"] == status["dos_child_exit"] == 0 and not status["illegal_access"]
    assert len(raw_out) == RECORD_SIZE * (len(CASES) + 1)
    report = {"status": status, "patch": patch, "reference_sha256": ROAD_SHA256,
              "in_sha256": sha256(raw_in).hexdigest(), "out_sha256": sha256(raw_out).hexdigest(),
              "cases": decode(raw_out), "same_position": decode_order(raw_out)}
    (output / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    print(f"{len(CASES)} original near-capacity dispatch cases and one ordering case passed")


if __name__ == "__main__":
    main()
