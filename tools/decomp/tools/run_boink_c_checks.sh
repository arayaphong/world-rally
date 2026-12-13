#!/usr/bin/env bash
# Prepare an isolated game, build BOINK from C and compare its DOS and runner results.
set -euo pipefail

if [ "$#" -ne 3 ]; then
    echo "Usage: $0 SOURCE_ZIP DOSBOX NEW_OUTPUT_DIRECTORY" >&2
    exit 2
fi

root="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../../.." && pwd)"
source_zip="$(realpath -- "$1")"
dosbox="$(realpath -- "$2")"
work="$(realpath -m -- "$3")"
mkdir -- "$work"
mkdir -- "$work/inbox"
cp -- "$root/tools/prepare-world-rally/prepare-world-rally.pyz" "$work/inbox/"
ln -s -- "$source_zip" "$work/inbox/World_Rally_Fever_-_Born_on_the_Road_1996.zip"
python3 "$work/inbox/prepare-world-rally.pyz" --output "$work/game"

tools="$root/tools/decomp/tools"
python3 -B "$tools/build_boink_c.py" "$work/game/WorldRal/SETUP/SETUP.EXE" "$work/BOINK.EXE"
"$root/scripts/build_runner.sh" "$work/rally"
result=0
python3 -B "$tools/check_boink_c_dosbox.py" "$work/game" "$dosbox" "$work/dosbox-check" \
    --rebuilt "$work/BOINK.EXE" || result=1
PYTHONPATH="$root/scripts${PYTHONPATH:+:$PYTHONPATH}" python3 -B "$tools/check_boink_game.py" \
    "$work/game" "$work/rally" "$work/BOINK.EXE" "$work/game-check" --rebuilt --alsa-test || result=1
exit "$result"
