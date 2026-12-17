#!/usr/bin/env bash
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
python3 -B "$here/verify_hud.py"
python3 -B "$here/negative.py"
