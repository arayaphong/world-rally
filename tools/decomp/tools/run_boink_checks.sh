#!/usr/bin/env bash
# Rebuild BOINK and compare both Scotland runs from a fresh prepared game.
set -euo pipefail

if [ "$#" -ne 2 ]; then
    echo "Usage: $0 SOURCE_ZIP NEW_OUTPUT_DIRECTORY" >&2
    exit 2
fi

root="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../../.." && pwd)"
source_zip="$(realpath -- "$1")"
work="$(realpath -m -- "$2")"
tools="$root/tools/decomp/tools"
mkdir -- "$work"
mkdir -- "$work/inbox"
cp -- "$root/tools/prepare-world-rally/prepare-world-rally.pyz" "$work/inbox/"
ln -s -- "$source_zip" "$work/inbox/World_Rally_Fever_-_Born_on_the_Road_1996.zip"
python3 "$work/inbox/prepare-world-rally.pyz" --output "$work/game"

python3 "$tools/build_boink.py" "$work/game/WorldRal/GO/BOINK.EXE" "$work/BOINK.EXE"
"$root/scripts/build_runner.sh" "$work/rally"
PYTHONPATH="$root/scripts${PYTHONPATH:+:$PYTHONPATH}" python3 "$tools/check_boink_game.py" \
    "$work/game" "$work/rally" "$work/BOINK.EXE" "$work/game-check" --alsa-test
