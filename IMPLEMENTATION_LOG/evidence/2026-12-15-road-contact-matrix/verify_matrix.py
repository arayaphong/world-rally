#!/usr/bin/env python3
"""Offline audit and searchable index for ROAD.LE contact records and live grid samples."""
import argparse
from collections import Counter, defaultdict
import csv
import gzip
import io
import json
from pathlib import Path
import struct

from matrix import HERE, cases, grid, inputs, inventory, probe, signed_word, verify
from run import BATCH, chunks, digest


def require(value, label):
    if not value:
        raise ValueError(label)


def unpack(data):
    record = probe.snapshot(data)
    record["moving"] = list(record["moving"])
    return record


def raw(path, name):
    return gzip.decompress((path / (name + ".gz")).read_bytes())


def check_log(path):
    log = raw(path, "dosbox.log")
    require(b"Illegal read" not in log and b"Illegal write" not in log and
            b"dosbox-staging version 0.83.1" in log, path)


def observe_grid(path, group):
    """Match each live contact to exactly one loaded placement and the first overlapping box."""
    check_log(path)
    hits = grid.track.decode(grid.FIXED_ROW, grid.FIXED_FIELDS, raw(path, "FIXED.OUT"))
    race = {i["frame"]: i for i in grid.live.parse(raw(path, "BONUS.OUT"))}
    report = verify.read_json(path / "report.json")
    start = report["result"]["line_frame"]
    mark = next(i for i in race if i > start and race[i]["cars"][0]["distance"] >= report["case"]["mark"])
    objects = defaultdict(list)
    for p in group:
        if not p.rest:
            objects[p.sprite, p.row * 64 + p.local, signed_word(p.side) - 400, signed_word(p.z)].append(p)
    for hit in hits:
        frame = hit["frame"]
        car = race[frame]["cars"][0]
        match = objects[hit["sprite"], hit["object_distance"], hit["object_lateral"], hit["object_z"]]
        require(len(match) == 1, (path, frame, "ambiguous placement"))
        p = match[0]
        flags, depth = struct.unpack_from("<HH", p.descriptor)
        half = depth // 2
        x = car["lateral"] - hit["object_lateral"]
        z = ((car["height_correction"] - car["height"] - car["height_offset"]) >> 16) + p.floor - signed_word(p.z)
        box = next((b for b in p.boxes if b[0] - 41 <= x <= b[2] + 41 and b[1] <= z <= b[3] + 46), None)
        require(flags == hit["descriptor_flags"] and box and
                (box[0], box[2]) == (hit["box_left"], hit["box_right"]) and
                -half <= hit["object_distance"] - car["distance"] <= 20 + half and
                (car["distance"], car["lateral"], car["speed"]) == (hit["distance"], hit["lateral"], hit["speed"]),
                (path, frame, "collision mismatch"))
        yield dict(placement=p.key, course=p.level, kind=p.group, sprite=p.sprite, frame=frame,
                   distance=car["distance"], x=car["lateral"], speed=car["speed"], keys=race[frame]["buttons"],
                   object_distance=hit["object_distance"], object_x=hit["object_lateral"], object_z=hit["object_z"],
                   relative_x=x, relative_z=z, box_index=p.boxes.index(box), flags_before=hex(hit["flags_before"]),
                   flags_after=hex(car["flags"]), changed_bits=hex(car["flags"] ^ hit["flags_before"]),
                   contact_sound=hex(car["contact_sound"] & 65535),
                   mark_png=f"{path.parent.name}/{path.name}/mark.png" if frame == mark else "")


def read_batch(path, manifest):
    report = verify.read_json(path / "report.json")
    run = report["status"]
    require(report["valid"] and not report["mismatches"] and
            run["dosbox_exit"] == run["dos_child_exit"] == 0 and not run["illegal_access"] and
            run["road_sha256"] == manifest["experiment_sha256"], path)
    check_log(path)
    source, trace = raw(path, "OBJTEST.IN"), raw(path, "OBJTEST.OUT")
    require(report["input_sha256"] == digest(source) and report["output_sha256"] == digest(trace)
            and report["input_stride"] == len(probe.fixture()) and report["output_stride"] == probe.OUTPUT_BYTES
            and report["cases"] * report["input_stride"] == len(source)
            and report["cases"] * probe.OUTPUT_BYTES == len(trace), path)
    return report, source, trace


