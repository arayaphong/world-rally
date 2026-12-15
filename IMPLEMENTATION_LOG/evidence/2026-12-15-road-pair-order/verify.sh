#!/usr/bin/env bash
# From an existing checkout, check the recorded DOS results without running either game.
set -euo pipefail
p="$(cd "$(dirname "$0")" && pwd)"
out="${1:?supply an empty verification directory}"
mkdir -p "$out"
python3 -B "$p/geometry.py" > "$out/geometry.log"
diff -u "$p/diagnostics/geometry.log" "$out/geometry.log"
python3 -B "$p/verify_pairs.py" "$out/catalog"
diff -rq "$p/catalog" "$out/catalog"
python3 -B "$p/live_replay.py" "$out"
diff -u "$p/drives.csv" "$out/drives.csv"
python3 -B "$p/surface.py" "$out"
diff -u "$p/surface.csv" "$out/surface.csv"
echo 'Verified DOS contact pairs, grid captures, replays and surface controls.'
