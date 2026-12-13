"""Inputs and launcher files shared by the builder and the zipapp."""

from hashlib import file_digest


ZIP_NAME = "World_Rally_Fever_-_Born_on_the_Road_1996.zip"
ZIP_SHA = "8718244dcd81c7bf5233d46d184f38f97e5b8c85cffe2689278dc0b266c5e374"
LAUNCH_FILES = {"run.sh": 0o755}
RUNTIME_FILES = {
    "runtime/rally": 0o755,
    "runtime/lib/libx86emu.so.3": 0o644,
    "runtime/licenses/libx86emu.txt": 0o644,
    "runtime/licenses/GPL-3.0.txt": 0o644,
    "runtime/licenses/GCC-Runtime-Library-Exception.txt": 0o644,
}
RUNNER_VERSION = "rally 1"
BUNDLE_FORMAT = 3


def checkout_archive(root):
    archive = root / "game" / ZIP_NAME
    return archive if archive.is_file() else root / ZIP_NAME


def digest(path):
    with path.open("rb") as source:
        return file_digest(source, "sha256").hexdigest()
