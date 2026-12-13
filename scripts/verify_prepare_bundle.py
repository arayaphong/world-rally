#!/usr/bin/env python3
"""Exercise the zipapp, cleanup, and game using isolated copies on Linux."""

import argparse
from hashlib import file_digest
import importlib.util
import io
import json
import os
from pathlib import Path
from shutil import copy2
import subprocess
import sys
import struct
from tempfile import TemporaryDirectory
from types import SimpleNamespace
from unittest.mock import patch
import wave
from zipfile import ZipFile


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "tools/prepare-world-rally"
OFFLINE = [
    "bwrap", "--die-with-parent", "--unshare-net", "--ro-bind", "/", "/",
    "--tmpfs", "/home", "--tmpfs", "/usr/bin",
    "--ro-bind", "/usr/bin/sh", "/usr/bin/sh",
    "--ro-bind", "/usr/bin/dirname", "/usr/bin/dirname",
    "--ro-bind", "/usr/bin/python3", "/usr/bin/python3",
    "--setenv", "PATH", "/usr/bin",
]


def require(condition, message):
    if not condition:
        raise AssertionError(message)


def link_or_copy(source, dest):
    try:
        os.link(source, dest)
    except OSError:
        copy2(source, dest)


def sha256(path):
    with path.open("rb") as source:
        return file_digest(source, "sha256").hexdigest()


