"""Count distinct earlier valid DOS grid samples, with a stable input list for verification."""
from collections import Counter
import csv
from drive import HERE, grid, verify
import gzip
from hashlib import sha256
import struct
import sys

# Keep the per-frame 20-word header separate from the 8 car samples.
VALUES = struct.Struct("<80x" + "20xii44x"*8 + "128x")
HEADER = struct.Struct("<I12xII52xI")
FIELDS = "file,sha256,course,frames,ai_samples,ai_positive,player_positive,ai_4,ai_7,player_4,player_7,ai_queued".split(",")


def candidates():
    for folder in sorted(HERE.parent.glob("2026-12-15-road-*")):
        if folder != HERE:
            yield from sorted(folder.rglob("BONUS.OUT.gz"))


def results(files, strict):
    seen = set()
    for path in files:
        report = path.parent / "report.json"
        if not report.exists() and not strict:
            continue
        r = verify.read_json(report)
        n = r.get("case", {}).get("course")
        if not (n and r.get("valid") and r.get("status") == grid.CLEAN_EXIT):
            if strict:
                raise ValueError(path)
            continue
        data = gzip.decompress(path.read_bytes())
        digest = sha256(data).hexdigest()
        if digest in seen:
            continue
        if r["trace"]["BONUS.OUT"] != dict(bytes=len(data), sha256=digest):
            raise ValueError(path)
        ai, player = Counter(), Counter()
        ai_cd = human_cd = queued = 0
        for k, values in enumerate(VALUES.iter_unpack(data)):
            pos = k*VALUES.size
            if HEADER.unpack_from(data, pos) != (k, 0, 0xffffffff, 0xffffffff):
                raise ValueError((path, k))
            player[values[0]] += 1
            ai.update(values[2::2])
            ai_cd += sum(v > 0 for v in values[3::2])
            human_cd += values[1] > 0
            queued += struct.unpack_from("<i", data, pos+68)[0] == 35
        seen.add(digest)
        yield [str(path.relative_to(HERE.parent)), digest, n, len(data)//VALUES.size, ai.total(), ai_cd,
               human_cd, ai[4], ai[7], player[4], player[7], queued]


def verify_history():
    with (HERE / "history.csv").open() as f:
        header, *rows = csv.reader(f)
    files = [HERE.parent / r[0] for r in rows]
    if header != FIELDS or rows != [list(map(str, row)) for row in results(files, True)]:
        raise ValueError("archive changed")
    print("Archived runs", len(rows), "courses", len({r[2] for r in rows}),
          dict(zip(FIELDS[3:], map(sum, zip(*(list(map(int,r[3:])) for r in rows))))))


def old_events(out, tables):
    from replay import raw
    with (HERE / "history.csv").open() as stream:
        sources = [row for row in csv.DictReader(stream) if int(row["ai_queued"])]
    output = []
    for source in sources:
        path = HERE.parent / source["file"]
        rows = grid.live.parse(raw(path.parent,"BONUS.OUT"))
        for i, row in enumerate(rows):
            if row["ai_timer"] != 35:
                continue
            who = grid.live.slot(row["ai_target"],row["base"])
            prev = rows[i-1]["cars"]
            gap = prev[who]["distance"]-prev[0]["distance"]
            command = row["ai_item"]
            index = (row["random"] & 15)+1
            table = tables["near" if gap < 256 else "far"]
            if (prev[who]["lap"] != prev[0]["lap"] or not 128 <= gap <= 640
                or command != table[index] or rows[i-1]["ai_timer"] >= 0):
                raise ValueError((path,i,command,table[index]))
            j = i
            while rows[j]["ai_timer"] >= 0:
                j += 1
                if rows[j]["ai_timer"] != rows[j-1]["ai_timer"]-rows[j]["delta"]:
                    raise ValueError((path,j))
            cars = [t["cars"][who] for t in rows[j-1:j+2]]
            if ([x["selector"] for x in cars] != [-1, command, -1]
                or [bool(x["flags"] & 0x10000) for x in cars] != [False,True,False]
                or any(x["cooldown"] != -1 for x in cars)):
                raise ValueError((path,j))
            output.append([source["file"],i,gap,who,index,command,j,rows[j-1]["ai_timer"],
                           rows[j]["ai_timer"],j+1,"PASS"])
    if len(output) != 12:
        raise ValueError("archived cues")
    verify.write_table(out/"history-events.csv", ("file queued gap_previous target inferred_index command "
                       "issued timer_before timer_after cleared dosbox").split(), output)


if __name__ == "__main__":
    if sys.argv[1:] == ["--collect"]:
        verify.write_table(HERE / "history.csv", FIELDS, list(results(candidates(), False)))
    verify_history()
