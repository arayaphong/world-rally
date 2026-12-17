#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 4 ]; then
    printf 'Usage: bash %s PREPARED_WAV_GAME DOSBOX SCOTLAND_HANDOFF_JSON NEW_OUTPUT\n' "$0" >&2
    exit 2
fi

here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/../../.." && pwd)
game=$1
dosbox=$2
handoff=$3
output=$4

mkdir "$output"
for suite in object_contact impact moving car_contact track_tables; do
    python3 -B "$repo/tools/decomp/tools/check_road_${suite}_dosbox.py" \
        "$game" "$dosbox" "$handoff" "$output/$suite" --implementation le
done
python3 -B "$here/probe_object_edges.py" "$game" "$dosbox" "$handoff" "$output/edges"
python3 -B "$here/probe_course_contacts.py" "$game" "$dosbox" "$handoff" "$output/real"
python3 -B "$here/probe_spawned_contacts.py" "$game" "$dosbox" "$handoff" "$output/spawned"
python3 -B "$here/probe_contact_rule_boundaries.py" "$game" "$dosbox" "$handoff" "$output/rules"
cmp "$output/spawned/spawn/powerup-report.json" "$here/spawned-chain-init-report.json"
cmp "$output/spawned/advance/moving-report.json" "$here/spawned-chain-advance-report.json"
cmp "$output/spawned/input-provenance.json" "$here/spawned-chain-provenance.json"
python3 -B "$here/export_object_case_tables.py" "$output/tables" --rerun "$output" > "$output/recheck.json"
