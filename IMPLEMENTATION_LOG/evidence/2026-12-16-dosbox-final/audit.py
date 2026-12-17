"""Reconcile the DOSBox reference catalogs at item 24. Offline, no game binaries."""
import argparse
import csv
import hashlib
import io
import json
import re
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
E = HERE.parent
LOG = E.parent
BASE = E / "2026-12-16-dosbox-coverage"
ITEMS = """15-road-pause-resume-quit 15-menu-to-finish 15-gov-post-race 16-cup-restart
16-credits 16-rolling 16-bigi-intro 16-logo-intro 16-setup-restart 16-quit-dos
16-attract-cycle 16-rolling-status32 16-rolling-reads 16-road-mixer 16-level32-mixer
16-dosbox-coverage 16-dosbox-coverage 16-menu-cups 16-road-timeout 16-road-hud-events
16-road-audio-events 16-joystick-native 16-road-ai-rare 16-dosbox-final""".split()
SOURCES = {}


def check(condition, context):
    if not condition:
        raise ValueError(context)


def read(path):
    data = path.read_bytes()
    SOURCES[path.relative_to(LOG).as_posix()] = hashlib.sha256(data).hexdigest()
    return data


def rows(path, n=None, status=None):
    records = list(csv.DictReader(io.StringIO(read(path).decode())))
    check(records and (n is None or len(records) == n), (path, len(records)))
    if status:
        check(all(r[status] == "PASS" for r in records), (path, status))
    return records


def unique(records, key="id"):
    result = {r[key]: r for r in records}
    check(len(records) == len(result), ("duplicate", key))
    return result


def suite(i):
    return E / ("2026-12-" + ITEMS[i-1])


def catalog(i, name, n=None, status=None):
    folder = suite(i) if i == 23 else suite(i) / "catalog"
    return rows(folder / (name + ".csv"), n, status)


def total(records, field):
    return sum(int(r[field]) for r in records)


def checklist():
    labels = """พักเกม เล่นต่อ ยอมแพ้ และออก
START ถึง GOV ใน Rookie
คะแนนและทางไปฉากถัดไป
ปลดล็อกถ้วยและเปิดเกมใหม่
ฉากจบและเครดิต
เดโม ROLLING
ฉากเปิด BIGI
FADE และ SPLIT
SETUP และการบันทึก
QUIT และคืน DOS
วงจรเดโมเมื่อปล่อยเมนู
ROLLING คืน 32
ROLLING อ่านเสียงเกินช่วง
ตัวผสมเสียง ROAD ใน Scotland
เกมล้มใน LEVEL32
ตรวจความครอบคลุมรอบแรก
เปลี่ยนปุ่มเร่งและตรวจหลังเปิดใหม่
START ถึง GOV ใน Amateur, Pro-Am, Pro
หมดเวลาตามธรรมชาติใน Scotland
ภาพ HUD และเอฟเฟกต์
เสียงใน Scotland
ขับด้วย Joystick
AI และไอเท็มกรณีหายาก
ตรวจภาพรวมและช่องว่างสุดท้าย""".splitlines()
    result = [["item", "scope", "status", "type", "report_from_log"]]
    check(len(ITEMS) == len(labels) == 24, "list")
    for i, label in enumerate(labels, 1):
        report = LOG / (suite(i).name + ".md")
        check(report.is_file(), report)
        kind = ("native" if i in (17, 22) else "audit" if i in (16, 24)
                else "diagnosis" if 12 <= i <= 15 else "reference")
        result.append([i, label, "DEFERRED" if kind == "native" else "DONE", kind, report.name])
    return result


