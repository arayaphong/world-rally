#!/usr/bin/env bash
# Build BIGI from an empty output directory and run all 1.3.5 comparisons.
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
export PYTHONDONTWRITEBYTECODE=1
game="$work/game"
ref="$game/WorldRal/BIGI/BIGI.EXE"
bigi="$work/BIGI.EXE"
link="$work/link"
python3 "$tools/build_bigi.py" "$ref" "$bigi" --report "$link"
python3 "$tools/build_bigi.py" "$ref" "$work/repeat.exe"
cmp "$bigi" "$work/repeat.exe"
python3 "$tools/audit_bigi_coverage.py" "$ref" "$bigi" "$link/patch.json" "$work/coverage.json"
python3 "$tools/check_bigi_assets_dosbox.py" "$game" "$bigi" "$dosbox" "$work/assets"
python3 "$tools/check_bigi_scene_dosbox.py" "$game" "$bigi" "$dosbox" "$work/scene"
python3 "$tools/check_bigi_audio_dosbox.py" "$ref" "$bigi" "$dosbox" "$work/audio"
python3 "$tools/check_bigi_runtime_dosbox.py" "$game" "$dosbox" "$bigi" "$link" "$work/runtime"
python3 "$tools/check_bigi_irq_dosbox.py" "$game" "$dosbox" "$bigi" "$link" "$work/irq"
python3 "$tools/check_bigi_errors_dosbox.py" "$game" "$dosbox" "$bigi" "$work/errors"
python3 "$tools/check_wav_dma.py" "$game/WorldRal/SETUP/SETUP.EXE" "$game/wrf/MUSIC/TRACK19.WAV" "$dosbox" "$work/wav-dma.json"
python3 "$tools/check_bigi_rally_dosbox.py" "$game" "$dosbox" "$bigi" "$work/routes"
