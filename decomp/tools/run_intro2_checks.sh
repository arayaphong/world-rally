#!/usr/bin/env bash
# Build INTRO2 twice from a fresh prepared game and compare the DOS handoff.
set -euo pipefail

if [ "$#" -ne 2 ] && [ "$#" -ne 3 ]; then
    echo "Usage: $0 SOURCE_ZIP NEW_OUTPUT_DIRECTORY [DOSBOX]" >&2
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

reference="$work/game/WorldRal/GO/INTRO2.EXE"
python3 -B "$tools/build_intro2.py" "$reference" "$work/INTRO2.EXE" \
    --report "$work/patch.json" --link-dir "$work/link"
python3 -B "$tools/build_intro2.py" "$reference" "$work/repeat.exe"
cmp "$work/INTRO2.EXE" "$work/repeat.exe"
if [ "$#" -eq 3 ]; then
    dosbox="$(realpath -- "$3")"
    python3 -B "$tools/check_intro2_transfer_dosbox.py" "$reference" "$work/INTRO2.EXE" "$dosbox" "$work/transfer"
    python3 -B "$tools/check_intro2_vga_dosbox.py" "$reference" "$work/INTRO2.EXE" "$dosbox" "$work/vga"
    python3 -B "$tools/check_intro2_platform_dosbox.py" "$reference" "$work/INTRO2.EXE" "$dosbox" "$work/keyboard"
    python3 -B "$tools/check_intro2_font_dosbox.py" "$work/game" "$work/INTRO2.EXE" "$dosbox" "$work/font"
    python3 -B "$tools/check_intro2_handoff_dosbox.py" \
        "$work/game" "$dosbox" "$work/INTRO2.EXE" "$work/dosbox" --captures
    python3 -B "$tools/check_intro2_menu_dosbox.py" "$work/game" "$dosbox" "$work/INTRO2.EXE" "$work/menu"
    exit
fi
"$root/scripts/build_runner.sh" "$work/wrf-runner"
PYTHONPATH="$root/scripts${PYTHONPATH:+:$PYTHONPATH}" python3 "$tools/check_intro2_game.py" \
    "$work/game" "$work/wrf-runner" "$work/INTRO2.EXE" "$work/game-check"
