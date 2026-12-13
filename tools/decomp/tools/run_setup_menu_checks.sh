#!/usr/bin/env bash
# Prepare the WAV game, link SETUP, and compare it with the reference in DOSBox.
set -euo pipefail

if [[ $# -lt 3 || $# -gt 4 || ( $# -eq 4 && $4 != --joystick ) ]]; then
    echo "Usage: $0 SOURCE_ZIP DOSBOX NEW_OUTPUT_DIRECTORY [--joystick]" >&2
    exit 2
fi

root="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../../.." && pwd)"
source_zip="$(realpath -- "$1")"
dosbox="$(realpath -- "$2")"
work="$(realpath -m -- "$3")"
tools="$root/tools/decomp/tools"
mkdir -p -- "$(dirname -- "$work")"
mkdir -- "$work" "$work/inbox"
cp -- "$root/tools/prepare-world-rally/prepare-world-rally.pyz" "$work/inbox/"
ln -s -- "$source_zip" "$work/inbox/World_Rally_Fever_-_Born_on_the_Road_1996.zip"
python3 -B "$work/inbox/prepare-world-rally.pyz" --output "$work/game"

game="$work/game"
reference="$game/WorldRal/SETUP/SETUP.EXE"
candidate="$work/rebuilt/SETUP.EXE"
python3 -B "$tools/build_setup_menu.py" "$reference" "$work/rebuilt"
python3 -B "$tools/build_setup_menu.py" "$reference" "$work/repeat"
cmp "$candidate" "$work/repeat/SETUP.EXE"
python3 -B "$tools/inventory_setup_menu.py" "$reference" "$work/menu-inventory.json" --candidate "$candidate"
python3 -B "$tools/check_setup_dosbox.py" "$dosbox" "$game" "$candidate" "$work/automatic.json"
python3 -B "$tools/check_setup_resources_dosbox.py" "$game" "$dosbox" "$candidate" "$work/resources"
python3 -B "$tools/check_setup_locale_finish_dosbox.py" "$game" "$dosbox" "$candidate" "$work/locale"
python3 -B "$tools/check_setup_sound_platform_dosbox.py" "$dosbox" "$reference" "$candidate" "$work/sound-platform"
python3 -B "$tools/check_setup_sound_choices_dosbox.py" "$dosbox" "$reference" "$candidate" "$work/sound-choices"
python3 -B "$tools/check_setup_controls_platform_dosbox.py" "$dosbox" "$reference" "$candidate" "$work/controls-platform"
python3 -B "$tools/check_setup_button_binding_dosbox.py" "$dosbox" "$reference" "$candidate" "$work/button-binding"
python3 -B "$tools/check_setup_keyboard_binding_dosbox.py" "$dosbox" "$reference" "$candidate" "$work/keyboard-binding"

scenarios=(graphics audio audio-warning keyboard language keyboard-layout no-joystick)
if [ "$#" -eq 4 ]; then
    scenarios+=(joystick joystick-cancel)
fi
for scenario in "${scenarios[@]}"; do
    python3 -B "$tools/check_setup_menu_dosbox.py" "$game" "$dosbox" "$work/$scenario" \
        --candidate "$candidate" --scenario "$scenario" --observe
done
