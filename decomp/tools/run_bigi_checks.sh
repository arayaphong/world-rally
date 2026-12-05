#!/usr/bin/env bash
# Build BIGI from an empty output directory and run all 1.3.5 comparisons.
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
bundle="$root/prepare-world-rally.pyz"
evidence="$root/IMPLEMENTATION_LOG/evidence/2026-12-05-bigi-rebuild"
mkdir -- "$work"
mkdir -p -- "$work/inbox" "$work/fixture/scripts"
cp -- "$bundle" "$work/inbox/"
ln -s -- "$source_zip" "$work/inbox/World_Rally_Fever_-_Born_on_the_Road_1996.zip"
python3 "$work/inbox/prepare-world-rally.pyz" --output "$work/game"
stub="$work/game/WorldRal/SETUP/SETUP.EXE"
python3 "$tools/build_bigi.py" "$stub" "$work/BIGI.EXE"

python3 "$tools/check_bigi_game.py" "$bundle" "$source_zip" "$work/quick" \
    --candidate "$work/BIGI.EXE" --require-captures
cp -a -- "$root/runner" "$work/fixture/"
cp -- "$root/scripts/build_runner.sh" "$work/fixture/scripts/"
patch -d "$work/fixture" -p1 < "$evidence/animation-fixture.patch"
bash "$work/fixture/scripts/build_runner.sh" "$work/animation-runner"
python3 "$tools/check_bigi_game.py" "$bundle" "$source_zip" "$work/animation" \
    --candidate "$work/BIGI.EXE" --runner "$work/animation-runner" --require-captures --play-animation

python3 "$tools/check_bigi_dosbox.py" "$work/game" "$work/BIGI.EXE" "$dosbox" "$work/dosbox.json"
python3 "$tools/check_indexed_media.py" "$stub" "$work/game/wrf/BIGI" "$dosbox" "$work/indexed-media.json"
python3 "$tools/check_wav_dma.py" "$stub" "$work/game/wrf/MUSIC/TRACK19.WAV" "$dosbox" "$work/wav-dma.json"
