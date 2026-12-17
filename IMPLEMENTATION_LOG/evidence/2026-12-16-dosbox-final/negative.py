"""Invalid in-memory rows must be rejected before snapshot comparison."""
from unittest.mock import patch

import audit


def reject(item, table, column, bad, test, expected):
    original = audit.catalog

    def changed(i, name, *args):
        rows = original(i, name, *args)
        if (i, name) == (item, table):
            rows[0][column] = bad
        return rows

    with patch.object(audit, "catalog", changed):
        try:
            test()
        except ValueError as error:
            if expected not in str(error):
                raise
            print("Rejected", item, table, column, error)
            return
    raise AssertionError((item, table, column))


if __name__ == "__main__":
    reject(18, "transfer", "road_sha256", "0"*64, lambda: audit.menus(audit.baseline()[1]), "amateur-24000")
    reject(19, "summary", "clock_at_timeout", "41999", audit.timeout, "c0-23000")
    reject(20, "events", "run", "missing", audit.visual_audio, "HUD split")
    reject(21, "runs", "frames", "0", audit.visual_audio, "audio")
    reject(23, "capacity", "terminators", "-", audit.ai, "s0-n252-cd0")
