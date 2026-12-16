"""Rebuild the natural timeout tables offline from recorded Scotland races."""
import argparse
from pathlib import Path
import struct
from tempfile import TemporaryDirectory

from timeout_run import HERE, BASE, race
import timeout_clock as hud
import check as lap
from check import require, raw, read, write, fields

# Frame, number ranked, clock in, status in, clock out, player ranked, status out.
GATE = struct.Struct("<7i")
SHOTS = [120, 10500, 21000, 31500, 41930, 42000, 42070]
ROAD_HASH = (
    "924bd5b1539ef065735fa1f3a455db1946b127a26a68b55e5aaffaf7ba045d61",
    "87cd6a38834b1f80cdca9909b41988a3d885c29c3029cb0f4468e688e43a6d46",
    "443ab9ea86ca59fb543c5ff2bd9614c707e786a0d4da9e13ba2e3ced5c44295a",
)
COLUMNS = {
    "summary": "id course release_at_lap cycles frames green first_unpressed third_ranked "
               "timeout_frame clock_prev clock_at_timeout player_lap player_elapsed player_best "
               "ranked status end_photo rank sent_total sent_best hisort gov dosbox native",
    "decision": "id frame delta clock_sample ranked clock_in status_in clock_out player_ranked status_out "
                "distance speed lap total lap_time best rank writes",
    "clock": "id frames first_clock last_clock min_gap max_gap min_step max_step clock_at_green sample_to_gate_ticks gate_ticks",
    "input": "id first_frame last_frame mask accelerate left right use",
    "player_time": "id picture frame elapsed_ticks total_ticks lap_ticks best_ticks shown_total shown_lap shown_best matching_sample_offset",
    "pictures": "id picture point threshold sample_frame file rgb_sha256",
    "scores": "id place player ticks best expected visible dosbox",
    "crossings": " ".join(lap.EVENTS),
    "results": " ".join(lap.RESULTS),
    "transfer": " ".join(lap.TRANSFER),
}


def check_clock(rows, key):
    # The game reads the elapsed clock and the per-frame delta at different points.
    elapsed = 0
    gaps = []
    steps = []
    for i, r in enumerate(rows):
        elapsed += r[1]
        gap = r[11] - elapsed
        require(r[1] > 0 and abs(gap) <= 1, (key, i, "clock discontinuity", gap))
        gaps.append(gap)
        if i:
            steps.append(r[11] - rows[i-1][11])
            require(steps[-1] >= 0, (key, i, "clock regression"))
    return [key, len(rows), rows[0][11], rows[-1][11], min(gaps), max(gaps), min(steps), max(steps)]


def controls(rows, coast, green, key, output):
    start = 0
    release = None
    for i, row in enumerate(rows):
        lap_before = rows[i-1][15] if i else 0
        mask = row[3]
        drive = i >= green and lap_before < coast
        require(mask in ((1, 5, 9, 33, 37, 41) if drive else (0,)), (key, i, "input"))
        if i >= green and not drive and release is None:
            release = i
        if i+1 == len(rows) or rows[i+1][3] != mask:
            output.append([key, start, i, mask, *[int(bool(mask & b)) for b in (1, 4, 8, 32)]])
            start = i+1
    require(release is not None and not any(r[3] for r in rows[release:]), (key, "release"))
    return release


def decision(rows, gates, key, output):
    require(len(rows) == len(gates), (key, "gate length"))
    third = timeout = None
    for i, (frame, count, clock, before, after_clock, player, status) in enumerate(gates):
        r = rows[i]
        require(i == frame == r[0] and count == sum(fields(r, slot)[7] >= 0 for slot in range(8)),
                (key, i, "rank count"))
        require(r[11] <= clock <= after_clock <= r[11] + 1, (key, i, "gate clock"))
        require(not player and r[19] == -1 and r[21] == 0, (key, i, "player ranked"))
        require(before == r[6] == (gates[i-1][6] if i else 0), (key, i, "prior decision"))
        if count >= 3 and third is None:
            third = i
        expected = 2 if count >= 3 and clock >= 42000 else 0
        require(status == expected, (key, i, "decision", status, expected))
        if status and not before:
            require(timeout is None, (key, "second timeout"))
            timeout = i
        if i == 0 or i == len(rows)-1 or count != gates[i-1][1] or 41970 <= clock <= 42030:
            output.append([key, frame, r[1], r[11], *gates[i][1:], *fields(r, 0)[1:8], r[21]])
    require(third is not None and timeout is not None and third < timeout and
            gates[timeout-1][4] < 42000 <= gates[timeout][2] and rows[-1][6] == 2, (key, "threshold"))
    return third, timeout


