#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 5 ]]; then
    printf 'Usage: %s GAME DOSBOX HANDOFF OUTPUT TRIAL\n' "$0" >&2
    exit 2
fi

game=$1
dosbox=$2
handoff=$3
output=$4
trial=$5
evidence=$(cd -- "$(dirname -- "$0")" && pwd)
driver=$evidence/../2026-12-14-road-ai-items/check_ai_items.py

case $trial in
    center) options=() ;;
    stock-rank) options=(--stock-rank --lane -55) ;;
    stock-rank-shield) options=(--stock-rank --index-before 18) ;;
    stock-rank-shield-left) options=(--stock-rank --lane -55 --index-before 18) ;;
    stock-rank-shield-to-rear) options=(--stock-rank --index-before 11) ;;
    *) printf 'Unknown repeat trial %s\n' "$trial" >&2; exit 2 ;;
esac

python3 -B "$driver" "$game" "$dosbox" "$handoff" "$output" --drive center --arm-after 0 \
    --max-frame 13400 --queue-followup repeat --until-second-use --capture "${options[@]}"
