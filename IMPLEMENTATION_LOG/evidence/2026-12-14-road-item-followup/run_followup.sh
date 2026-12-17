#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 4 ]]; then
  printf 'Usage: %s GAME DOSBOX HANDOFF OUTPUT\n' "$0" >&2
  exit 2
fi
game=$1
dosbox=$2
handoff=$3
out=$4
evidence=$(cd -- "$(dirname -- "$0")" && pwd)
mkdir -p -- "$out"
export SDL_VIDEODRIVER=offscreen SDL_AUDIODRIVER=dummy

python3 -B "$evidence/check_followup.py" "$game" "$dosbox" "$handoff" "$out/races"
python3 -B "$evidence/check_pool_edges.py" "$game" "$dosbox" "$handoff" "$out/pool"
python3 -B "$evidence/dump_reference.py" "$game/WorldRal/ROAD.EXE" > "$out/reference-branches.asm"
python3 -B "$evidence/verify_followup.py"

homing=$evidence/../2026-12-14-road-homing-cases/check_homing.py
for scenario in target-stays target-swerves target-recovery shield-zero shield-one gap-exact gap-over seam; do
  offset=6
  if [[ $scenario == seam || $scenario == gap-* ]]; then
    offset=24
  fi
  python3 -B "$homing" "$game" "$dosbox" "$handoff" "$out/homing-$scenario" \
    --case "$scenario" --start approach --delay 6 --stage-gap 24 --stage-offset "$offset" --capture \
    > "$out/homing-$scenario.json"
done

ai=$evidence/../2026-12-14-road-ai-items/check_ai_items.py
for scenario in same-frame next-frame left-expiry; do
  python3 -B "$ai" "$game" "$dosbox" "$handoff" "$out/trap-$scenario" \
    --drive center --arm-after 0 --trap-followup "$scenario" --max-frame 620 --capture \
    > "$out/trap-$scenario.json"
done
for scenario in rerank recover; do
  python3 -B "$ai" "$game" "$dosbox" "$handoff" "$out/queue-$scenario" \
    --drive center --arm-after 0 --queue-followup "$scenario" --max-frame 500 --capture \
    > "$out/queue-$scenario.json"
done
