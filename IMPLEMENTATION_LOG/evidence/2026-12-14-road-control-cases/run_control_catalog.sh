#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 4 ]]; then
    printf 'Usage: %s GAME DOSBOX HANDOFF OUTPUT\n' "$0" >&2
    exit 2
fi

game=$1
dosbox=$2
handoff=$3
out=$4
evidence=$(cd -- "$(dirname -- "$0")" && pwd)
mkdir -p -- "$out"
export SDL_VIDEODRIVER=offscreen SDL_AUDIODRIVER=dummy

bash "$evidence/run_reference.sh" "$game" "$dosbox" "$handoff" "$out/reference"
python3 -B "$evidence/check_key_truth_table.py" "$game" "$dosbox" "$handoff" "$out/key-truth"
python3 -B "$evidence/check_control_input.py" "$game" "$dosbox" "$handoff" "$out/wait"
python3 -B "$evidence/check_control_input.py" "$game" "$dosbox" "$handoff" "$out/early" --early-throttle
python3 -B "$evidence/check_loaded_surfaces.py" "$game" "$dosbox" "$handoff" "$out/loaded-surfaces"
python3 -B "$evidence/archive_control_evidence.py" "$out/reference" "$out/key-truth" "$out/wait" "$out/early" \
    "$out/loaded-surfaces" "$out/evidence"
python3 -B "$evidence/export_control_cases.py" --evidence "$out/evidence" --output "$out/evidence" \
    --compare-to "$evidence/case-catalog.csv"
