"""Offline audit of the 16 December DOSBox reference set. No game runs."""
import argparse
import csv
import gzip
import hashlib
import io
import json
from collections import Counter, defaultdict
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
SOURCES = {}
COURSES = [f"{cup}{track}" for cup in range(4) for track in range(4)]


def check(ok, label):
    if not ok:
        raise ValueError(label)


def read(path):
    data = path.read_bytes()
    SOURCES[path.relative_to(ROOT).as_posix()] = hashlib.sha256(data).hexdigest()
    return data


def table(suite, name, size=None, status=None):
    folder = ROOT / ("2026-12-" + suite)
    if not suite.startswith("14-") and suite != "15-road-grid-closure":
        folder /= "catalog"
    path = folder / (name + ".csv")
    rows = list(csv.DictReader(io.StringIO(read(path).decode())))
    check(rows and (size is None or len(rows) == size), f"{path}: {len(rows)} rows")
    if status:
        check(all(r[status] == "PASS" for r in rows), f"{path}: {status}")
    return rows


def total(rows, key):
    return sum(int(r[key]) for r in rows)


def stages():
    # Dispatch slots in RALLY.EXE, file offset 0x06f3. Only count EXEC, never return.
    programs = ("ROAD START/START SETUP/SETUP GO/INTRO2 GO/BOINK BIGI/BIGI GO/GOV "
                "CREDITS/CREDITS LOGO/SPLIT LOGO/FADE LOGO/FADE HISCORE/HISORT "
                "HISCORE/HISCORE ROLLING TRACKER/SCINIT TRACKER/SCUNINIT").split()
    seen = defaultdict(list)
    suites = ("15-menu-to-finish 15-gov-post-race 16-cup-restart 16-credits 16-rolling "
              "16-bigi-intro 16-logo-intro 16-setup-restart 16-quit-dos 16-attract-cycle")
    for suite in suites.split():
        entries = table(suite, "route" if suite.startswith("15-") else "events")
        for r in entries:
            op = next(r[k] for k in ("op", "event", "operation", "kind") if k in r)
            if op not in ("exec", "0"):
                continue
            exe = next(r[k] for k in ("exe", "child", "program", "path") if k in r)
            stage = int(r["stage"])
            check(exe == programs[stage] + ".EXE", (suite, stage, exe))
            if suite not in seen[stage]:
                seen[stage].append(suite)
    check(set(seen) == set(range(14)) - {9}, seen)
    return [["stage", "program", "exec_in_selected_logs", "suites"]] + [
        [i, program + ".EXE", "YES" if i in seen else "NO", " ".join(seen[i])]
        for i, program in enumerate(programs)]


def courses():
    def group(name, file, size, flag="dosbox"):
        groups = defaultdict(list)
        for r in table("15-road-" + name, file, size, flag):
            groups[r["course"].removeprefix("LEVEL").split("-")[0]].append(r)
        check(sorted(groups) == COURSES, name)
        return groups

    grid = table("15-road-grid-closure", "combined-reachability", 56, "status")
    check(len({r["id"] for r in grid}) == 56, "duplicate grid target")
    terrain = Counter(r["course"] for r in grid)
    check(len(terrain) == 14 and set(terrain) <= set(COURSES), terrain)
    for r in grid:
        report = json.loads(read(ROOT / r["evidence_dir"] / r["report"]))
        check(report["valid"] and report["case"]["course"] == r["course"] and
              report["result"]["targets"][r["id"]] == json.loads(r["observed"]), r["id"])

    coverage = group("contact-matrix", "coverage", 71, "dosbox_status")
    pairs = group("pair-order", "courses", 16, "dosbox_status")
    cross = group("cross-row", "courses", 16, "dosbox_status")
    moving = group("moving-rivals", "courses", 16, None)
    ai = group("ai-coverage", "matrix", 1712)
    replays = group("ai-coverage", "replays", 17)
    pause = group("pause-resume-quit", "cases", 50)
    laps = group("lap-finish", "summary", 48)
    handoffs = table("15-road-lap-finish", "handoffs", 48, "dosbox")
    check({r["id"] for r in handoffs} == {r["id"] for rows in laps.values() for r in rows}
          and all((r["block_size"], r["stages"], r["changed_bytes"], r["gov_entry"])
                  == ("219", "0>11>6", "0xCB", "PASS") for r in handoffs), "handoffs")
    menu = Counter(r["course"] for r in table("15-menu-to-finish", "summary", 3, "dosbox"))
    check(menu == {"00": 3}, menu)
    result = [["course", "terrain_targets", "placements", "contact_cases", "same_row_pairs",
               "cross_row_pairs", "moving_starts", "ai_cases", "ai_replays", "replay_frames",
               "pause_cases", "grid_finishes", "prepared_finishes", "menu_to_gov"]]
    for c in COURSES:
        level = "LEVEL" + c
        path = ROOT / "2026-12-15-road-contact-matrix/catalog" / (level + ".csv.gz")
        ids, placements = set(), set()
        for r in csv.DictReader(io.StringIO(gzip.decompress(read(path)).decode())):
            key = r["case_id"]
            check(key.startswith(level + "-") and key not in ids and r["dosbox_status"] == "PASS", key)
            ids.add(key)
            placements.add(tuple(key.split("-")[:3]))
        check((len(placements), len(ids)) == (total(coverage[c], "placements"),
              total(coverage[c], "cases")), (level, len(placements), len(ids)))
        check({"continue", "lose"} <= {r["case"] for r in pause[c]}, level)
        full = [r for r in laps[c] if r["prepared"] == "0"]
        check(full and all(r["status"] == "1" for r in full), level)
        result.append([level, terrain[c], len(placements), len(ids), total(pairs[c], "pairs"),
                       total(cross[c], "pairs"), total(moving[c], "placements"), len(ai[c]),
                       len(replays[c]), total(replays[c], "frames"), len(pause[c]), len(full),
                       len(laps[c]) - len(full), menu[c]])
    totals = list(map(sum, zip(*(row[1:] for row in result[1:]))))
    check(totals == [56, 55269, 171955, 79780, 23622, 447, 1712, 17, 44925, 50, 25, 23, 3], totals)
    return result + [["TOTAL", *totals]]


