#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 3 ]]; then
    printf 'Usage: %s PREPARE_PYZ SOURCE_ZIP NEW_EVIDENCE_DIR\n' "$0" >&2
    exit 2
fi

tools_dir="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
bundle="$(realpath -e -- "$1")"
source_zip="$(realpath -e -- "$2")"
output="$(realpath -m -- "$3")"
mkdir -- "$output"

work="$(mktemp -d -t wrf-decomp-reference.XXXXXX)"
trap 'rm -rf -- "$work"' EXIT
mkdir "$work/inbox"
cp -- "$bundle" "$work/inbox/prepare-world-rally.pyz"
ln -s -- "$source_zip" "$work/inbox/World_Rally_Fever_-_Born_on_the_Road_1996.zip"

python3 "$work/inbox/prepare-world-rally.pyz" --output "$work/game" | tee "$output/prepare.log"
python3 "$tools_dir/capture_reference.py" "$work/game" "$output/race" | tee "$output/capture.log"
python3 "$tools_dir/inventory.py" "$work/game" "$bundle" "$output/race/boot-to-scotland.trace" \
    "$output/inventory.json"