def baseline():
    for r in rows(BASE / "sources.csv", 118):
        path = E / r["path"]
        read(path)
        check(SOURCES[path.relative_to(LOG).as_posix()] == r["sha256"], path)
    courses = rows(BASE / "courses.csv", 17)
    check(courses.pop()["course"] == "TOTAL", "total")
    check([r["course"] for r in courses] == [f"LEVEL{a}{b}" for a in range(4) for b in range(4)], "courses")
    check(all(int(r["grid_finishes"]) > 0 for r in courses), "grid")
    stages = rows(BASE / "stages.csv", 16)
    check([int(r["stage"]) for r in stages] == list(range(16)), "stages")
    return courses, stages


def transfer(i, runs):
    handoffs = unique(catalog(i, "transfer", len(runs), "dosbox"))
    scores = catalog(i, "scores", len(runs)*8, "dosbox")
    check(set(handoffs) == set(runs), i)
    for key, r in runs.items():
        h = handoffs[key]
        check((h["block_size"], h["road_transition"], h["stages"], h["gov_entry"], h["changed_bytes"],
               h["hisort_code"]) == ("219", "6", "0>11>6", "PASS", "0xCB", r["hisort"]), key)
        board = [s for s in scores if s["id"] == key]
        check(sorted(int(s["place"]) for s in board) == list(range(1,9)) and
              all(s["expected"] == s["visible"] for s in board), (key,"board"))
        player, = [s for s in board if s["player"] == "1"]
        if i == 19:
            check(player["visible"] == "NOT RANKED" and player["ticks"] == r["sent_total"] == "0", key)
        else:
            check((player["place"],player["ticks"],player["best"]) ==
                  (r["place"],r["total"],r["best"]), (key,"player"))
    return handoffs


def menus(stages):
    summary = [["item","run","cup","course","driver","name","laps","place","frames","finish",
                "road_photo_frame","gov_photo_frame","road_png_from_evidence","gov_png_from_evidence"]]
    for i, count in ((2,3),(18,7)):
        runs = unique(catalog(i,"summary",count,"dosbox"))
        handoffs = transfer(i,runs)
        events = catalog(i,"route",12*count)
        images = catalog(i,"images")
        if i == 18:
            trials = rows(suite(i)/"diagnostics/attempts.csv",23)
            check({t["id"] for t in trials if t["accepted"] == "1"} == set(runs), "cup attempts")
        for key,r in runs.items():
            trace = [x for x in events if x["id"] == key]
            check([int(x["sequence"]) for x in trace] == list(range(12)), key)
            for j,stage in enumerate((1,3,4,0,11,6)):
                a,b = trace[2*j:2*j+2]
                name = stages[stage]["program"]
                check(a["event"] == "exec" and int(a["stage"]) == stage and b["event"] == "return"
                      and a["exe"] == b["exe"] == name and b["status"] == "0" and a["bytes"] == b["bytes"] == "219",
                      (key,stage))
                if j:
                    check(trace[2*j-1]["sha256"] == a["sha256"], (key, "handoff",stage))
                if i == 18 and ITEMS[i-1] not in stages[stage]["suites"].split():
                    stages[stage]["suites"] += " " + ITEMS[i-1]
            h = handoffs[key]
            check(trace[8]["sha256"] == h["road_sha256"] and trace[10]["sha256"] == h["hisort_sha256"], key)
            cup = r.get("cup","rookie")
            check({"rookie":"00","amateur":"10","pro-am":"20","pro":"30"}[cup] == r["course"]
                  and (r["driver"],r["name"]) == ("0","AAA"), key)
            paths = []
            for label,frame in (("end",r["last_photo"]),("gov","80")):
                shot, = [x for x in images if x["id"] == key and x["name"] == label]
                path = suite(i)/"recorded"/key/shot["file"]
                data = read(path)
                check(shot["frame"] == frame and data[:8] == b"\x89PNG\r\n\x1a\n"
                      and data[16:24] == bytes.fromhex("00000140000000c8"), (key,label))
                paths.append(path.relative_to(E).as_posix())
            summary.append([i,key,cup,r["course"],r["driver"],r["name"],int(r.get("laps",4)),r["place"],
                            r["frames"],r["finish"],r["last_photo"],80,*paths])
    check(Counter(r[3] for r in summary[1:]) == {"00":3,"10":2,"20":3,"30":2}, "menu runs")
    check(sum(r[6] for r in summary[1:]) == 45, "laps")
    return summary


