#!/usr/bin/env bash
set -euo pipefail

if (( $# != 2 )); then
    echo "Usage from the repository root: $0 OUTPUT_DIR DOSBOX" >&2
    exit 2
fi

output=$1
dosbox=$2
reference=WorldRal/HISCORE/HISCORE.EXE
candidate="$output/bin/HISCORE.EXE"
tools=tools/decomp/tools

python3 -B "$tools/build_hiscore.py" "$reference" "$output/bin"
python3 -B "$tools/build_hiscore.py" "$reference" "$output/repeat"
cmp "$candidate" "$output/repeat/HISCORE.EXE"
python3 -B "$tools/audit_hiscore_coverage.py" "$reference" "$candidate" "$output/bin/patch.json" "$output/coverage" --require-closed
python3 -B "$tools/check_hiscore_runtime_dosbox.py" . "$dosbox" "$candidate" "$output/runtime"
for check in menu-release varied lifecycle missing keyboard assets retrace timer; do
    python3 -B "$tools/check_hiscore_dosbox.py" . "$dosbox" "$candidate" "$output" --case "$check"
done
python3 -B "$tools/check_hiscore_dosbox.py" . "$dosbox" "$candidate" "$output/malformed" --malformed
python3 -B "$tools/check_hiscore_dosbox.py" . "$dosbox" "$candidate" "$output/asset-errors" --asset-errors
python3 -B "$tools/check_hiscore_dosbox.py" . "$dosbox" "$candidate" "$output/irq0-faults" --irq0-faults
python3 -B "$tools/check_hiscore_dosbox_audio.py" . "$dosbox" "$candidate" "$output/audio"
