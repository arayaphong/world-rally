"""Keep primary captures browsable, bundle alternate VGA and PNG pairs per run."""
import shutil
import sys
from pathlib import Path
from zipfile import ZipFile
from capture_audio import CASES, HERE

source = Path(sys.argv[1])/"recorded"
dest = HERE/"recorded"
dest.mkdir()
shutil.copyfile(source/"patch.json",dest/"patch.json")
for case in CASES:
    src = source/("00-"+case)
    out = dest/src.name
    if case in ("mix","long-mix"):
        shutil.copytree(src,out)
        continue
    out.mkdir()
    with ZipFile(out/"frames.zip","w") as z:
        for path in sorted(src.iterdir()):
            if path.name.endswith((".VGA.gz",".png")):
                z.write(path,path.name)
            else:
                shutil.copyfile(path,out/path.name)
