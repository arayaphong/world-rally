#!/usr/bin/env bash
# Offline verification only.
set -euo pipefail
cd "$(dirname -- "$0")"
python3 -B clock_check.py
python3 -B verify_timeout.py
python3 -B negative.py
