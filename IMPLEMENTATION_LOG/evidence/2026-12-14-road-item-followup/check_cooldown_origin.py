#!/usr/bin/env python3
"""Report observed AI cooldowns in the two stock-wait Scotland recordings."""

from collections import Counter
import gzip
from hashlib import sha256
import json
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "2026-12-14-road-live-bonus"))
from check_live_bonus import parse

AI = HERE.parent / "2026-12-14-road-ai-items"


def inspect():
    trials = []
    for name in ("stock-wait-ai-trap", "stock-wait-ai-trap-repeat"):
        source = AI / name
        raw = gzip.decompress((source / "BONUS.OUT.gz").read_bytes())
        reference = json.loads((source / "report.json").read_text())
        digest = sha256(raw).hexdigest()
        assert digest == reference["raw_sha256"]["BONUS.OUT"]
        frames = parse(raw)
        cooldowns = Counter(car["cooldown"] for row in frames for i, car in enumerate(row["cars"])
                            if i != row["player"])
        assert not any(value > 0 for value in cooldowns)
        trials.append({"recording": name, "trace_sha256": digest, "frames": len(frames),
                       "ai_car_frame_count_by_cooldown": dict(sorted(cooldowns.items()))})
    return trials


if __name__ == "__main__":
    print(json.dumps(inspect(), indent=2))
