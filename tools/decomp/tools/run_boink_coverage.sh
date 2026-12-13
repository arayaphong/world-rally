#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 3 ]]; then
    echo "Usage: $0 PREPARED_GAME_ROOT DOSBOX NEW_OUTPUT_DIRECTORY" >&2
    exit 2
fi

ROOT=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../../.." && pwd)
GAME=$(realpath -- "$1")
DOSBOX=$(realpath -- "$2")
OUTPUT=$(realpath -m -- "$3")
TOOLS="$ROOT/tools/decomp/tools"
READY_CHECK="$ROOT/IMPLEMENTATION_LOG/evidence/2026-12-05-boink-dosbox-handoff/check_ready_frames.py"
export PYTHONPATH="$TOOLS${PYTHONPATH:+:$PYTHONPATH}"

mkdir -- "$OUTPUT"
CANDIDATE="$OUTPUT/BOINK.EXE"
LINK_IMAGE="$OUTPUT/boink.elf"
python3 -B "$TOOLS/build_boink_c.py" "$GAME/WorldRal/SETUP/SETUP.EXE" "$CANDIDATE" --link-image "$LINK_IMAGE"

status=0
check() {
    if ! "$@"; then
        status=1
    fi
}

check python3 -B "$TOOLS/check_boink_audio_modes.py" "$GAME" "$DOSBOX" "$OUTPUT/dosbox-audio" \
    --rebuilt "$CANDIDATE" --tracker --valid-tracker --jobs 2
check python3 -B "$TOOLS/check_boink_audio_modes.py" "$GAME" "$DOSBOX" "$OUTPUT/dosbox-zero-fx" \
    --rebuilt "$CANDIDATE" --cards sbpro --effects-voices 0
check python3 -B "$TOOLS/check_boink_dosbox_errors.py" "$GAME" "$DOSBOX" "$CANDIDATE" "$OUTPUT/dosbox-errors" \
    --link-image "$LINK_IMAGE"
check python3 -B "$TOOLS/check_boink_dosbox_circuits.py" "$GAME" "$DOSBOX" "$CANDIDATE" "$OUTPUT/circuits"
check python3 -B "$TOOLS/check_boink_dosbox_timeline.py" "$GAME" "$DOSBOX" "$CANDIDATE" "$OUTPUT/timeline-wav" \
    --cards none --waveform-diagnostic
check python3 -B "$TOOLS/check_boink_dosbox_timeline.py" "$GAME" "$DOSBOX" "$CANDIDATE" "$OUTPUT/timeline-sb" \
    --cards sb2 sb16 --valid-tracker --reference-runs 3 --waveform-diagnostic
check python3 -B "$TOOLS/check_boink_dosbox_timeline.py" "$GAME" "$DOSBOX" "$CANDIDATE" "$OUTPUT/timeline" \
    --cards ultrasound ultrasound-only sbpro sb16-hdma1 sb16-dma1 sb16-dma1-no-hdma \
    --valid-tracker --waveform-diagnostic --capture-buffer 256 5
check python3 -B "$TOOLS/check_boink_dosbox_tracker.py" "$GAME" "$DOSBOX" "$CANDIDATE" "$OUTPUT/tracker"
check python3 -B "$TOOLS/check_boink_dosbox_tracker_volume.py" "$GAME" "$DOSBOX" "$CANDIDATE" "$OUTPUT/tracker-volume"
check python3 -B "$TOOLS/check_boink_dosbox_handoff.py" "$GAME" "$DOSBOX" "$CANDIDATE" "$OUTPUT/scotland" \
    --video-seconds 7 --retry-reference
check python3 -B "$READY_CHECK" "$OUTPUT/scotland"
check python3 -B "$TOOLS/check_boink_dosbox_handoff.py" "$GAME" "$DOSBOX" "$CANDIDATE" "$OUTPUT/scotland-stock" \
    --video-seconds 7 --retry-reference --unmodified-rally
check python3 -B "$READY_CHECK" "$OUTPUT/scotland-stock"
exit "$status"
