#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 4 ]]; then
    printf 'Usage: %s GAME DOSBOX HANDOFF OUTPUT\n' "$0" >&2
    exit 2
fi

game=$(realpath -- "$1")
dosbox=$(realpath -- "$2")
handoff=$(realpath -- "$3")
out=$(realpath -m -- "$4")
evidence=$(cd -- "$(dirname -- "$0")" && pwd)
tools=$(cd -- "$evidence/../../../tools/decomp/tools" && pwd)
mkdir -p -- "$out"
export SDL_VIDEODRIVER=offscreen SDL_AUDIODRIVER=dummy

run_suite() {
    local suite=$1
    local status=0
    timeout 300s python3 -B "$tools/check_road_${suite}_dosbox.py" \
        "$game" "$dosbox" "$handoff" "$out/$suite" --implementation le > "$out/$suite.log" 2>&1 || status=$?
    printf '%s\n' "$status" > "$out/$suite.status"
    printf '%s exit %s\n' "$suite" "$status"
    return "$status"
}

export -f run_suite
export game dosbox handoff out tools
suites=(speed surface ground height steering distance lateral timers car_init opponent_init opponent_update powerup moving)
printf '%s\n' "${suites[@]}" | xargs -n1 -P3 bash -c 'run_suite "$1"' _
