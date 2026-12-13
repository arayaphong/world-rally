#!/usr/bin/env bash
# Compare the original and patched SETUP from a freshly prepared game.
set -euo pipefail

if [ "$#" -ne 3 ]; then
    echo "Usage: $0 SOURCE_ZIP DOSBOX NEW_OUTPUT_DIRECTORY" >&2
    exit 2
fi

root="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../../.." && pwd)"
source_zip="$(realpath -- "$1")"
dosbox="$(realpath -- "$2")"
work="$(realpath -m -- "$3")"
tools="$root/tools/decomp/tools"
bundle="$root/tools/prepare-world-rally/prepare-world-rally.pyz"
mkdir -- "$work"
mkdir -- "$work/inbox"
cp -- "$bundle" "$work/inbox/"
ln -s -- "$source_zip" "$work/inbox/World_Rally_Fever_-_Born_on_the_Road_1996.zip"
python3 "$work/inbox/prepare-world-rally.pyz" --output "$work/game"
python3 "$tools/build_setup.py" "$work/game/WorldRal/SETUP/SETUP.EXE" "$work/SETUP.EXE"
"$root/scripts/build_runner.sh" "$work/rally"

export PYTHONPATH="$root/scripts${PYTHONPATH:+:$PYTHONPATH}"
python3 "$tools/check_setup_menu.py" "$work/game" "$work/rally" "$work/SETUP.EXE" "$work/menu"
python3 "$tools/check_setup_game.py" "$bundle" "$source_zip" "$work/SETUP.EXE" "$work/automatic" \
    --prepared-game "$work/game" --runner "$work/rally"
python3 "$tools/check_setup_dosbox.py" "$dosbox" "$work/game" "$work/SETUP.EXE" "$work/dosbox.json"
