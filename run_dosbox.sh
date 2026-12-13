#!/bin/sh
set -eu

root=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
here="$root/game/dosbox"
dosbox=${DOSBOX_BIN:-"$root/game/runtime/dosbox-staging-linux-x86_64-0.83.1-8888e/dosbox"}
if ! command -v "$dosbox" >/dev/null 2>&1; then
    printf 'DOSBox Staging executable not found: %s\n' "$dosbox" >&2
    exit 1
fi

mkdir -p -- "$here"
python3 -B - "$here" <<'PY'
import fcntl
from pathlib import Path, PurePosixPath
from tempfile import TemporaryDirectory
import sys
from zipfile import ZipFile

here = Path(sys.argv[1])
game = here / "WorldRal"
archive = here.parent / "World_Rally_Fever_-_Born_on_the_Road_1996.zip"
required = ("RALLY.EXE", "ROOTS.DIR", "WRF.GOG", "WRF.DAT")

with (here / ".prepare.lock").open("a") as lock:
    fcntl.flock(lock, fcntl.LOCK_EX)
    if not game.exists():
        if not archive.is_file():
            raise SystemExit(f"Game ZIP not found: {archive}")
        print(f"Extracting DOS game to {game}", flush=True)
        with TemporaryDirectory(prefix=".extract-", dir=here) as directory:
            staging = Path(directory)
            with ZipFile(archive) as source:
                for member in source.infolist():
                    name = PurePosixPath(member.filename)
                    if member.is_dir() or name.is_relative_to("WorldRal/DOSBOX") or name.suffix == ".ba1":
                        continue
                    if not name.is_relative_to("WorldRal") or ".." in name.parts:
                        raise SystemExit(f"Unexpected path in game ZIP: {member.filename}")
                    source.extract(member, staging)
            extracted = staging / game.name
            missing = [name for name in required if not (extracted / name).is_file()]
            if missing:
                raise SystemExit(f"Game ZIP is missing: {', '.join(missing)}")
            extracted.rename(game)
    else:
        missing = [name for name in required if not (game / name).is_file()]
        if missing:
            raise SystemExit(f"Incomplete DOS game at {game}: missing {', '.join(missing)}")

    cue = game / "WRF.cue"
    if not cue.is_file():
        # The original CUE sheet names WRF.GOG, which sits beside it.
        with TemporaryDirectory(prefix=".cue-", dir=here) as directory:
            staged_cue = Path(directory) / cue.name
            staged_cue.write_bytes((game / "WRF.DAT").read_bytes())
            staged_cue.replace(cue)
PY

exec "$dosbox" --noprimaryconf --nolocalconf --working-dir "$here/WorldRal" \
    --set memsize=16 --set core=normal --set cpu_cycles=30000 \
    --set cpu_cycles_protected=60000 --set sbtype=sbpro2 --set mididevice=none \
    --set joysticktype=none "$@" \
    -c 'mount c .' -c 'mount d WRF.cue -t cdrom' -c 'c:' -c 'rally.exe' -c 'exit'
