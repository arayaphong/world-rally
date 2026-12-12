"""Replay Scotland's sky in the first and settled grid frames. Run with the Python standard library."""
import argparse
import gzip
import hashlib
import json
from pathlib import Path
import struct

HERE = Path(__file__).resolve().parent
EVIDENCE = HERE.parent
WIDTH = 320
PIXELS = WIDTH * 200


def digest(value):
    return hashlib.sha256(value).hexdigest()


def record(directory, index_name, dump_name, key, **criteria):
    index = json.loads((directory / index_name).read_text())
    match = next(entry for entry in index[key] if all(entry[k] == v for k, v in criteria.items()))
    offset = match["offset"]
    raw = gzip.decompress((directory / dump_name).read_bytes())[offset:offset + match["bytes"]]
    assert digest(raw) == match["sha256"]
    return raw


def shift(row, x):
    x %= WIDTH
    return row[-x:] + row[:-x]


def source_row(screen_y, origin_y):
    row = min(max(screen_y - origin_y, 0), 99)
    return 800 + WIDTH * row


def paint(front, back, y, fg_x, fg_y, bg_x, bg_y, *, linear_background=False):
    fg_pos = source_row(y, fg_y)
    fg_row = shift(front[fg_pos:fg_pos + WIDTH], fg_x)
    bg_pos = source_row(y, bg_y)
    if linear_background:
        # First call to road_draw_sky has a positive background origin. Its source
        # starts bg_x bytes before the current row, including the pre-pixel data on row 0.
        bg_row = back[bg_pos - bg_x:bg_pos - bg_x + WIDTH]
    else:
        bg_row = shift(back[bg_pos:bg_pos + WIDTH], bg_x)
    assert len(fg_row) == len(bg_row) == WIDTH
    return bytes(f or b for f, b in zip(fg_row, bg_row))


def frame_one():
    raw = record(EVIDENCE / "2026-12-08-road-ground-render-c", "ground-render-capture-index.json",
                 "ground-render-captures.bin.gz", "captures", suite="acceptance-1", case="ready")
    row_table = list(struct.iter_unpack("<5HhH", raw[64:64 + 199 * 14]))
    # First record is road row table + edges. Full-frame records follow in capture order.
    stage = 64 + 199 * 14 + struct.unpack_from("<I", raw, 52)[0] + (64 + PIXELS)
    meta = struct.unpack_from("<16i", raw, stage)
    assert meta[:4] == (3, 1, 1, 1)
    sky = raw[stage + 64:stage + 64 + PIXELS]
    visible = [y for y, row in enumerate(row_table) if row[0] == 0xffff]
    return sky, visible, meta[9:13]


def frame_sixty_four():
    raw = record(EVIDENCE / "2026-12-08-road-render-inventory", "render-capture-index.json",
                 "render-captures.bin.gz", "frames", mode=1, scene_frame=64)
    header = struct.Struct("<4Ii8I8I")
    assert header.unpack_from(raw)[:3] == (1, 64, 1)
    return raw[header.size:header.size + PIXELS]


def reference_offsets(sky, front, back):
    # Row 94 is background only. Solve with the full row at all legal source rows and shifts.
    y = 94
    observed = sky[y*WIDTH:(y+1)*WIDTH]
    back_matches = []
    for row in range(100):
        tex = back[800+row*WIDTH:800+(row+1)*WIDTH]
        for x in range(WIDTH):
            if shift(tex, x) == observed:
                back_matches.append((x, y - row))
    assert len(back_matches) == 1, back_matches
    back_x, back_y = back_matches[0]
    # Row 104 has a distinctive opaque foreground run. Also verify all 105 rows after solving.
    y = 104
    observed = sky[y*WIDTH:(y+1)*WIDTH]
    bg_start = source_row(y, back_y)
    bg_row = shift(back[bg_start:bg_start+WIDTH], back_x)
    different = [x for x in range(WIDTH) if observed[x] != bg_row[x]]
    front_matches = []
    for row in range(100):
        tex = front[800+row*WIDTH:800+(row+1)*WIDTH]
        for x in range(WIDTH):
            if not all(tex[(p-x) % WIDTH] == observed[p] for p in different):
                continue
            fg_row = shift(tex, x)
            if bytes(f or b for f, b in zip(fg_row, bg_row)) == observed:
                front_matches.append((x, y - row))
    assert len(front_matches) == 1, front_matches
    return (*front_matches[0], back_x, back_y)


