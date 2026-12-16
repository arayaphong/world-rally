"""Test actual pre-seeded timeouts and deliberately altered samples without touching the files."""
from tempfile import TemporaryDirectory
from pathlib import Path
from unittest.mock import patch
from verify_timeout import BASE, HERE, GATE, check_clock, decision, controls, lap, raw, require
from record_timeout import trials


def reject(reason, func, *args):
    try:
        func(*args)
    except ValueError as exc:
        require(reason in str(exc), exc)
        print("rejected", exc)
    else:
        raise AssertionError(reason)


def trace(folder):
    return list(lap.RACE.iter_unpack(raw(folder, "RACE.OUT")[12:]))


def altered(rows, index, column, value):
    changed = list(rows)
    row = changed[index]
    changed[index] = (*row[:column], value, *row[column+1:])
    return changed


def main():
    with TemporaryDirectory() as tmp:
        trials(HERE, Path(tmp))
        require((HERE / "diagnostics/attempts.csv").read_bytes() ==
                (Path(tmp) / "attempts.csv").read_bytes(), "attempts")
    for n in [4, 5, 6]:
        mode = f"test{n}/00"
        reject("clock discontinuity", check_clock, trace(BASE / "recorded" / mode), mode)
    folder = sorted(HERE.glob("recorded/c2-*/00"))[0]
    rows = trace(folder)
    gates = list(GATE.iter_unpack(raw(folder, "GATE.OUT")[4:]))
    idx = next(i for i, g in enumerate(gates) if g[6] == 2)
    green = next(r[0] for r in rows if r[2] <= 0)
    reject("clock discontinuity", check_clock, altered(rows, idx-1, 11, 42050), "injected")
    reject("decision", decision, rows, altered(gates, idx-1, 6, 2), "early", [])
    reject("decision", decision, rows, altered(gates, idx, 6, 0), "late", [])
    reject("rank count", decision, rows, altered(gates, idx, 1, 2), "count", [])
    reject("gate clock", decision, rows, altered(gates, idx, 4, 0), "reset", [])
    reject("input", controls, altered(rows, idx-1, 3, 1), 2, green, "throttle", [])

    def wrong_input(f, name):
        data = bytearray(raw(f, name))
        if name == "GOV.IN":
            data[16] ^= 1
        return bytes(data)

    with patch.object(lap, "raw", wrong_input):
        reject("handoff", lap.transfer, folder, "bad transfer", 0, rows, [], [])
    bad = bytearray(raw(folder, "GOV.IN"))
    pos = next(i for i, rec in enumerate(lap.CAR.iter_unpack(bad[:192])) if rec[1] & 1)
    bad[pos*24+16] = 70
    reject("wrong display", lap.verify_scores, folder, "wrong display", lap.CAR.iter_unpack(bad[:192]), [])


if __name__ == "__main__":
    main()
