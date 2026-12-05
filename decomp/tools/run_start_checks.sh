#!/usr/bin/env bash
# Rebuild and compare START against a freshly prepared reference on X11 and DOSBox.
set -euo pipefail

if [ "$#" -ne 3 ]; then
    echo "Usage: $0 SOURCE_ZIP DOSBOX NEW_OUTPUT_DIRECTORY" >&2
    exit 2
fi

root="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
source_zip="$(realpath -- "$1")"
dosbox="$(realpath -- "$2")"
work="$(realpath -m -- "$3")"
tools="$root/decomp/tools"
mkdir -- "$work"
mkdir -- "$work/inbox"
cp -- "$root/prepare-world-rally.pyz" "$work/inbox/"
ln -s -- "$source_zip" "$work/inbox/World_Rally_Fever_-_Born_on_the_Road_1996.zip"
python3 "$work/inbox/prepare-world-rally.pyz" --output "$work/game"

python3 "$tools/build_start.py" "$work/game/WorldRal/START/START.EXE" "$work/START.EXE"
"$root/scripts/build_runner.sh" "$work/wrf-runner"
export PYTHONPATH="$root/scripts${PYTHONPATH:+:$PYTHONPATH}"
python3 "$tools/check_start_game.py" "$work/game" "$work/wrf-runner" "$work/START.EXE" "$work/game-check"
python3 "$tools/check_start_dosbox.py" "$work/game" "$work/START.EXE" "$dosbox" "$work/dosbox.json"