def other_evidence():
    table("14-road-control-cases", "case-catalog", 1055, "status")
    table("14-road-object-cases", "case-catalog", 177, "dos_status")
    table("14-road-terrain", "crest-coverage", 23)
    table("14-road-shoulder-ramps", "ramp-coverage", 22, "status")
    live = {r["placement"] for run in ("live", "repeat")
            for r in table("15-road-contact-matrix", run + "-contacts")}
    check(len(live) == 103, "live contact sample")
    life = table("15-road-moving-life", "cases", 17, "dosbox_status")
    check(Counter(r["endpoint"] for r in life) == {"removed": 12, "rest": 5}, "trajectories")
    hits = table("15-road-same-frame", "impacts", 10, "dosbox_status")
    drivers = defaultdict(set)
    for r in hits:
        drivers[r["trial"], r["frame"], r["object_address"]].add(r["driver"])
    check(len(drivers) == 5 and all(len(d) == 2 for d in drivers.values()), "shared impacts")
    contacts = table("15-road-player-shared", "contacts", 4, "dosbox_status")
    check({r["driver"] for r in contacts if r["trial"] == "13-b318-6" and
           r["frame"] == "324" and r["moving"] == "LEVEL13-075-M00032"} == {"0", "6"}, "LEVEL13")
    table("15-road-bonus-overlap", "reference", 3)
    table("15-road-repeat-bonus", "isolated", 216)
    table("15-road-use-refill", "items", 5)
    gov = table("15-gov-post-race", "summary", 35, "dosbox")
    check(sum(r["input_kind"].startswith("series-") for r in gov) == 4, "cup series")
    cups = table("16-cup-restart", "matrix", 16)
    check({int(r["mask"], 16) for r in cups} == set(range(16)) and
          all(r[k] in {"OPEN", "LOCKED", "WINNER"} for r in cups
              for k in ("rookie", "amateur", "pro_am", "pro")), "cup matrix")
    table("16-cup-restart", "boots", 84, "dosbox")
    credits = table("16-credits", "summary", 37)
    check(Counter(r["outcome"] for r in credits) ==
          {"menu": 26, "trace-limit": 9, "timeout-52s": 2}, "credits outcomes")
    for suite in ("16-bigi-intro", "16-logo-intro", "16-rolling"):
        table(suite, "summary", 28)
    check(all(r["returned_to_menu"] == "yes" for r in table("16-rolling", "routes", 31)), "demos")
    setup = table("16-setup-restart", "summary", 26)
    check(all(r["after_sha256"] == r["restart_sha256"] for r in setup), "setup restart")
    quit_cases = table("16-quit-dos", "summary", 26)
    check(total(quit_cases, "runs") == 28 and all(r["errorlevel"] == "0" for r in quit_cases), "exit")
    table("16-quit-dos", "repeat", 28)
    table("16-attract-cycle", "repeat", 6)
    check(all(r["child_status"] == "32" for r in table("16-attract-cycle", "warnings", 5)), "warnings")
    table("16-rolling-status32", "summary", 34)
    table("16-rolling-reads", "runs", 23)
    table("16-road-mixer", "races", 15)
    table("16-level32-mixer", "runs", 12)
    match = table("16-level32-mixer", "match", 325)
    check(all((r["old_address"], r["old_ip"]) == (r["new_address"], r["new_ip"])
              for r in match), "LEVEL32 diagnostic replay")
    for frame in ("end", "gov"):
        image = read(ROOT / f"2026-12-15-menu-to-finish/recorded/c26500/{frame}.png")
        check(image[16:24] == bytes.fromhex("00000140000000c8"), frame)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, help="write a new snapshot instead of comparing")
    out = parser.parse_args().out
    reports = {"stages.csv": stages(), "courses.csv": courses()}
    other_evidence()
    reports["sources.csv"] = [["path", "sha256"], *sorted(SOURCES.items())]
    if out:
        out.mkdir(parents=True, exist_ok=True)
    for name, rows in reports.items():
        buf = io.StringIO()
        csv.writer(buf, lineterminator="\n").writerows(rows)
        data = buf.getvalue().encode()
        if out:
            (out / name).write_bytes(data)
        else:
            check((HERE / name).read_bytes() == data, f"snapshot mismatch: {name}")
    print(f"{'WROTE' if out else 'PASS'} {len(SOURCES)} sources, 16 courses, 13 observed RALLY stages")


if __name__ == "__main__":
    main()
