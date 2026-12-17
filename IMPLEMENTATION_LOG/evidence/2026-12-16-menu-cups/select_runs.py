"""Select complete sessions and index all attempts from one capture tree."""
from pathlib import Path
import shutil
import sys
from check_cups import verify, check_run, COLUMNS, require
from cup_trials import verify_trials
import attempts


def select(root, dest):
    require(not (dest / "recorded").exists(), "choose a new destination")
    for report in sorted((root / "recorded").glob("*/report.json")):
        folder = report.parent
        if not (folder / "DRIVER.SER.gz").is_file():
            print("Excluded incomplete menu capture", folder.name)
            continue
        check_run(folder, {k: [] for k in COLUMNS})
        shutil.copytree(folder, dest / "recorded" / folder.name)
    attempts.main(root, dest / "diagnostics", dest / "recorded")
    verify_trials(dest)
    verify(dest, dest / "catalog")


if __name__ == "__main__":
    select(*map(Path, sys.argv[1:]))
