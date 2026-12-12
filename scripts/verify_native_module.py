#!/usr/bin/env python3
"""Check native scene load/continue/leave/reload/finish and failures from the installed CLI."""
import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[1]


def build_fixture(directory, name, source):
    c_file = directory / f"{name}.c"
    c_file.write_text(source)
    subprocess.run([os.environ.get("CC", "cc"), "-std=c11", "-fPIC", "-shared", "-I", ROOT / "runner",
                    c_file, "-o", directory / "modules" / f"{name}.so"], check=True)


def verify(install, scratch, results):
    env = {**os.environ, "LC_ALL": "C"}
    env.pop("DISPLAY", None)
    runner = install / "wrf-runner"

    def run(label, root, name, events, errors=()):
        child = subprocess.run([runner, "--module", root, name], cwd=scratch, env=env, timeout=10,
                               capture_output=True, text=True)
        results[label] = {"exit_code": child.returncode, "stdout": child.stdout, "stderr": child.stderr}
        actual = [line for line in child.stdout.splitlines() if line.startswith("module_")]
        if (actual != events or child.returncode != (1 if errors else 0)
                or any(text not in child.stderr for text in errors)):
            raise RuntimeError(f"{label}: unexpected exit or module diagnostics: {results[label]}")

    run("reload-state", install, "probe",
        ["module_load=probe scene=0", "module_leave=probe scene=0", "module_reload=probe scene=1",
         "module_load=probe scene=1", "module_leave=probe scene=1", "module_finish=probe scene=1"])

    modules = scratch / "modules"
    modules.mkdir()
    run("missing-file", scratch, "absent", [], ("absent.so", "No such file"))
    build_fixture(scratch, "wrongabi", """
#include "module_abi.h"
const wrf_scene_v1 *wrf_get_scene(void)
{
    static const wrf_scene_v1 scene = { WRF_SCENE_ABI_V1 + 1, sizeof(scene), 0, 0, 0 };
    return &scene;
}
""")
    run("wrong-abi", scratch, "wrongabi", [], ("wrongabi.so", "ABI version 2", "expected 1"))
    build_fixture(scratch, "nosymbol", "int other_export(void) { return 0; }\n")
    run("missing-symbol", scratch, "nosymbol", [], ("nosymbol.so", "wrf_get_scene"))

    shutil.copyfile(install / "modules/probe.so", modules / "probe.so")
    run("resource-error-on-enter", scratch, "probe", ["module_load=probe scene=0"],
        ("probe.so", "enter returned", "resources/probe.txt"))

    build_fixture(scratch, "badupdate", """
#include "module_abi.h"
static int32_t enter(const wrf_host_v1 *host, wrf_state_v1 *state, uint32_t scene_id)
{
    return 0;
}
static int32_t update(const wrf_host_v1 *host, wrf_state_v1 *state, wrf_result_v1 *result)
{
    return 37;
}
static void leave(const wrf_host_v1 *host, wrf_state_v1 *state) {}
const wrf_scene_v1 *wrf_get_scene(void)
{
    static const wrf_scene_v1 scene = { WRF_SCENE_ABI_V1, sizeof(scene), enter, update, leave };
    return &scene;
}
""")
    run("update-error-with-leave", scratch, "badupdate",
        ["module_load=badupdate scene=0", "module_leave=badupdate scene=0"], ("badupdate.so", "update returned 37"))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("install", type=Path, help="installation created by build_native_runtime.sh")
    parser.add_argument("--output", type=Path, help="write results and diagnostics to this JSON file")
    args = parser.parse_args()
    results = {}
    try:
        with TemporaryDirectory(prefix="wrf-native-probe-") as folder:
            verify(args.install.resolve(), Path(folder), results)
    finally:
        if args.output is not None:
            args.output.parent.mkdir(parents=True, exist_ok=True)
            args.output.write_text(json.dumps(results, indent=2) + "\n")
    print(f"PASS: {len(results)} native scene lifecycle and loader checks")


if __name__ == "__main__":
    main()
