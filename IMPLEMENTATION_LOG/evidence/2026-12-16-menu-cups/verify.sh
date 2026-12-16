#!/usr/bin/env bash
# Offline only. No EXE launches.
set -euo pipefail
cd "$(dirname -- "$0")"
python3 -B check_cups.py
python3 -B cup_trials.py
python3 -B negative.py
