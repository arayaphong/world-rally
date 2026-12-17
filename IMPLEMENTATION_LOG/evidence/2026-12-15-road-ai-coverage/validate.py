"""Rebuild the DOS-only case tables from the recorded bytes. No executable is needed."""
from collections import Counter
from hashlib import sha256
import struct
import sys
import tempfile
from pathlib import Path
from drive import HERE, grid, verify, inputs, start
from replay import raw
import queue_cases as matrix
from history import verify_history, old_events

AUDIT = struct.Struct("<Iiii294s256H")
READ = verify.read_json
WRITE = verify.write_table


def require(test, message):
    if not test:
        raise ValueError(message)


def sha(data):
    return sha256(data).hexdigest()


def verify_extra(f, hashes, required):
    require(set(hashes) == set(required), f)
    for name, value in hashes.items():
        data = raw(f, name)
        require(sha(data) == value, (f, name))
        if name == "dosbox.log":
            require(b"Illegal read" not in data and b"Illegal write" not in data, f)


def matrices(folder, tracks, state, tables, out):
    m = READ(folder / "probe-binary.json")
    require(m["source"] == grid.live.ROAD_SHA256 and m["patch"]["entry"] == "0x5c59a"
            and m["patch"]["edits"][0]["before"] == "e8e67effff", m)
    image = bytearray(0x5cb00)
    image[0x5c574:0x5c59a] = bytes(tables["far"]+tables["near"])
    struct.pack_into("<20I", image, 0x5ca70, *tables["delay"])
    cases = []
    for n in sorted(tracks):
        f = folder / n
        r = READ(f / "report.json")
        require(r["status"] == dict(**grid.CLEAN_EXIT, console="", road_sha256=m["binary"]), f)
        verify_extra(f, r["hashes"], ["OPPTEST.IN", "OPPTEST.OUT", "dosbox.log", "STATE.BIN"])
        ready = bytearray(state)
        struct.pack_into("<I", ready, 0xc7, ~(int(n[0])*256+int(n[1])) & 0xffffffff)
        require(raw(f, "STATE.BIN") == ready and raw(f, "OPPTEST.IN") == matrix.batch(n), f)
        cases.extend(matrix.check(n, raw(f, "OPPTEST.OUT"), image, len(tracks[n])))
    require(len(cases) == 1712, len(cases))
    WRITE(out / "matrix.csv", ("course case place gap cooldown delay pending index command target "
                              "timer1 timer2 timer3 byte_offset sha256 dosbox").split(), cases)
    print(len(cases), "cases with three opponent updates each")


def observe(f, bonus, audit, tables, length):
    rows = grid.live.parse(bonus)
    samples = list(AUDIT.iter_unpack(audit))
    n = f.name[:2]
    delay = tables["delay"][5*int(n[0])+int(n[1])]
    expected = bytes(tables["bonus"]+tables["far"]+tables["near"])
    require(len(rows) == len(samples) and samples[0][1] == delay+6, f)
    pool, pickups, queue = [], [], []
    for i, (r, a) in enumerate(zip(rows, samples)):
        require(i == r["frame"] == a[0] and a[4] == expected, (f, i, "tables"))
        ids = a[5:]
        count = ids.index(65535)
        pool.append(count)
        require([o["id"] for o in r["objects"]] == [k for k in ids[:4] if k != 65535], (f,i,"ids"))
        require(all(c["cooldown"] == -1 for c in r["cars"][1:]), (f,i,"cooldown"))
        car = r["cars"][0]
        require(car["cooldown"] in (-1,0) and all(c["selector"] not in (4,7) for c in r["cars"]), (f,i))
        if r["buttons"] & 32:
            require(i > 0 and rows[i-1]["cars"][0]["selector"] >= 0, (f,i,"unexpected key"))
        if car["selector"] >= 0:
            after = rows[i+1]
            require(car["selector"] == tables["bonus"][r["bonus_index"]] and car["cooldown"] == 0
                    and car["last_bonus"] != rows[i-1]["cars"][0]["last_bonus"]
                    and after["buttons"] & 32 and after["cars"][0]["selector"] == -1, (f,i,"pickup"))
            pickups.append([i, r["bonus_index"], car["selector"], i+1])
        if r["ai_timer"] == 35:
            who = grid.live.slot(r["ai_target"], r["base"])
            prev = rows[i-1]["cars"]
            gap = (prev[who]["lap"]-prev[0]["lap"])*length+prev[who]["distance"]-prev[0]["distance"]
            require(1 <= who <= 7 and samples[i-1][1] <= 0 and a[1:3] == (delay,0)
                    and 128 <= gap <= 640, (f,i,gap))
            cmd = tables["near" if gap < 256 else "far"][a[3]]
            require(cmd == r["ai_item"], (f,i,cmd))
            j = i
            while rows[j]["ai_timer"] >= 0:
                require(rows[j]["cars"][who]["selector"] == -1
                        and not rows[j]["cars"][who]["flags"] & 0x10000, (f,j,"early issue"))
                j += 1
                require(rows[j]["ai_timer"] == rows[j-1]["ai_timer"]-rows[j]["delta"], (f,j))
            sent, used = [rows[t]["cars"][who] for t in (j,j+1)]
            before, after = [s[5:s.index(65535,5)] for s in samples[j:j+2]]
            diff = list((Counter(after)-Counter(before)).elements())
            require(sent["selector"] == cmd and sent["flags"] & 0x10000 and used["selector"] == -1
                    and not used["flags"] & 0x10000 and len(after) == len(before)+1 and len(diff) == 1, (f,i))
            queue.append([i,gap,who,a[3],cmd,j,rows[j-1]["ai_timer"],rows[j]["ai_timer"],j+1,
                          len(before),len(after),diff[0]])
    return ([f.name,len(rows),delay,samples[0][1],samples[-1][1],pool[0],min(pool),max(pool),pool[-1],
             *next(iter(pickups),[""]*4),len(queue)],queue)


