#!/usr/bin/env bash
# Rebuild INTRO2 and compare the reference and patched EXE from a fresh prepared game on X11.
set -euo pipefail

if [ "$#" -ne 2 ]; then
    echo "Usage: $0 SOURCE_ZIP NEW_OUTPUT_DIRECTORY" >&2
    exit 2
fi

root="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
source_zip="$(realpath -- "$1")"
work="$(realpath -m -- "$2")"
tools="$root/decomp/tools"
mkdir -- "$work"
mkdir -- "$work/inbox"
cp -- "$root/prepare-world-rally.pyz" "$work/inbox/"
ln -s -- "$source_zip" "$work/inbox/World_Rally_Fever_-_Born_on_the_Road_1996.zip"
python3 "$work/inbox/prepare-world-rally.pyz" --output "$work/game"

python3 "$tools/build_intro2.py" "$work/game/WorldRal/GO/INTRO2.EXE" "$work/INTRO2.EXE"
"$root/scripts/build_runner.sh" "$work/wrf-runner"
PYTHONPATH="$root/scripts${PYTHONPATH:+:$PYTHONPATH}" python3 "$tools/check_intro2_game.py" \
    "$work/game" "$work/wrf-runner" "$work/INTRO2.EXE" "$work/game-check"