def load_preparer():
    sys.dont_write_bytecode = True
    sys.path[:0] = [str(SOURCE), str(ROOT / "scripts")]
    spec = importlib.util.spec_from_file_location("wrf_prepare", SOURCE / "__main__.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def check_bundle(bundle):
    with ZipFile(bundle) as archive:
        members = archive.namelist()
        require(not any(name.endswith((".tar.xz", "/dosbox", ".exe", ".EXE")) for name in members),
                "Bundle contains DOSBox or an entire game EXE")
        manifest = json.loads(archive.read("manifest.json"))
        runtime = manifest["runtime"]["sha256"]
        require({name for name in members if name.startswith("runtime/")} == set(runtime),
                "Bundle runtime inventory differs from the manifest")
        for name, expected in runtime.items():
            with archive.open(name) as source:
                require(file_digest(source, "sha256").hexdigest() == expected,
                        f"Incorrect runtime payload: {name}")
        return manifest


def check_wavs(archive, music):
    with ZipFile(archive) as source:
        index = []
        for line in source.read("WorldRal/WRF.DAT").decode("ascii").splitlines():
            fields = line.split()
            if fields and fields[0] == "INDEX" and int(fields[1]) == 1:
                minutes, seconds, frames = map(int, fields[2].split(":"))
                index.append((minutes * 60 + seconds) * 75 + frames)
        require(len(index) == 19, "Expected 19 track starts in the ZIP")
        index.append(source.getinfo("WorldRal/WRF.GOG").file_size // 2352)
        expected = {f"TRACK{number:02}.WAV" for number in range(2, 20)}
        require({path.name for path in music.iterdir()} == expected, "Unexpected WAV inventory")
        with source.open("WorldRal/WRF.GOG") as image:
            for number in range(2, 20):
                path = music / f"TRACK{number:02}.WAV"
                start, end = index[number - 1:number + 1]
                frames = (end - start) * 2352 // 4
                image.seek(start * 2352)
                with wave.open(str(path), "rb") as wav:
                    require(wav.getparams()[:4] == (2, 2, 44100, frames), f"Incorrect WAV format: {path}")
                    remaining = frames
                    while remaining:
                        count = min(remaining, 262_144)
                        require(wav.readframes(count) == image.read(count * 4), f"PCM mismatch: {path}")
                        remaining -= count
    return len(expected)


def check_content(game, manifest, settings, archive):
    expected_fade = manifest["fade"]["unpacked_sha256"]
    with ZipFile(archive) as source:
        packed = source.read(f"WorldRal/{settings.FADE_PATH}")
    require(settings.PACKED_SHA256 == manifest["fade"]["packed_sha256"], "Incorrect packed FADE identity")
    for bad in (packed[:-1], packed[:0x1c] + b"XXXX" + packed[0x20:]):
        try:
            settings.unpack_fade(bad)
        except ValueError:
            pass
        else:
            raise AssertionError("The unpacker accepted an invalid FADE source")
    require(settings.unpack_fade(packed) == settings.unpack_fade(packed),
            "Unpacking the same FADE twice gave different results")
    for directory in ("WorldRal", "wrf"):
        fade = game / directory / settings.FADE_PATH
        binary = fade.read_bytes()
        signature, relocations, sp, ip, cs = struct.unpack_from("<H4xH8xH2xHH", binary)
        require((signature, relocations, sp, ip, cs) == (0x5a4d, 136, 0x800, 0xcc8, 0),
                f"Incorrect unpacked FADE MZ header: {fade}")
        require(binary[0x1c:0x20] != b"LZ91" and sha256(fade) == expected_fade,
                f"Incorrect unpacked FADE: {fade}")
    require(set(manifest["patches"]) == set(settings.MODULES), "Incorrect set of WAV patches")
    for name, recipe in manifest["patches"].items():
        expected = recipe["patched_sha256"]
        for directory in ("WorldRal", "wrf"):
            require(sha256(game / directory / name) == expected, f"Wrong EXE in {directory}/{name}")
    wavs = check_wavs(archive, game / "wrf/MUSIC")

    installed = {p.relative_to(game).as_posix() for p in (game / "WorldRal").rglob("*") if p.is_file()}
    require(installed == set(manifest["installed"]), "Unexpected installed files")
    require((game / "WorldRal/ROOTS.DIR").read_bytes() == settings.ROOTS, "Wrong ROOTS.DIR")
    disc = {p.relative_to(game / "wrf").as_posix() for p in (game / "wrf").rglob("*") if p.is_file()}
    require(len(disc) == 437 - len(settings.DISC_PREPARATION_FILES) + 18, "Unexpected disc inventory")
    require(not disc & settings.DISC_PREPARATION_FILES, "Unused disc file remained")
    runtime = {path.relative_to(game).as_posix() for path in (game / "runtime").rglob("*") if path.is_file()}
    require(runtime == set(settings.RUNTIME_FILES), "Unexpected runtime files")
    for name, mode in {**settings.LAUNCH_FILES, **settings.RUNTIME_FILES}.items():
        path = game / name
        require(path.stat().st_mode & 0o777 == mode, f"Incorrect permissions: {name}")
        if name in runtime:
            require(sha256(path) == manifest["runtime"]["sha256"][name], f"Incorrect runtime file: {name}")
    require({p.name for p in game.iterdir()} == {"WorldRal", "wrf", "runtime", *settings.LAUNCH_FILES},
            "Unexpected installed top-level files")
    require(not any(p.name.upper() == "WRF.BIN"
                    or p.suffix.lower() in {".zip", ".gog", ".cue", ".pyz", ".desktop", ".xz"}
                    for p in game.rglob("*") if p.is_file()),
            "Preparation artifact in playable game")
    return len(installed), len(disc), wavs


def check_failures(work, bundle, archive, settings):
    case = work / "failures"
    case.mkdir()
    tool = case / bundle.name
    game_zip = case / archive.name
    output = case / settings.GAME_TITLE
    copy2(bundle, tool)
    unrelated = case / "unrelated.txt"
    unrelated.write_text("preserve\n")
    known = {tool.name, unrelated.name}

    def failed(message):
        with patch.object(sys, "argv", [str(tool)]), patch.object(sys, "stderr", io.StringIO()) as error:
            require(settings.main() == 1, f"Expected a failure containing {message}")
        require(message in error.getvalue(), error.getvalue())
        require({p.name for p in case.iterdir()} == known, "Fault left staging files or removed input")
        require(unrelated.read_text() == "preserve\n", "Unrelated file changed")
        return error.getvalue().strip()

    failures = {"missing_zip": failed(settings.ZIP_NAME)}
    game_zip.write_bytes(b"unsupported ZIP fixture")
    known.add(game_zip.name)
    failures["invalid_zip"] = failed("Unsupported or damaged ZIP")
    game_zip.unlink()
    link_or_copy(archive, game_zip)

    output.mkdir()
    score = output / "HISCORE.DAT"
    score.write_bytes(b"existing score")
    known.add(output.name)
    failures["existing_destination"] = failed("Destination already exists")
    require(score.read_bytes() == b"existing score", "An existing score was modified")
    score.unlink()
    other = case / "stage"
    other.mkdir()
    try:
        settings.publish(other, output)
    except FileExistsError:
        pass
    else:
        raise AssertionError("Publishing overwrote an existing destination")
    other.rmdir()
    output.rmdir()
    known.remove(output.name)

    with patch.object(settings, "disk_usage", return_value=SimpleNamespace(free=0)):
        failures["low_disk"] = failed("Need at least 1.55 GB")
    original = settings.RUNTIME_FILES
    with patch.object(settings, "RUNTIME_FILES", {**original, "runtime/intruder": 0o644}):
        failures["wrong_runtime_inventory"] = failed("Unexpected runner inventory")
    with patch.object(settings, "RUNNER_VERSION", "wrong-version"):
        failures["wrong_runner_version"] = failed("Unexpected runner inventory")
    return failures


def offline(work, *command):
    return [*OFFLINE, "--bind", work, work, "--chdir", work, "--", *command]


def verify_runner_process(pid, game, options):
    pending = [pid]
    expected = game / "runtime/rally"
    while pending:
        current = pending.pop()
        proc = Path(f"/proc/{current}")
        try:
            pending.extend(map(int, (proc / f"task/{current}/children").read_text().split()))
            if (proc / "exe").readlink() != expected:
                continue
            argv = (proc / "cmdline").read_bytes().decode().rstrip("\0").split("\0")
            require(argv == [str(expected), *options, str(game / "WorldRal/RALLY.EXE")], argv)
            require(str(game / "runtime/lib/libx86emu.so.3") in (proc / "maps").read_text(),
                    "The process did not load the bundled libx86emu")
            require((proc / "ns/net").readlink() != Path("/proc/self/ns/net").readlink(),
                    "The runner is still in the host network namespace")
            require(all(not (proc / "root/usr/bin" / name).exists() for name in
                        ("gcc", "c++", "clang", "dosbox", "dosbox-staging", "make")),
                    "Compiler or DOSBox visible to the runner")
            return
        except ProcessLookupError:
            continue
    raise AssertionError(f"Launcher did not start {expected}")


def verify_installed_game(work, game, evidence):
    from verify_runner import (byte_hash, check_race_dma, verify_x11, write_capture_wav)
    from runner_race_audio import verify_mix, verify_output

    launcher = game / "run.sh"
    raw = work / "road.u8"
    monitor = work / "speaker.s16"
    dma = evidence / "phase-5-dma.wav"
    speaker = evidence / "phase-5-speaker.wav"
    options = ["--step", "3.11"]
    trace = verify_x11(None, game, "3.11", pcm=raw, monitor=monitor,
                       frame=evidence / "world-rally-5-scotland.png",
                       installed_command=offline(work, launcher, *options),
                       inspect_process=lambda pid: verify_runner_process(pid, game, options),
                       opening_frames=(("0", evidence / "world-rally-fade-microprose.png"),
                                       ("4544", evidence / "world-rally-fade-team17.png")))
    (evidence / "phase-5-road.trace").write_text(trace)
    pcm, rate = check_race_dma(trace, raw, dma)
    expected = (f"alsa_output=device=default format=U8 channels=1 rate={rate} submitted={len(pcm)} "
                f"accepted={len(pcm)} sample_hash={byte_hash(pcm):x}")
    require(any(line.startswith(expected) and line.endswith("dropped=0") for line in trace.splitlines()),
            "ALSA did not receive exactly the DMA stream")
    write_capture_wav(speaker, monitor.read_bytes(), 48000, 2)
    mix = verify_mix(game, dma)
    played = verify_output(dma, speaker)

    # Give the re-opened game a known, distinct score table. This tests reading
    # existing data while the full path that writes new scores stays in phase 4.
    score = game / "WorldRal/HISCORE/HISCORE.DAT"
    table = b"".join(struct.pack("<B3sI", 0, b"tst", centiseconds)
                     for centiseconds in (11_000, 22_000, 33_000, 44_000)) * 16
    if not score.exists():
        score.write_bytes(table)
    original = score.read_bytes()
    require(len(original) == 512, "Expected 512 bytes of saved score data")
    previous = os.environ.get("WRF_TRACE")
    try:
        os.environ["WRF_TRACE"] = "1"
        menu = verify_x11(None, game, "3.4", frame=evidence / "world-rally-5-saved-scores.png",
                          installed_command=offline(work, launcher),
                          inspect_process=lambda pid: verify_runner_process(pid, game, ["--play"]))
    finally:
        if previous is None:
            os.environ.pop("WRF_TRACE")
        else:
            os.environ["WRF_TRACE"] = previous
    (evidence / "phase-5-scores.trace").write_text(menu)
    require(score.read_bytes() == original, "The second launch rewrote the saved score table")
    return {"mix": mix, "speaker": played, "score_bytes": len(original), "score_sha256": sha256(score),
            "process": "bundled rally loaded bundled libx86emu without a network",
            "default_launcher_argv": ["--play", "WorldRal/RALLY.EXE"]}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--bundle", type=Path, default=SOURCE / "prepare-world-rally.pyz")
    parser.add_argument("--output", type=Path, required=True, help="directory for JSON and audio evidence")
    args = parser.parse_args()
    evidence = args.output.resolve()
    evidence.mkdir(parents=True, exist_ok=True)
    bundle = args.bundle.resolve()
    settings = load_preparer()
    from bundle_config import checkout_archive
    archive = checkout_archive(ROOT)
    manifest = check_bundle(bundle)
    with TemporaryDirectory(prefix="wrf-zipapp-test-") as tmp:
        work = Path(tmp)
        inbox = work / "กล่อง รับเกม"
        inbox.mkdir()
        copy2(bundle, inbox / bundle.name)
        link_or_copy(archive, inbox / archive.name)
        subprocess.run(offline(work, "/usr/bin/python3", inbox / bundle.name), check=True)
        require({p.name for p in inbox.iterdir()} == {archive.name, settings.GAME_TITLE},
                "Run did not leave only the source ZIP and playable directory")
        require(sha256(inbox / archive.name) == settings.ZIP_SHA, "The source ZIP changed")
        game = work / "ย้าย โฟลเดอร์เกม"
        (inbox / settings.GAME_TITLE).rename(game)
        installed, disc, wavs = check_content(game, manifest, settings, archive)
        failures = check_failures(work, bundle, archive, settings)
        gameplay = verify_installed_game(work, game, evidence)
        report = {"bundle_sha256": sha256(bundle), "source_zip_sha256": settings.ZIP_SHA,
                  "runtime": manifest["runtime"], "fade": manifest["fade"], "installed_files": installed,
                  "disc_files_after_cleanup": disc, "wav_files_verified": wavs,
                  "gameplay": gameplay, "expected_failures": failures}
        (evidence / "prepare-bundle.json").write_text(json.dumps(report, indent=2) + "\n")


if __name__ == "__main__":
    main()
