"""The verifier must reject mismatched routes, saves, laps and visible results."""
from unittest.mock import patch
from check_cups import HERE, CUPS, COLUMNS, check_run, reference, menu, raw, events, require, read, CFG


def rejects(why, func, *args):
    try:
        func(*args)
    except ValueError as exc:
        require(why in str(exc), exc)
        print("rejected", why)
    else:
        raise AssertionError(why)


for cup, name in CUPS.items():
    f = next(p.parent for p in sorted((HERE / "recorded").glob("*/report.json"))
             if p.parent.name.rsplit("-", 1)[0] == name)
    target = reference(cup)
    chain = events(raw(f, "HANDOFF.BIN"))
    # A consistent but incorrect selector across INTRO2, BOINK and ROAD.
    altered = list(chain)
    for i in range(3, 7):
        block = bytearray(chain[i][-1])
        block[200] ^= 1
        altered[i] = (*chain[i][:-1], bytes(block))
    rejects("selection", menu.validate_chain, f, altered, [], target)
    altered = list(chain)
    altered[6] = (*chain[6][:-1], bytes(219))
    rejects("changed between children", menu.validate_chain, f, altered, [], target)
    runtime = read(f / "report.json")["runtime"]
    runtime["assets"] = [a for a in runtime["assets"] if not a[0].endswith(".MAP")]
    rejects("asset order", menu.validate_runtime, f, runtime, [], target)
    report = read(f / "report.json")
    report["runtime"]["files"][CFG] = "0" * 64
    with patch("check_cups.read", return_value=report):
        rejects("wrong save", check_run, f, {k: [] for k in COLUMNS})
    rows = list(menu.lap.RACE.iter_unpack(raw(f, "RACE.OUT")[12:]))
    i = next(row[0] for row in rows if row[15] == target.laps)
    rows[i] = (*rows[i][:15], 1, *rows[i][16:])
    rejects("wrap", menu.lap.motion, rows, target.length, target.laps, 0, 0, name, [])
    bad = bytearray(raw(f, "GOV.IN"))
    bad[16:20] = (1).to_bytes(4, "little")
    rejects("wrong score", menu.verify_scores, f, "wrong score", menu.lap.CAR.iter_unpack(bad[:192]), [])