def timeout():
    trials = rows(suite(19)/"diagnostics/attempts.csv",14)
    runs = unique(catalog(19,"summary",9,"dosbox"))
    check(set(runs) == {r["id"] for r in trials if r["accepted"] == "1"}, "timeout attempts")
    transfer(19,runs)
    check(Counter(t["release_at_lap"] for t in runs.values()) == {"0":3,"1":3,"2":3}, "release")
    for key,t in runs.items():
        check(t["course"] == "00" and int(t["clock_prev"]) < 42000 <= int(t["clock_at_timeout"])
              and t["status"] == "2" and t["gov"] == "NOT RANKED" and t["rank"] == "DNF"
              and t["player_best"] == t["sent_best"] and t["sent_total"] == "0", key)
    return len(runs)


def visual_audio():
    hud = unique(catalog(20,"events",40,"dosbox"))
    capture = unique(catalog(20,"runs",4,"dosbox"),"case")
    older = catalog(20,"laps",24)
    check(total(capture.values(),"road_shots") == len(catalog(20,"pictures",144)), "HUD images")
    new = sum(r["run"] in capture for r in hud.values())
    check(new == 32 and all(r["run"] in set(capture)|{x["run"] for x in older} for r in hud.values()),
          "HUD split")
    sound = unique(catalog(21,"cases",69,"dosbox"))
    mix = unique(catalog(21,"runs",17),"run")
    check({r["run"] for r in sound.values()} == set(mix) and total(mix.values(),"frames") == 14624
          and total(mix.values(),"calls") == 23716, "audio")
    check({a["run"] for a in catalog(21,"anchors",626)} == set(mix), "audio anchors")
    check(all(0 < int(r["active_bins"]) < int(r["bins_10ms"]) for r in catalog(21,"residual",2)), "residual")
    return new,len(hud)-new,len(sound)


def ai():
    grids = unique(catalog(23,"grids",11,"dosbox"),"route")
    natural = catalog(23,"natural",2)
    excluded = catalog(23,"excluded",3)
    live = unique(catalog(23,"live",9,"dosbox"),"case")
    check(not set(grids).intersection(r["route"] for r in excluded), "excluded")
    check({r["route"] for r in natural} == {k for k,v in grids.items() if int(v["queues"])}
          and all(int(r["used"]) == int(r["issued"])+1 for r in natural), "natural")
    check(total(grids.values(),"ai_samples") == 584416 and total(grids.values(),"ai_positive_cd") == 0
          and max(int(r["max_prefix"]) for r in grids.values()) == 212, "AI limits")
    check(set(live) == set("control single4 busy4 retry4 busy7 owner4 cd0 cd1 cd48".split()), "AI cases")
    capacity = unique(catalog(23,"capacity",26,"dosbox"),"case")
    # Compare shared boundaries only. The earlier pool cases use a separate set of car inputs.
    old = json.loads(read(E/"2026-12-14-road-item-followup/pool/report.json"))
    patch = json.loads(read(suite(23)/"pool/patch.json"))
    check(old["reference_sha256"] == patch["reference"] and old["status"]["road_sha256"] == patch["road"],
          "pool versions")
    shared = [["item23_case","old_selector","old_input_objects","added","terminators","canary","comparison"]]
    for x in old["cases"]:
        key = f's{x["selector"]}-n{x["initial_objects"]}-cd0'
        if key not in capacity:
            continue
        r = capacity[key]
        check(int(r["active"])-int(r["input_objects"]) == x["created"] and
              r["terminators"] == (" ".join(map(str,x["terminator_indices"])) or "-") and
              r["canary"] == x["after_pool_canary"] and (r["held"] == "-1") == x["consumed"],key)
        shared.append([key,x["selector"],x["initial_objects"],x["created"],r["terminators"],r["canary"],"MATCH"])
    check(len(shared) == 7, "shared pool edges")
    return Counter(k[:2] for k in grids), Counter(r["route"][:2] for r in natural), shared


