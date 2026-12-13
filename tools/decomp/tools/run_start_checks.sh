#!/usr/bin/env bash
# Rebuild and compare START against a freshly prepared reference on DOSBox.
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
mkdir -- "$work"
mkdir -- "$work/inbox"
cp -- "$root/tools/prepare-world-rally/prepare-world-rally.pyz" "$work/inbox/"
ln -s -- "$source_zip" "$work/inbox/World_Rally_Fever_-_Born_on_the_Road_1996.zip"
python3 "$work/inbox/prepare-world-rally.pyz" --output "$work/game"

export PYTHONDONTWRITEBYTECODE=1
export PYTHONPATH="$root/scripts${PYTHONPATH:+:$PYTHONPATH}"
game="$work/game"
ref="$game/WorldRal/START/START.EXE"
exe="$work/START.EXE"
link="$work/link"
python3 "$tools/build_start.py" "$ref" "$exe" --report "$link"
python3 "$tools/build_start.py" "$ref" "$work/repeat.exe"
cmp "$exe" "$work/repeat.exe"
python3 "$tools/check_start_sound_dosbox.py" "$ref" "$exe" "$dosbox" "$work/sound"
python3 "$tools/check_start_frames_dosbox.py" "$game" "$exe" "$dosbox" "$work/frames"
python3 "$tools/check_start_menu_contracts_dosbox.py" "$game" "$exe" "$dosbox" "$work/contracts"
python3 "$tools/check_start_runtime_dosbox.py" "$game" "$dosbox" "$exe" "$link" "$work/runtime"
python3 "$tools/check_start_irq_audio_dosbox.py" "$game" "$dosbox" "$exe" "$link" "$work/irq-audio"
python3 "$tools/check_start_media_dosbox.py" "$game" "$dosbox" "$exe" "$work/media"
python3 "$tools/check_start_rally_dosbox.py" "$game" "$dosbox" "$exe" "$work/routes"
python3 "$tools/audit_start_coverage.py" "$ref" "$exe" "$link" "$work/coverage.json"