def mismatch_count(sky, visible, front, back, offsets, **settings):
    count = 0
    for y in visible:
        expected = sky[y*WIDTH:(y+1)*WIDTH]
        actual = paint(front, back, y, *offsets, **settings)
        count += sum(a != b for a, b in zip(expected, actual))
    return count


def run(game):
    backdir = game / "wrf/BACK"
    front, back, blox = [(backdir / name).read_bytes() for name in ("SKY00AP1.RAW", "SKY00AP2.RAW", "BLOX00.RAW")]
    assert len(front) == len(back) == 800 + 320 * 100
    # Native DAC8 replication followed by reduction to DAC6.
    dac = bytes(((c & 0xfc) | (c >> 6)) >> 2 for c in blox[32:800])
    palette_index = EVIDENCE / "2026-12-08-road-palette-c/capture-index.json"
    events = json.loads(palette_index.read_text())["race"]["finish"]["events"]
    steady = {event["name"]: event["dac_sha256"] for event in events if event["name"] in ("ready", "driving")}
    assert set(steady.values()) == {digest(dac)}

    native = (0, 40, 0, 46)
    first, visible, first_xy = frame_one()
    assert visible == list(range(112))
    settled = frame_sixty_four()
    settled_xy = reference_offsets(settled, front, back)
    prefix = back[800-first_xy[2]:800]
    assert all(first[y*WIDTH:y*WIDTH+len(prefix)] == prefix for y in range(47))
    first_replay = (0, first_xy[1], first_xy[2], first_xy[3])
    first_errors = mismatch_count(first, visible, front, back, first_replay, linear_background=True)
    settled_errors = mismatch_count(settled, range(105), front, back, settled_xy)
    assert first_errors == settled_errors == 0

    return {
        "input_sha256": {"SKY00AP1.RAW": digest(front), "SKY00AP2.RAW": digest(back), "BLOX00.RAW": digest(blox)},
        "native_dac6_sha256": digest(dac), "dac_sum": sum(dac), "dosbox_dac6_sha256": steady,
        "native_ready_offsets_front_xy_then_back_xy": native,
        "first_sky_frame_1": {
            "visible_rows": [visible[0], visible[-1]], "pixels": len(visible)*WIDTH,
            "region_sha256": digest(first[:len(visible)*WIDTH]), "recorded_scroll_xy": first_xy,
            "native_differing_indices": mismatch_count(first, visible, front, back, native),
            "differing_native_upper_47_rows": mismatch_count(first, range(47), front, back, native),
            "ordinary_wrap_at_recorded_scroll_differing_indices": mismatch_count(first, visible, front, back, first_xy),
            "original_first_call_reconstruction_differing_indices": first_errors,
            "background_read_start_file_offset": 800 - len(prefix), "background_preimage_bytes_per_top_row": len(prefix),
            "repeated_top_rows": 47, "effective_front_x": first_replay[0]},
        "settled_grid_sky_frame_64": {
            "visible_rows_tested": [0, 104], "pixels_tested": 105*WIDTH,
            "region_sha256": digest(settled[:105*WIDTH]), "matched_front_xy_then_back_xy": settled_xy,
            "native_differing_indices": mismatch_count(settled, range(105), front, back, native),
            "differing_indices_after_repositioning": settled_errors}}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("game_root", nargs="?", type=Path, default=HERE.parents[2],
                        help="install root containing wrf/BACK, default repository root")
    print(json.dumps(run(parser.parse_args().game_root.resolve()), indent=2))