def write_csv(dest, records):
    with dest.open("w", newline="") as stream:
        writer = csv.DictWriter(stream, list(records[0]), lineterminator="\n")
        writer.writeheader()
        writer.writerows(records)


def check_bump(group, output, manifest):
    """Keep the focused LEVEL00 capture separate from both sixteen-course surveys."""
    folder = HERE / "bump" / "00-center"
    tracks, targets, state = inputs()
    verify.verify_binary(folder.parent, fixed_contacts=True)
    verify.read_report(folder, state, tracks["00"], targets["00"])
    require(raw(folder, "SPECIAL.OUT") == raw(HERE / "grids/00-center", "SPECIAL.OUT"), "LEVEL00 descriptors")
    live = list(observe_grid(folder, group))
    marked, = (hit for hit in live if hit["mark_png"])
    require(marked["placement"] == "LEVEL00-012-F05356" and marked["changed_bits"] == "0x80000"
            and marked["speed"] >= 0x28000, "LEVEL00 bump")
    write_csv(output / "bump.csv", live)
    report, source, trace = read_batch(HERE / "single/LEVEL00-00", manifest)
    require(report["case_id"] == marked["placement"] + "-L_edge" and report["cases"] == 1, "single case")
    for name, data in (("OBJTEST.IN", source), ("OBJTEST.OUT", trace)):
        batch = raw(HERE / "batches" / report["original_batch"], name)
        position = report["original_row"] * len(data)
        require(data == batch[position:position + len(data)], "single replay " + name)
    require(unpack(trace)["flags"] == 0x80000, "single replay flags")