def catalog(out):
    tracks, targets, state = inputs()
    tables = READ(HERE / "origin/tables.json")
    require(tables["sha256"] == grid.live.ROAD_SHA256 and tables["template_cooldown_selector"] == [[-1,-1]]*8
            and not any(tables["car_absolute_matches"]+tables["template_absolute_matches"]), "origins")
    old_events(out, tables)
    matrices(HERE / "matrix", tracks, state, tables, out)
    grids = HERE / "grids"
    verify.verify_binary(grids, True)
    cases, events = [], []
    for name in sorted([*tracks, "11-queue"]):
        n, f = name[:2], grids / name
        state0 = start(state, 0 if name=="11-queue" else 1)
        r = verify.read_report(f, state0, tracks[n], targets[n])
        cfg = r["case"]
        require(cfg["course"] == n and r["result"]["max_distance"] >= cfg["goal"], f)
        verify_extra(f, READ(f / "extra.json"), ["STATE.BIN","AUDIT.OUT","dosbox.log","DRIVE.IN"])
        require(sha(raw(f,"STATE.BIN")) == r["handoff_sha256"], f)
        require(grid.live.CONFIG.unpack(raw(f,"DRIVE.IN")) == (2,0,cfg["goal"],900,0,0x7fffffff,
                0x46000,10000,4250,0,0,0,1,len(tracks[n])*64), f)
        data, queued = observe(f, raw(f,"BONUS.OUT"), raw(f,"AUDIT.OUT"), tables, len(tracks[n])*64)
        require(bool(queued) == ("aicue" in r["captures"]) and bool(data[-2]) == ("use" in r["captures"]), f)
        cases.append([*data, cfg["protected_cycles"],r["result"]["max_distance"],"PASS"])
        events.extend([[name,*item] for item in queued])
    require(events == [["11-queue",2817,638,7,12,0,2846,0,-1,2847,62,63,18]], events)
    WRITE(out / "grids.csv", ("course frames delay initial_delay end_delay pool_start pool_min pool_max pool_end "
                             "pickup index selector use queues cycles distance dosbox").split(), cases)
    WRITE(out / "queues.csv", ("course frame gap_previous target index command issued timer_before timer_after "
                              "used before after added_id").split(), events)
    print(len(cases), "drives", sum(c[1] for c in cases), "frames", events)


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as tmp:
        target = HERE / "catalog" if sys.argv[1:] == ["--write"] else Path(tmp)
        target.mkdir(exist_ok=True)
        catalog(target)
        for f in target.glob("*.csv"):
            require(f.read_bytes() == (HERE / "catalog" / f.name).read_bytes(), f)
    verify_history()
