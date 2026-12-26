"""The C++ compiler that every Python script uses for native code."""
from functools import cache
from pathlib import Path
import subprocess

CXX_STANDARD = "-std=c++23"


@cache
def cxx():
    """Return the compiler that scripts/find_cxx.sh finds, or stop with its message."""
    run = subprocess.run(["bash", Path(__file__).with_name("find_cxx.sh")], stdout=subprocess.PIPE, text=True)
    if run.returncode:
        raise SystemExit(1)
    return run.stdout.strip()