def audit(grids, batches, output, repeat, second):
    groups = inventory(grids)
    require(groups == inventory(second), "inconsistent placement data on second drive")
    manifest = verify.read_json(batches / "probe-binary.json")
    require(manifest["reference_sha256"] == probe.ROAD_SHA256 and manifest["implementation"] == "le"
            and manifest["handoff_sha256"] == grid.HANDOFF and manifest["batch_size"] == BATCH
            and manifest["patch"]["hooks"][0]["before"] == "e8a67bfeff", "bad probe")
    if repeat:
        require(verify.read_json(repeat / "probe-binary.json") == manifest, "repeat used a different executable")
    reports = HERE / "repeat-reports"
    require(verify.read_json(reports / "probe-binary.json") == manifest, "archived run used a different executable")
    output.mkdir(parents=True, exist_ok=True)
    check_bump(groups["00"], output, manifest)
    hits, other_hits, summary, batch_index, examples = [], [], [], [], []
    variants, kinds, marks = Counter(), Counter(), {}
    total, outside, no_box = 0, 0, 0
    for number, group in groups.items():
        level = "LEVEL" + number
        folder = number + "-center"
        for name in ("SPECIAL.OUT", "ROUTE.IN"):
            require(raw(grids / folder, name) == raw(second / folder, name), (number, name))
        live = list(observe_grid(grids / folder, group))
        other = list(observe_grid(second / folder, group))
        hits.extend(live)
        other_hits.extend(other)
        seen = Counter(h["placement"] for h in live)
        seen_again = Counter(h["placement"] for h in other)
        for item in live:
            if item["mark_png"]:
                marks[level] = item["frame"]
        stats = defaultdict(Counter)
        for p in group:
            stats[p.group]["placements"] += 1
            stats[p.group]["no_box"] += int(not p.boxes)
            no_box += int(not p.boxes)
        for e in live:
            stats[e["kind"]]["live_samples"] += 1
        for e in other:
            stats[e["kind"]]["repeat_samples"] += 1
        count = 0
        with (output / f"{level}.csv.gz").open("wb") as file, gzip.GzipFile(
                fileobj=file, mode="wb", filename="", mtime=0) as packed, io.TextIOWrapper(packed) as stream:
            writer = None
            for idx, records in enumerate(chunks(cases(group))):
                batch = f"{level}-{idx:02}"
                report, source, trace = read_batch(batches / batch, manifest)
                require(report["cases"] == len(records), batch)
                check_log(reports / batch)
                require(verify.read_json(reports / batch / "report.json") == report, (batch, "repeat report"))
                if repeat:
                    _, other_source, other_trace = read_batch(repeat / batch, manifest)
                    require(source == other_source and trace == other_trace, "repeat differs " + batch)
                batch_index.append(dict(batch=batch, cases=len(records), input_sha256=digest(source),
                                        output_sha256=digest(trace)))
                for i, (p, label, blob, expected) in enumerate(records):
                    inpos, outpos = len(blob) * i, probe.OUTPUT_BYTES * i
                    require(source[inpos:inpos + len(blob)] == blob, (batch, i, "input"))
                    actual = unpack(trace[outpos:outpos + probe.OUTPUT_BYTES])
                    require(all(actual[k] == v for k, v in expected.items()), (batch, i, expected, actual))
                    # Distance and lateral coordinate must still be the fixture coordinates on return.
                    for field in ("distance", "lateral", "height", "speed"):
                        offset, fmt = probe.FIELDS[field]
                        require(struct.unpack_from("<" + fmt, blob, len(blob) - probe.CAR_SIZE + offset)[0]
                                == actual[field], (batch, i, field))
                    test = dict(case_id=p.key + "-" + label, kind=p.group, sprite=p.sprite, row=p.row,
                                offset=p.offset, object_distance=p.row * 64 + p.local,
                                object_x=signed_word(p.side) - 400, object_z=signed_word(p.z), boxes=len(p.boxes),
                                variant=label, fixture_distance=actual["distance"], x=actual["lateral"],
                                height=actual["height"] >> 16, speed=actual["speed"], flags=hex(actual["flags"]),
                                effect=hex(actual["effect"]), bonus=actual["bonus"], event=hex(actual["event"]),
                                object_height=actual["object_height"], object_slope=actual["object_slope"],
                                batch=batch, input_offset=inpos, output_offset=outpos,
                                expected=json.dumps(expected, separators=(",", ":")),
                                live_samples=seen[p.key], repeat_samples=seen_again[p.key],
                                dosbox_status="PASS", native_status="UNTESTED")
                    if writer is None:
                        writer = csv.DictWriter(stream, list(test), lineterminator="\n")
                        writer.writeheader()
                    writer.writerow(test)
                    if stats[p.group]["cases"] < 3:
                        examples.append(test)
                    outside += int(abs(test["x"]) > 800)
                    stats[p.group]["cases"] += 1
                    kinds[p.group] += 1
                    variants[label] += 1
                    total += 1
                    count += 1
        for kind, s in sorted(stats.items()):
            summary.append(dict(course=level, kind=kind, placements=s["placements"],
                                sprite_ids=len({p.sprite for p in group if p.group == kind}),
                                no_box=s["no_box"], cases=s["cases"], live_samples=s["live_samples"],
                                repeat_samples=s["repeat_samples"], dosbox_status="PASS",
                                native_status="UNTESTED", table=level + ".csv.gz"))
        print(level, len(group), count, len(live), flush=True)
    require({p.name for p in batches.iterdir() if p.is_dir()} == {r["batch"] for r in batch_index}, "unexpected batch")
    write_csv(output / "coverage.csv", summary)
    write_csv(output / "examples.csv", examples)
    write_csv(output / "live-contacts.csv", hits)
    write_csv(output / "repeat-contacts.csv", other_hits)
    first = {h["placement"] for h in hits}
    again = {h["placement"] for h in other_hits}
    write_csv(output / "batch-digests.csv", batch_index)
    result = dict(courses=len(groups), course_kinds=len(summary), course_sprites=sum(r["sprite_ids"] for r in summary),
                  placements=sum(len(g) for g in groups.values()), no_box=no_box, isolated_cases=total,
                  batches=len(batch_index), cases_beyond_driving_width=outside, by_kind=dict(kinds),
                  by_variant=dict(variants), live_samples=len(hits), live_placements=len({h["placement"] for h in hits}),
                  live_kinds=dict(Counter(h["kind"] for h in hits)), captured_mark_frames=marks,
                  repeat_samples=len(other_hits), repeat_placements=len(again),
                  repeat_kinds=dict(Counter(h["kind"] for h in other_hits)),
                  common_placements=len(first & again), union_placements=len(first | again),
                  first_only=sorted(first - again), repeat_only=sorted(again - first))
    grid.track.write_json(output / "summary.json", result)
    print(result)
    if repeat:
        print("All repeated DOS input and output records match byte for byte.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    parser.add_argument("--grids", default=HERE / "grids", type=Path)
    parser.add_argument("--batches", default=HERE / "batches", type=Path)
    parser.add_argument("--repeat", type=Path)
    parser.add_argument("--second-drive", type=Path, default=HERE / "repeat-grids")
    args = parser.parse_args()
    audit(args.grids, args.batches, args.output, args.repeat, args.second_drive)