def by_course(courses, menu, timeouts, av, grids, queues):
    counts = Counter(x[3] for x in menu[1:])
    fields = list(courses[0]) + ["timeout_19","hud_new_20","hud_reused_20","audio_checks_21",
                                 "ai_grid_runs_23","ai_queue_events_23"]
    data = []
    for r in courses:
        n = r["course"][-2:]
        check(int(r["menu_to_gov"]) == (3 if n == "00" else 0), "historical subset")
        r["menu_to_gov"] = counts[n]
        data.append([r["course"], *map(int,list(r.values())[1:]),
                     *((timeouts,*av) if n == "00" else (0,0,0,0)),grids[n],queues[n]])
    totals = list(map(sum,zip(*(r[1:] for r in data))))
    check(totals == [56,55269,171955,79780,23622,447,1712,17,44925,50,25,23,10,9,32,8,69,11,2],totals)
    return [fields,*data,["TOTAL",*totals]]


def followups():
    index = rows(E/"2026-12-14-game-index/road-followups.csv",44)
    unique(index,"target_le")
    names = read(HERE/"road-notes.txt").decode().splitlines()
    check(len(set(names)) == len(names) == 44,"ROAD note inventory")
    notes = {name:read(LOG/name).decode().splitlines() for name in names}
    def matches(offsets):
        pattern = re.compile(r"(?i)(?<!\w)0x0*(?:"+"|".join(a[2:] for a in offsets.split())+r")(?![0-9a-f])")
        return " ".join(f"{name}#L{i}" for name,lines in notes.items()
                        for i,line in enumerate(lines,1) if pattern.search(line))
    result = [["target_le","sites_le","old_status","old_notes","target_refs_14_16","site_refs_14_16","reference_kind"]]
    for r in index:
        newer = matches(r["target_le"])
        sites = matches(r["sites_le"])
        old = r["notes_mentioning_offset"]
        kind = "TARGET" if newer else "SITE_ONLY" if sites else "OLDER_ONLY" if old else "NO_MATCH"
        result.append([r["target_le"],r["sites_le"],r["review_status"],old,newer,sites,kind])
    return result


def render(records):
    buf = io.StringIO()
    csv.writer(buf,lineterminator="\n").writerows(records)
    return buf.getvalue().encode()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out",type=Path,help="export to a new folder instead of checking the snapshot")
    destination = parser.parse_args().out
    courses, stages = baseline()
    menu = menus(stages)
    grids,queues,shared = ai()
    reports = dict(tasks=checklist(),menu=menu,pool_overlap=shared,road_followups=followups(),
                   courses=by_course(courses,menu,timeout(),visual_audio(),grids,queues),
                   stages=[list(stages[0]),*[list(r.values()) for r in stages]])
    check([s["stage"] for s in stages if s["exec_in_selected_logs"] == "NO"] == ["9","14","15"], "stage gaps")
    reports["sources"] = [["path_from_log","sha256"],*sorted(SOURCES.items())]
    if destination:
        destination.mkdir(parents=True,exist_ok=False)
    for key,records in reports.items():
        data = render(records)
        if destination:
            (destination/(key+".csv")).write_bytes(data)
        else:
            check((HERE/(key+".csv")).read_bytes() == data, f"snapshot mismatch: {key}")
    print("WROTE" if destination else "PASS",len(SOURCES),"sources, 24 tasks, 16 courses, 10 menu races,",
          "9 timeouts, 6 shared pool edges,",dict(Counter(r[-1] for r in reports["road_followups"][1:])))


if __name__ == "__main__":
    main()
