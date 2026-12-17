#!/usr/bin/env bash
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
python3 -B "$here/check32.py"
python3 -B "$here/negative.py"
