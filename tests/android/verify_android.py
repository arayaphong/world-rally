#!/usr/bin/env python3
"""Check a built APK without a phone: verify_android.py APK OUTPUT_DIR. Writes report.json."""

import argparse
import json
import os
from pathlib import Path
import re
import subprocess
import zipfile

ROOT = Path(__file__).resolve().parents[2]
SDK = Path(os.environ.get("ANDROID_SDK_DIR", ROOT / "build/android-sdk"))
TOOLS = SDK / "build-tools/37.0.0"
READELF = SDK / "ndk/30.0.16248370/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-readelf"
PAGE = 16384


def run(*command):
    result = subprocess.run([str(part) for part in command], text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    if result.returncode:
        raise SystemExit(f"{command[0]} failed:\n{result.stdout}")
    return result.stdout


def value(pattern, text):
    found = re.search(pattern, text, re.M)
    if not found:
        raise SystemExit(f"Not found in the package description: {pattern}")
    return found[1]


def check_package(apk):
    badging = run(TOOLS / "aapt2", "dump", "badging", apk)
    manifest = run(TOOLS / "aapt2", "dump", "xmltree", apk, "--file", "AndroidManifest.xml")
    report = {
        "package": value(r"^package: name='([^']+)'", badging),
        "version": value(r"versionName='([^']+)'", badging),
        "version_code": int(value(r"versionCode='(\d+)'", badging)),
        "min_sdk": int(value(r"^(?:minSdkVersion|sdkVersion):'(\d+)'", badging)),
        "target_sdk": int(value(r"^targetSdkVersion:'(\d+)'", badging)),
        "activity": value(r"^launchable-activity: name='([^']+)'", badging),
        "abis": re.findall(r"'([^']+)'", value(r"^native-code: (.+)$", badging)),
        "permissions": re.findall(r"^uses-permission: name='([^']+)'", badging, re.M),
        "orientation": int(value(r"screenOrientation\(\w+\)=(\d+)", manifest)),
        "category": int(value(r"appCategory\(\w+\)=(\d+)", manifest)),
        "debuggable": "application-debuggable" in badging,
    }
    assert report["package"] == "io.github.arayaphong.worldrally"
    assert (report["min_sdk"], report["target_sdk"]) == (29, 37)
    assert report["abis"] == ["arm64-v8a"]
    assert report["orientation"] == 6, "the game must follow either landscape side"  # sensorLandscape
    assert report["category"] == 0, "large screens keep the orientation lock only for games"  # CATEGORY_GAME
    assert not report["debuggable"]
    return report


def check_libraries(apk, out):
    # Phones with 16 KB pages map libraries straight from the APK.
    run(TOOLS / "zipalign", "-c", "-P", "16", "-v", "4", apk)
    libraries = {}
    with zipfile.ZipFile(apk) as archive:
        assert archive.testzip() is None
        for entry in archive.infolist():
            if not entry.filename.endswith(".so"):
                continue
            assert entry.compress_type == zipfile.ZIP_STORED, entry.filename
            file = Path(archive.extract(entry, out / "apk"))
            segments = re.findall(r"^\s*LOAD\s.*\s(0x[0-9a-f]+)$", run(READELF, "-lW", file), re.M)
            assert segments and all(int(align, 16) >= PAGE for align in segments), f"{entry.filename}: {segments}"
            symbols = run(READELF, "--dyn-syms", "-W", file)
            libraries[entry.filename] = {
                "bytes": entry.file_size,
                "needed": re.findall(r"\(NEEDED\).*\[(.+)\]", run(READELF, "-d", file)),
                "starts": "GameActivity_initializeNativeCode" in symbols,
            }
    rally = libraries["lib/arm64-v8a/librally.so"]
    assert rally["starts"], "Java cannot find the native entry point"
    assert "libnativewindow.so" in rally["needed"], "ANativeWindow_setFrameRate would be null on the phone"
    return libraries


def check_game_files(apk):
    # The game reads these in place, and a compressed track could not be streamed.
    prefix = "assets/"
    with zipfile.ZipFile(apk) as archive:
        entries = [entry for entry in archive.infolist() if entry.filename.startswith((prefix + "assets/", prefix + "data/"))]
    names = {entry.filename[len(prefix):] for entry in entries}
    packed = [entry.filename for entry in entries
              if entry.filename.endswith((".png", ".ogg", ".wav")) and entry.compress_type != zipfile.ZIP_STORED]
    assert not packed, packed[:5]
    assert {"assets/SFX/engine.wav", "data/SETUP/SETUP.CFG"} <= names
    assert sum(name.startswith("assets/MUSIC/TRACK") for name in names) == 14
    return {"files": len(entries), "bytes": sum(entry.file_size for entry in entries)}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("apk", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    report = check_package(args.apk)
    report["bytes"] = args.apk.stat().st_size
    report["libraries"] = check_libraries(args.apk, args.output)
    report["game_files"] = check_game_files(args.apk)
    signature = run(TOOLS / "apksigner", "verify", "--verbose", "--print-certs", args.apk)
    assert re.search(r"v2 scheme.*: true", signature), signature
    report["certificate"] = value(r"certificate SHA-256 digest: (\w+)", signature)
    report["pass"] = True
    text = json.dumps(report, indent=2, ensure_ascii=False)
    (args.output / "report.json").write_text(text + "\n", encoding="utf-8")
    print(text)


if __name__ == "__main__":
    main()
