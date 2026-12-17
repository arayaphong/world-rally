#!/usr/bin/env bash
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
python3 -B "$here/verify.py"
python3 -B "$here/fades.py"
python3 -B "$here/negative.py"
python3 -B "$here/long_stop.py"
python3 -B "$here/recheck.py"
