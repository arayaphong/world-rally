#!/usr/bin/env bash
# Offline only. Run from any directory in the checkout.
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
cd "$here/../../.."
export PYTHONDONTWRITEBYTECODE=1
python3 -B "$here/../2026-12-16-dosbox-coverage/audit.py"
for suite in 15-road-lap-finish 15-road-pause-resume-quit 15-menu-to-finish 15-gov-post-race \
             16-cup-restart 16-credits 16-rolling 16-bigi-intro 16-logo-intro 16-setup-restart \
             16-quit-dos 16-attract-cycle 16-rolling-status32 16-rolling-reads 16-road-mixer 16-level32-mixer; do
    echo "Checking $suite"
    bash "$here/../2026-12-$suite/verify.sh"
done
for suite in menu-cups road-timeout road-hud-events road-audio-events; do
    bash "$here/../2026-12-16-$suite/verify.sh"
done
python3 -B "$here/../2026-12-16-road-ai-rare/validate.py"
python3 -B "$here/audit.py"
python3 -B "$here/negative.py"
