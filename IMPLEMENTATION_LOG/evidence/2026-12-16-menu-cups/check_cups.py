"""Compare uninterrupted DOS races with the earlier cup and course fixtures."""
import argparse
import csv
from pathlib import Path
import tempfile
from capture_cups import HERE, BASE, SAVES, CFG, CUPS, profile, digest, require, events
import verify as menu
from check import read, raw, write

# The driver block and starting credits are independently pinned by the cold boots.
# BOINK frame hashes correspond to the three visually checked pre-race screens.
COURSES = {
    1: ("Tokyo", 18560, 4, "02",
        "c308cf10345246bb98c11cc8d33521ae5c8b60558c6cdd8e7d27ec7f89d1d92c",
        "85a3bbdab58523d6a3712fd303a01b009ab5ebe052165152cad509ad92aa437d"),
    2: ("Utah", 17664, 5, "07",
        "6c4e1d41335700241c6d84c2c37dbad0ad5ba3927880adcde06c0eee55f28365",
        "bc0bdc44435b37618fd4cae631de38c03a8e167c2018cdfe01eb8ba6d34319d3"),
    3: ("France", 19328, 5, "03",
        "63e63a8be2d43ed748e91cf42412b84d3b8b22cd6ac03dbbfe592eebf12cac2d",
        "c8c74477ba69c40341ca9a9f6914e4965c55354b055466c29b5ad2e15d81f48a"),
}
INTRO_HASHES = {
    1: "835ab65bb63c0b7c37bae2257a9e34fd6b82c81adde36d42fcb81e16ca25cede",
    2: "e8ec0408503fc5bbf322b214b1b282fb1842cb23598fd1dd9319b84c68bb8886",
    3: "aa77f7dfb0ee2fd6207d521597c619935a748992d1d07a50f5f2fcf3b0d3cd96",
}
COLUMNS = {**menu.COLUMNS,
    "summary": "id cup course circuit laps name driver cycles frames green start lap2 lap3 lap4 lap5 finish last_photo finished place total best hisort time fastest dosbox native",
    "selection": "id save_mask reference credits selector arrows input_sha256 cfg_sha256 intro_sha256",
}
with (SAVES.parent / "catalog/boots.csv").open() as f:
    BOOTS = {r["id"]: r for r in csv.DictReader(f)}


def reference(cup):
    city, length, laps, track, map_sha, boink = COURSES[cup]
    level = f"{cup}0"
    boot = BOOTS[f"boot-{profile(cup)[57]}-{cup}"]
    require(boot["accepted"] == "1" and int(boot["selector"], 16) == cup * 256, city)
    order = list(menu.ASSET_ORDER)
    order[6:8] = [f"wrf/MAP/LEVEL{level}.MAP", f"wrf/MUSIC/TRACK{track}.WAV"]
    order.insert(5, "wrf/MUSIC/TRACK15.WAV")
    order.insert(2, CFG)
    order.append("wrf/MUSIC/TRACK16.WAV")
    return menu.Course(level, int(boot["credit"]), length, laps, boot["block_sha256"],
                       map_sha, boink, tuple(order))


def check_run(folder, tables):
    key = folder.name
    name, cycles = key.rsplit("-", 1)
    cup = next(i for i in CUPS if CUPS[i] == name)
    course = reference(cup)
    runtime = read(folder / "report.json")["runtime"]
    cfg = profile(cup)
    require(runtime["files"][CFG] == digest(cfg), (key, "wrong save"))
    require(runtime["cycles"] == int(cycles) and b"Illegal " not in raw(folder, "dosbox.log"), key)
    patch = read(folder / "patch.json")
    original = read(BASE / "recorded/grid/patch.json")
    for exe in original:
        if exe != menu.INTRO:
            require(patch[exe] == original[exe], (key, exe))
    require(patch[menu.INTRO]["experiment"] == INTRO_HASHES[cup], (key, "cup input"))
    require((folder / "DRIVER.SER.gz").is_file(), (key, "missing driver frame"))
    menu.verify_case(folder, tables, course)
    row = tables["summary"].pop()
    if course.laps == 4:
        row.insert(11, "")
    require(len(row) == 21, key)
    city = COURSES[cup][0]
    tables["summary"].append([key, name, course.level, city, course.laps, *row[2:-2],
                              menu.label(row[-5]), menu.label(row[-4]), *row[-2:]])
    tables["selection"].append([key, cfg[57], f"boot-{cfg[57]}-{cup}", course.credits,
                                hex(cup * 256), {1: "right", 2: "right right", 3: "left"}[cup],
                                course.grid_sha, digest(cfg), INTRO_HASHES[cup]])
    return cup


def verify(root, out, compare=False):
    tables = {name: [] for name in COLUMNS}
    seen = {check_run(report.parent, tables)
            for report in sorted((root / "recorded").glob("*/report.json"))}
    require(seen == set(CUPS), ("missing cup", set(CUPS) - seen))
    out.mkdir(exist_ok=True, parents=True)
    for name, columns in COLUMNS.items():
        write(out, name, columns.split(), tables[name])
        if compare:
            require((out / (name + ".csv")).read_bytes() ==
                    (root / "catalog" / (name + ".csv")).read_bytes(), name)
    print("PASS", len(tables["summary"]), "races,", len(tables["splits"]), "laps,",
          len(tables["scores"]), "GOV rows,", len(tables["images"]), "images")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", type=Path, help="generate catalogs in a capture directory")
    args = parser.parse_args()
    require(__debug__, "enable assertions")
    if args.write:
        verify(args.write, args.write / "catalog")
    else:
        with tempfile.TemporaryDirectory() as tmp:
            verify(HERE, Path(tmp), compare=True)
