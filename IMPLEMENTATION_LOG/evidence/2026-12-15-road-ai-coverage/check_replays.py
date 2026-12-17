"""Audit replay hashes separately from reference captures. A successful exit alone is insufficient."""
import csv
import gzip
import json
from validate import HERE, grid, inputs, verify, require, raw, sha, READ, WRITE, observe, verify_extra


def check(out):
    diagnostic = HERE / "diagnostics"
    tables = READ(HERE / "origin/tables.json")
    runs = json.loads(gzip.decompress((diagnostic / "runs.json.gz").read_bytes()))
    tracks, targets, state = inputs()
    summary = []
    with (diagnostic / "replays.csv").open() as stream:
        for row in csv.DictReader(stream):
            key = row["run"] + "/" + row["course"]
            result = runs["replays"][key]["report"]
            expected = result["status"] == grid.CLEAN_EXIT and not result["differences"]
            require(expected == (row["identical"] == "PASS"), key)
    with (diagnostic / "drives.csv").open() as stream:
        for row in csv.DictReader(stream):
            key = row["run"] + "/" + row["course"]
            record = runs["drives"][key]
            r = record["report"]
            clean = r["valid"] and r["status"] == grid.CLEAN_EXIT and r["result"]["max_distance"] >= r["case"]["goal"]
            require(bool(clean) == (row["capture"] == "PASS"), key)
    selected = READ(HERE / "selected.json")
    require(sorted(r["course"] for r in selected) == sorted([*tracks, "11-queue"]), "incomplete replays")
    for record in selected:
        n, group = record["course"], record["replay"]
        src = HERE / record["source"] / n
        code = n[:2]
        require(group in ("s60000","sothers","restable","realt38000","realt52000"), group)
        if src.parent.name != "grids":
            verify.verify_binary(src.parent, True)
            reference = verify.read_report(src, state, tracks[code], targets[code])
            verify_extra(src, READ(src/"extra.json"), ["STATE.BIN","AUDIT.OUT","dosbox.log","DRIVE.IN"])
            require(sha(raw(src, "STATE.BIN")) == reference["handoff_sha256"], src)
            require(reference["result"]["max_distance"] >= reference["case"]["goal"], src)
        else:
            reference = READ(src / "report.json")
        key = group+"/"+n
        repeat = runs["replays"][key]
        result = repeat["report"]
        require(result["status"] == grid.CLEAN_EXIT and not result["differences"]
                and "Illegal read" not in repeat["log"] and "Illegal write" not in repeat["log"], key)
        require(result["sync_ai"] and result["cycles"] == 60000 and
                result["binary"]["reference_sha256"] == grid.live.ROAD_SHA256, key)
        require(set(result["checks"]) == set(reference["trace"]) | {"AUDIT.OUT"}, key)
        full = runs["replays"]["full/"+n]
        require(full["report"]["checks"] == result["checks"] and full["report"]["status"] == grid.CLEAN_EXIT
                and full["report"]["binary"] == result["binary"] and not full["report"]["differences"]
                and "Illegal read" not in full["log"] and "Illegal write" not in full["log"], ("full",n))
        for name, digest in result["checks"].items():
            require(sha(raw(src,name)) == digest, (key,name))
        data, events = observe(src, raw(src,"BONUS.OUT"), raw(src,"AUDIT.OUT"), tables, len(tracks[code])*64)
        summary.append([n,record["source"],group,reference["case"]["protected_cycles"],data[1],
                        data[7],data[9],data[11],data[12],len(events),len(result["checks"]),"PASS","UNTESTED"])
    WRITE(out / "replays.csv", ("course source replay original_cycles frames pool_max pickup selector use "
                               "queues matched_files dosbox native").split(),summary)
    drift = diagnostic / "11-drift"
    result = runs["replays"]["timed/11-queue"]["report"]
    for k in ("BONUS.OUT","AUDIT.OUT","AICUE.VGA"):
        require(sha(raw(drift,k)) == result["checks"][k], k)
    _, events = observe(drift, raw(drift,"BONUS.OUT"), raw(drift,"AUDIT.OUT"), tables, len(tracks["11"])*64)
    require(events == [[2827,640,7,11,3,2857,0,-2,2858,62,63,27]], events)
    mismatch = []
    for f in sorted((diagnostic/"unlocked").glob("??/OPPTEST.OUT.gz")):
        n = f.parent.name
        old = raw(f.parent,"OPPTEST.OUT")
        new = raw(HERE/"matrix"/n,"OPPTEST.OUT")
        require(len(old)==len(new), f)
        for offset,(a,b) in enumerate(zip(old,new)):
            if a!=b:
                step, byte = divmod(offset,2780)
                who, field = divmod(byte-156,328)
                require(who>=0 and field==0x35, (n,offset))
                mismatch.append([n,offset,step//3,step%3,who,hex(field),a,b])
    require(len(mismatch)==4, mismatch)
    WRITE(out/"unlocked.csv", "course offset case_zero_based step_zero_based car field before locked".split(), mismatch)
    print("Matched replays",len(summary),"frames",sum(row[4] for row in summary))


if __name__ == "__main__":
    import tempfile
    from pathlib import Path
    with tempfile.TemporaryDirectory() as tmp:
        check(Path(tmp))
        for name in ("replays.csv", "unlocked.csv"):
            require((Path(tmp)/name).read_bytes() == (HERE/"catalog"/name).read_bytes(), name)
