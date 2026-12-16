"""Check that the archive separates rejected attempts from complete menu-to-GOV runs."""
import csv
import gzip
import json
from check_cups import HERE, CUPS, CFG, profile, digest, events, require, read, reference, raw


def verify_trials(root):
    diag = root / "diagnostics"
    details = json.loads(gzip.decompress((diag / "details.json.gz").read_bytes()))
    with (diag / "attempts.csv").open() as f:
        rows = list(csv.DictReader(f))
    require(len(rows) == len(details) and {r["id"] for r in rows} == set(details), "attempt list")
    accepted = {p.parent.name for p in (root / "recorded").glob("*/report.json")}
    require(accepted == {r["id"] for r in rows if r["accepted"] == "1"}, "accepted runs")
    reasons = {}
    for r in rows:
        key = r["id"]
        trial = details[key]
        runtime = trial["runtime"]
        name, cycles = key.rsplit("-", 1)
        cup = next(i for i in CUPS if CUPS[i] == name)
        require(runtime["cycles"] == int(cycles) and runtime["files"][CFG] == digest(profile(cup)), key)
        data = bytes.fromhex(trial["selected_hex"]["HANDOFF.BIN"])
        chain = events(data)
        require(len(chain) == int(r["events"]) and digest(data) == trial["files"]["HANDOFF.BIN"], key)
        require(chain[-1][4] == r["last_exe"] and digest(trial["log"].encode()) ==
                trial["files"]["dosbox.log"], key)
        warnings = sum(trial["log"].count("Illegal " + op) for op in ("read", "write"))
        require(int(r["access_errors"]) == warnings, key)
        if key in accepted:
            folder = root / "recorded" / key
            require(not warnings and len(chain) == 12 and data == raw(folder, "HANDOFF.BIN"), key)
            require(runtime == read(folder / "report.json")["runtime"] and
                    trial["patch"] == read(folder / "patch.json"), key)
            reason = "accepted"
        elif warnings:
            reason = "warning in " + chain[-1][4]
        elif len(chain) != 12:
            reason = "incomplete dispatch"
        elif "DRIVER.VGA" not in trial["files"]:
            reason = "missing driver frame"
        else:
            reason = "other exclusion"
        reasons[reason] = reasons.get(reason, 0) + 1
    print("PASS", len(details), "attempts", reasons)


if __name__ == "__main__":
    verify_trials(HERE)
