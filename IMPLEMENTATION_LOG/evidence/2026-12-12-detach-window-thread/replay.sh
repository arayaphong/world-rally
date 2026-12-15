#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 2 ]]; then
    echo "Usage: bash replay.sh prepared-candidate-root new-output-directory" >&2
    exit 2
fi

evidence=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
repo=$(cd -- "$evidence/../../.." && pwd)
candidate=$(realpath -- "$1")
output=$(realpath -m -- "$2")
python=${WRF_TEST_PYTHON:-python3}

if [[ ! -f "$candidate/WorldRal/RALLY.EXE" || ! -f "$candidate/WorldRal/ROAD.EXE" ||
      ! -d "$candidate/wrf" ]]; then
    echo "Expected WorldRal/RALLY.EXE, WorldRal/ROAD.EXE, and wrf/ in the candidate root." >&2
    exit 2
fi
if [[ -z ${DISPLAY:-} ]]; then
    echo "Set DISPLAY to the X11/XWayland session that will show the test window." >&2
    exit 2
fi
command -v xprop >/dev/null
command -v parec >/dev/null
"$python" -B -c 'import numpy'

mkdir -- "$output"
game="$output/game"
runner="$output/rally"
drive="$output/scotland"
mkdir -- "$game"
cp -aL --reflink=auto -- "$candidate/WorldRal" "$candidate/wrf" "$game/"
chmod -R u+w -- "$game/WorldRal"
bash "$repo/scripts/build_runner.sh" "$runner"
sha256sum "$runner" "$game/WorldRal/RALLY.EXE" "$game/WorldRal/ROAD.EXE" > "$output/inputs.sha256"

# verify_drive checks the menu route, guest controls, PCM, and device audio.
# Report the phase FPS goal separately from this functional regression check.
verify="$evidence/../2026-12-12-road-driving-speed/verify_drive.py"
if "$python" -B "$verify" "$runner" "$game" "$drive" > "$output/verify-drive.log" 2>&1; then
    cat -- "$output/verify-drive.log"
else
    status=$?
    cat -- "$output/verify-drive.log" >&2
    exit "$status"
fi

"$python" -B - "$drive" <<'PY' | tee "$output/window-check.log"
import json
from pathlib import Path
import struct
import sys

drive = Path(sys.argv[1])
trace = (drive / "game.trace").read_text()
if "x11_window_closed=1" not in trace.splitlines():
    raise SystemExit("Runner did not acknowledge the X11 window close")

for name in ("accelerating.png", "driving.png"):
    with (drive / name).open("rb") as image:
        header = image.read(24)
    if (len(header) != 24 or header[:8] != b"\x89PNG\r\n\x1a\n"
            or header[12:16] != b"IHDR" or struct.unpack(">II", header[16:24]) != (320, 200)):
        raise SystemExit(f"Expected a 320x200 X11 capture in {name}")

report = json.loads((drive / "drive-report.json").read_text())
fps = report["presents_per_second"]
goal = "met the target" if fps >= 30 else "was below the target"
print("Scotland controls, audio, X11 close, and 320x200 captures passed.")
print(f"The result of {fps:.2f} FPS {goal} of 30 FPS.")
print(f"Guest time {report['guest_seconds']:.3f} s over {report['wall_seconds']:.3f} s on host.")
PY
