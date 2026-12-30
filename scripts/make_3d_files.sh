#!/usr/bin/env bash
# Make all models of the 3D styles: make_3d_files.sh GAME_ROOT OUTPUT_DIR
# Scotland and the cars come from make_3d_models.py, the other courses from make_3d_courses.py, one on each processor.
set -euo pipefail
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
python=${WRF_3D_PYTHON:-$root/build/3d-python}/bin/python
"$root/scripts/setup_3d_python.sh"
python3 -B "$root/scripts/make_3d_models.py" "$1" "$2"
printf '%s\n' 01 02 03 10 11 12 13 20 21 22 23 30 31 32 33 |
    OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 xargs -P "$(nproc)" -I{} "$python" -B "$root/scripts/make_3d_courses.py" "$1" "$2" {}