def validate(folder, tables):
    key = folder.parent.name
    coast = int(key[1])
    report = lap.load_run(folder)
    patch = read(folder.parent / "patch.json")
    require(coast in range(3) and key == f"c{coast}-{report['cycles']}" and
            report["prepared"] == report["wait"] == report["lane"] == 0 and
            report["option"] == 1, (key, "setup"))
    require(patch["ROAD.EXE"]["experiment"] == ROAD_HASH[coast], (key, "probe"))
    reference = read(BASE / "recorded/frames/patch.json")
    for exe in race.HASHES.keys() - {"ROAD.EXE"}:
        require(patch[exe] == reference[exe], (key, exe))
    require(raw(folder, "STATE.BIN") == raw(BASE / "recorded/frames/00", "STATE.BIN"), (key, "grid"))
    trace = raw(folder, "RACE.OUT")
    base, end, count = struct.unpack_from("<3I", trace)
    rows = list(lap.RACE.iter_unpack(trace[12:]))
    data = raw(folder, "GATE.OUT")
    gates = list(GATE.iter_unpack(data[4:]))
    require(count == len(rows) == int.from_bytes(data[:4], "little") and
            0 < end < count and rows[0][2] == 210, (key, "samples"))
    green = next(r[0] for r in rows if r[2] <= 0)
    tables["clock"].append(check_clock(rows, key) + [rows[green][11],
                            sum(g[2]-r[11] for g, r in zip(gates, rows)),
                            sum(g[4]-g[2] for g in gates)])
    release = controls(rows, coast, green, key, tables["input"])
    crosses = lap.motion(rows, 18944, 4, 0, green, key, tables["crossings"], crossings_expected=coast)
    third, edge = decision(rows, gates, key, tables["decision"])
    require(green <= release < edge < end and rows[edge][15] == coast, (key, "timeline"))
    human = lap.transfer(folder, key, base, rows, tables["results"], tables["transfer"])
    require(human[:2] == ("DNF", 0), (key, "timeout result"))
    require(human[2] == rows[edge][18] and (human[2] > 0) == (coast == 2),
            (key, "preserved best lap"))
    lap.verify_scores(folder, key, lap.CAR.iter_unpack(raw(folder, "GOV.IN")[:192]), tables["scores"])
    visible = next(r[6] for r in tables["scores"][-8:] if r[2])
    require(visible == "NOT RANKED", (key, "scoreboard"))
    r = rows[edge]
    tables["summary"].append([key, "00", coast, report["cycles"], count, green, release, third,
                              edge, gates[edge-1][2], gates[edge][2], r[15], r[16], r[18], gates[edge][1],
                              gates[edge][6], end, *human, visible, "PASS", "UNTESTED"])
    photos = {"lap0": ("grid", "", 0), "end": ("ROAD end", "", end), "gov": ("GOV flip", "", 80)}
    for n, frame in crosses.items():
        photos[f"lap{n}"] = ("crossing", "", frame)
    digits = hud.reference()
    for n, threshold in enumerate(SHOTS):
        frame = next(x[0] for x in rows if x[11] >= threshold)
        photos[f"clk{n}"] = ("first sample at threshold", threshold, frame)
        if n:
            shown = hud.read_clocks(raw(folder, f"CLK{n}.VGA"), digits)
            sample = rows[frame]
            matches = [offset for offset in (-2, -1, 0)
                       if [hud.display(v) for v in rows[frame+offset][16:19]] == shown]
            require(matches, (key, n, "player clocks", shown))
            tables["player_time"].append([key, f"clk{n}", frame, sample[11], *sample[16:19], *shown,
                                          matches[0] if len(matches) == 1 else "ambiguous"])
    require(photos.keys() == report["frames"].keys(), (key, "frames"))
    for name, point in photos.items():
        meta = report["frames"][name]
        tables["pictures"].append([key, name, *point, meta["file"], meta["rgb_sha256"]])
    print(key, "PASS", count, "frames", rows[edge-1][11], "->", r[11], "ranked", gates[edge][1], visible)
    return coast


def verify(root, out, compare=False):
    require(__debug__, "run without -O")
    tables = {k: [] for k in COLUMNS}
    seen = {validate(f.parent, tables) for f in sorted(root.glob("recorded/*/00/report.json"))}
    require(seen == {0, 1, 2}, ("missing cases", {0, 1, 2} - seen))
    out.mkdir(parents=True, exist_ok=True)
    for name, header in COLUMNS.items():
        write(out, name, header.split(), tables[name])
        if compare:
            require((out / (name + ".csv")).read_bytes() ==
                    (root / "catalog" / (name + ".csv")).read_bytes(), name)
    print("PASS", len(tables["summary"]), "runs,", sum(r[4] for r in tables["summary"]),
          "frames,", len(tables["pictures"]), "images,", len(tables["scores"]), "GOV rows")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", type=Path)
    a = parser.parse_args()
    if a.write:
        verify(a.write, a.write / "catalog")
    else:
        with TemporaryDirectory() as tmp:
            verify(HERE, Path(tmp), True)
