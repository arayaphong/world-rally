#!/usr/bin/env bash
# Prepare the Python that makes the models of the courses, in build/3d-python or the folder in WRF_3D_PYTHON.
set -euo pipefail
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
folder=${WRF_3D_PYTHON:-$root/build/3d-python}
wanted="numpy==2.6.0 pillow==13.0.0 scipy==1.18.1 shapely==2.2.0 triangle==20250106"
[[ -f "$folder/ready" && $(<"$folder/ready") == "$wanted" ]] && exit
rm -f "$folder/ready"
python3 -m venv "$folder"
"$folder/bin/pip" install --quiet --disable-pip-version-check $wanted
echo "$wanted" > "$folder/ready"
