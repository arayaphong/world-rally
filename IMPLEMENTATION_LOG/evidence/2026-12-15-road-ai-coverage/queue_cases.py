"""Exercise the DOS opponent update directly on the original ROAD entry in each loaded course."""
from concurrent.futures import ThreadPoolExecutor
from dataclasses import replace
import gzip
from hashlib import sha256
import struct
from drive import options, inputs, grid
import check_road_opponent_update_dosbox as op


def cases(n):
    course = int(n[0])*256+int(n[1])

    def scenario(name, gap, index, k=0, **changes):
        # Rotate car identities independently of the player's place.
        order = [1+(k//7+j) % 7 for j in range(7)]
        at = 1+k % 7
        order.insert(at, 0)
        progress = [18500-i*100-(gap-100 if i >= at else 0) for i in range(8)]
        case = op.Case(name, humans=(0,), course=course, rank=tuple(order), scores=tuple(progress),
                       delta=35, delay=0, index=index, steps=3)
        return replace(case, **changes)

    for g, gap in enumerate((128, 255, 256, 640)):
        for i in range(19):
            yield scenario(f"gap-{gap}-slot-{i:02}", gap, (i-1) % 19, g*19+i), 0
    for value in range(16):
        yield scenario(f"seed-{value:02}", 200, -1, elapsed=0x30+value), 0
    for gap in (127, 641):
        yield scenario(f"outside-{gap}", gap, 18), 0
    for key, changes in [
        ("leader", dict(rank=tuple(range(8)))),
        ("finished", dict(finished=1)), ("other-finish", dict(finished=2)),
        ("latched", dict(delay=40, pending=1)), ("waiting", dict(delay=40)),
        ("expire-and-requeue", dict(timer=34, target=7, command=5)),
        ("zero-and-requeue", dict(timer=35, target=7, command=5)),
        ("positive-and-requeue", dict(timer=36, target=7, command=5)),
        ("same-car-requeue", dict(timer=0, target=1, command=5)),
        ("deliver-after-finish", dict(timer=0, target=7, command=5, finished=1, delay=40)),
    ]:
        yield scenario(key, 256, 18, **changes), 0
    for cooldown in (-1, 1, 48):
        yield scenario(f"cooldown-{cooldown}", 200, 18), cooldown


def set_cooldown(data, value):
    if not value:
        return data
    data = bytearray(data)
    struct.pack_into("<i", data, len(data)-7*op.CAR_BYTES+0x10c, value)
    return bytes(data)


def batch(n):
    return b"".join(set_cooldown(op.inputs(case), cd) for case, cd in cases(n))


def check(n, data, image, rows):
    offset = 0
    results = []
    for case, cooldown in cases(n):
        expected = b"".join(set_cooldown(row, cooldown) for row in op.expected_steps(case, image, rows))
        actual = data[offset:offset+len(expected)]
        if actual != expected:
            at = next((i for i, (a,b) in enumerate(zip(actual, expected)) if a != b), len(actual))
            raise ValueError((n, case.name, offset, at, actual[at:at+8].hex(), expected[at:at+8].hex()))
        events = [op.EVENT.unpack_from(actual, k*op.OUTPUT_BYTES) for k in range(case.steps)]
        delay, pending, index, timer, target, cmd, _ = events[0]
        place = case.rank.index(0)
        gap = case.scores[place-1]-case.scores[place] if place else ""
        results.append([n, case.name, place+1, gap, cooldown, delay, pending, index, cmd,
                        (target-op.CAR_TABLE)//op.CAR_BYTES, *[op.signed(e[3]) for e in events],
                        offset, sha256(actual).hexdigest(), "PASS"])
        offset += len(expected)
    if offset != len(data):
        raise ValueError((n, offset, len(data)))
    return results


def fixture(road, output):
    # Keep the elapsed field constant across the three calls, including DOS file I/O between them.
    source = op.TESTS / "road_opponent_update_probe.S"
    text = source.read_text()
    before = ".Lstep:\n    call opponent_update_entry"
    if text.count(before) != 1:
        raise ValueError(before)
    local = output / source.name
    local.write_text(text.replace(before, """.Lstep:
    pushfd
    cli
    mov eax, [ebx + input + 8]
    mov [ebx + 0x6805c], eax
    call opponent_update_entry
    popfd"""))
    original = op.assemble
    op.assemble = lambda src, *a, **kw: original(local, *a, **kw)
    try:
        return op.fixture(road, output, False)
    finally:
        op.assemble = original


def main():
    parser = options()
    parser.add_argument("--unlocked", action="store_true", help="diagnose elapsed-time drift between calls")
    args = parser.parse_args()
    tracks, _, state = inputs()
    args.output.mkdir(parents=True)
    road = args.game / "WorldRal/ROAD.EXE"
    if op.digest(road) != op.ROAD_SHA256:
        raise ValueError("unexpected DOS executable")
    image = op.load_le(road.read_bytes()).image
    if args.unlocked:
        binary, patch = op.fixture(road, args.output, False)
    else:
        binary, patch = fixture(road, args.output)
    launcher, _ = op.build([op.TESTS / "road_replay_probe.c"])
    archive = args.output / "matrix"
    archive.mkdir()
    grid.track.write_json(archive / "probe-binary.json", dict(source=op.ROAD_SHA256, patch=patch,
                          dosbox=op.digest(args.dosbox), binary=sha256(binary).hexdigest()))

    def run(n):
        ready = bytearray(state)
        struct.pack_into("<I", ready, 0xc7, ~(int(n[0])*256+int(n[1])) & op.MASK)
        work, dest = args.output / n, archive / n
        status = op.run_case(args.game, args.dosbox, work, binary, launcher, ready, False,
                             fixture_files=(("OPPTEST.IN", batch(n)),))
        dest.mkdir()
        hashes = {}
        for key in ("OPPTEST.IN", "OPPTEST.OUT", "STATE.BIN", "dosbox.log"):
            if (work / key).exists():
                data = (work / key).read_bytes()
                hashes[key] = sha256(data).hexdigest()
                (dest / (key+".gz")).write_bytes(gzip.compress(data, mtime=0))
        grid.track.write_json(dest / "report.json", dict(status=status, hashes=hashes))
        if (status["dos_child_exit"] != 0 or status["dosbox_exit"] != 0 or status["illegal_access"]
                or status["road_sha256"] != sha256(binary).hexdigest()):
            raise ValueError((n, status))
        table = check(n, (work / "OPPTEST.OUT").read_bytes(), image, len(tracks[n]))
        print(n, len(table), "passed", flush=True)

    with ThreadPoolExecutor(args.jobs) as pool:
        list(pool.map(run, args.courses or sorted(tracks)))


if __name__ == "__main__":
    main()
