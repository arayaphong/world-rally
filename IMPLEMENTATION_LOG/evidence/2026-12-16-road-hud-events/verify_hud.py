"""Validate the original DOS renderer against the event stream, then compare the saved catalog."""
import argparse
import csv
import io
import struct
import sys
from collections import namedtuple
from pathlib import Path

from capture_hud import HERE, CASES, plan, require, obs
from verify import Frame, car, check_frame, handoff, raw, read, check_image, digest, START_SHA
sys.path.insert(0, str(HERE.parent / "2026-12-16-road-timeout"))
import timeout_clock as clocks

FULL = HERE.parent / "2026-12-15-menu-to-finish"
ROW = struct.Struct("<32i2816s11i")
Hud = namedtuple("Hud", "speed lap limit total ticks best flash final offset notices event")
REFERENCE = HERE / "recorded"
DIGITS = clocks.reference()


def rect(v, x, y, width, height):
    return b"".join(v[i*320+x:i*320+x+width] for i in range(y, y+height))


def mask(v, color, *area):
    return bytes(pixel == color for pixel in rect(v, *area))


def picture(folder, name):
    return raw(folder, name.upper() + ".VGA")


def glyphs():
    # Manually read digits in the accepted captures. Never learn labels from the run under test.
    templates = {}
    for case, name, label in (("boost","0","000"), ("boost","4","029"), ("boost","5","131"),
                              ("boost","f","136"), ("boost","g","146"), ("boost","h","159"),
                              ("boost","t","082"), ("straight","w","017")):
        v = picture(REFERENCE / ("00-" + case), name)
        for i, digit in enumerate(label):
            shape = mask(v, 247, 248+i*16, 176, 16, 16)
            require(templates.setdefault(shape, digit) == digit, (name, digit))
    require(len(templates) == len(set(templates.values())) == 10, "speed templates")
    return templates


def speed(v, templates, bottom):
    # The black border can cut through the last few rows of the digits on impact.
    height = min(16, 24-bottom)
    require(height >= 10, "speed cropped")
    result = ""
    for i in range(3):
        part = mask(v, 247, 248+i*16, 176, 16, height)
        matches = [d for glyph, d in templates.items() if glyph.startswith(part)]
        require(len(matches) == 1, ("speed glyph", i, matches, height))
        result += matches[0]
    return int(result)


def marker(v):
    points = [i for i, color in enumerate(rect(v, 224, 60, 96, 96)) if color == 252]
    require(len(points) == 21, "minimap player")
    return 224+min(i%96 for i in points), 60+min(i//96 for i in points)


def icon(v):
    return rect(v, 150, 9, 20, 20)


def pause_cursor(v, y):
    for dy, width in enumerate((2,4,6,6,4,2)):
        at = (y-3+dy)*320 + 124-width//2
        require(v[at:at+width] == bytes([244]+[245]*(width-2)+[244]), "pause selection")


def indexed(folder, report, name):
    meta = report["frames"][name]
    check_image(folder, name, meta)
    return picture(folder, name)


def validate_case(folder, case, templates, pictures, events, runs, timers):
    report = read(folder / "report.json")
    require(report["complete"] and report["case"] == case and report["course"] == "00" and
            not report["illegal"] and report["status"] == 0 and not report["missing"], folder)
    for name, sha in report["sha256"].items():
        require(digest(raw(folder, name)) == sha, (case, name))
    log = raw(folder, "dosbox.log")
    require(b"Illegal read" not in log and b"Illegal write" not in log and
            raw(folder,"STATUS.TXT").strip() == b"0", case)
    state = bytearray(obs.inputs()[2])
    struct.pack_into("<I", state, 199, 0xffffffff)
    script = plan(case)
    require(state == raw(folder,"STATE.BIN") and script == raw(folder,"PLAN.BIN"), "input")
    frames, hud, shots = [], [], {}
    step = -1
    for values in ROW.iter_unpack(raw(folder, "PAUSE.OUT")):
        r, h = Frame(*values[:33]), Hud(*values[33:])
        j = len(frames)
        if r.step >= 0:
            step += 1
        require((r.frame, r.step, r.command) == (j, step, 0 if step < 0 else
                struct.unpack_from("<H", script, 8+2*step)[0]), (case,j,"command"))
        if j:
            check_frame(case, frames[-1], r)
        frames.append(r)
        hud.append(h)
        for code in (r.command >> 8, h.event):
            if code:
                name = chr(code).lower()
                require(name not in shots, (case, name))
                shots[name] = j
    require(set(shots) == set("0123456789abcdefghijklmnopqrstuvwxyz") and
            report["frames"].keys() == set(shots) | {"start"}, (case, "missing checkpoint"))
    handoff(folder,case,case,state,{"handoff":[]},frames[-1])
    indexed(folder,report,"start")
    require(report["frames"]["start"]["rgb_sha256"] == START_SHA, "return to START")
    runs.append([case, report["cycles"], len(frames),len(shots),report["sha256"]["PAUSE.OUT"],
                 report["frames"]["start"]["rgb_sha256"],"PASS","UNTESTED"])
    images, borders, whites = {}, {}, {}
    for name, j in shots.items():
        images[name] = v = indexed(folder,report,name)
        r, h, previous = frames[j], hud[j], hud[j-1]
        player = car(r,0)
        visible = clocks.read_clocks(v, DIGITS)
        require(visible == list(map(clocks.display, previous[3:6])), (case,name,"clocks", visible))
        borders[name] = bottom = next(i for i in range(200) if any(v[(199-i)*320:(200-i)*320]))
        shown = speed(v, templates, bottom)
        require(shown == previous.speed, (case,name,"speed",shown,previous.speed))
        require(previous.lap in (0,1) and previous.limit == 4 and frames[j-1].hud == 7 and
                mask(v,251,24,83,8,16).count(1) == (58,30)[previous.lap] and
                mask(v,245,269,6,32,32).count(1) == 444, (case,name,"lap or position"))
        whites[name] = rect(v,95,130,130,61).count(127)
        pictures.append([case,name,j,r.step,r.countdown,player.item,player.boost,player.shield,
                         r.pause,hex(player.flags),struct.unpack_from("<i",r.data,0xbc)[0],
                         h.speed,shown,h.total,*visible,previous.lap,previous.limit,frames[j-1].hud+1,
                         *marker(v),digest(icon(v)),whites[name],h.offset,bottom,
                         report["frames"][name]["rgb_sha256"]])
    def expect(code, names, trigger, outcome, condition):
        require(condition, (case, code, names))
        events.append([case+"-"+code,case,trigger," ".join(names),
                       " ".join(str(shots[n]) for n in names),outcome,"PASS","UNTESTED"])

    def player(name):
        return car(frames[shots[name]], 0)

    def slot(name):
        return icon(images[name])

    for name, j in shots.items():
        require((frames[j].buttons if frames[j].updated else 0) ==
                (0 if not frames[j].updated or frames[j].lights > 0 else
                 1 | (4 if frames[j].command & 32 else 0) | (32 if frames[j].command & 16 else 0)),
                (case, name, "steering or action"))
    lamps = [tuple(images[n][320*100+x] for x in (112,144,176,208)) for n in "0123894"]
    expect("lights","0123894","cross 200/130/60/0 and -70 ticks","red, amber, amber, hold, green",
           lamps == [(137,150,150,150),(150,153,150,150),(150,150,153,150),
                     (150,150,153,150)]+[(150,150,150,137)]*3 and
           shots["3"]+1 == shots["8"] == shots["9"]-1 and
           frames[shots["3"]-1].countdown > 0 >= frames[shots["3"]].countdown)
    expect("move","045","accelerate on green","lap 0 to 1, marker moves and speed rises",
           player("0").lap == 0 and player("5").lap == 1 and
           hud[shots["0"]].speed == 0 < hud[shots["4"]].speed < hud[shots["5"]].speed and
           marker(images["0"]) != marker(images["5"]))
    expect("pickup","567","first natural pickup","icon changes two frames after inventory",
           car(frames[shots["5"]-1],0).item == -1 and 0 <= player("5").item <= 5 and
           shots["5"]+1 == shots["6"] == shots["7"]-1 and
           slot("0") == slot("5") == slot("6") != slot("7"))
    if case in ("shield","boost"):
        require(slot("c") == icon(picture(REFERENCE/("00-"+case),"c")), (case,"prepared icon"))

        def timer(n):
            return getattr(player(n),case)

        stop = next(j for j in range(shots["d"]+1,shots["u"]+1)
                    if getattr(car(frames[j],0),case) <= 0)
        previous = getattr(car(frames[stop-1],0),case)
        after = car(frames[stop],0)
        timers.append([case,shots["d"],timer("d"),timer("k"),timer("m"),stop,previous,
                       frames[stop].dt,getattr(after,case),after.speed,hex(after.flags),
                       "cleared early" if previous>frames[stop].dt else "reached zero"])

        expect("use","cdef","press USE once with prepared inventory","slot clears at +2, effect active",
               player("c").item == CASES[case] and player("d").item == -1 and
               slot("c") == slot("d") == slot("e") != slot("f") == slot("0") and
               timer("d") > timer("f") > 0)
        expect("duration","iklmu","pause, resume, keep driving","timer freezes, resumes and later clears",
               timer("i") == timer("k") == timer("l") == timer("m")+1 and timer("u") <= 0)
        if case == "shield":
            expect("flash","fghijklmnxyzwu","shield active","white silhouette alternates with normal car",
                   any(whites[n]>3000 and timer(n)>0 for n in "fghijklmnxyzw") and whites["u"] < 100 and
                   any(whites[n] < 100 and timer(n)>0 for n in "fghixyzw"))
        else:
            expect("speed","cfgh","boost active","speed rises above 140",
                   hud[shots["h"]].speed > 140 > hud[shots["c"]].speed)
    else:
        expect("hold","7cdf","no USE","natural item remains visible",
               slot("7") == slot("c") == slot("d") == slot("f") and
               player("7").item == player("f").item and max(whites.values()) < 100)
    pause_cursor(images["k"],96)
    pause_cursor(images["l"],96)
    pause_cursor(images["v"],128)

    def menu(n):
        return mask(images[n],251,120,90,75,44)
    expect("pause","ijklm","ESC, CONTINUE","selection appears, clocks and cars freeze then restart",
           all(frames[shots[n]].pause == (n in "jkl") for n in "ijklm") and
           player("i").total == player("l").total == player("m").total-1 and
           menu("k") == menu("l") and menu("k").count(1) == 332 and
           not any(menu("m")))
    hit = shots["x"]
    def impulse(n):
        return struct.unpack_from("<i",frames[shots[n]].data,0xbc)[0]

    expect("impact","txyzw","first side contact","impulse, speed loss, bottom border shifts then settles",
           player("t").flags & 0x600000 and not impulse("t") and impulse("x") and not impulse("w")
           and shots["t"] < hit == shots["y"]-1 == shots["z"]-2 < shots["w"]
           and hud[hit].speed < hud[shots["t"]].speed and
           borders["x"] != borders["y"] and borders["w"] == 7)
    expect("exit","v","ESC, UP, ENTER","QUIT selected and START returned",frames[shots["v"]].row == 2)


def race(folder):
    report = read(folder / "report.json")
    data = raw(folder,"RACE.OUT")
    require(digest(data) == report["sha256"]["RACE.OUT"], folder)
    _, end, count = struct.unpack_from("<3i", data)
    rows = list(struct.iter_unpack("<92i", data[12:]))
    require(len(rows) == count and all(r[0] == i for i,r in enumerate(rows)), folder)
    return report, rows, end


def check_laps(events, output):
    folder = FULL / "recorded/c26500"
    report, rows, end = race(folder)
    with (FULL / "catalog/images.csv").open() as f:
        shots = {r["name"]:int(r["frame"]) for r in csv.DictReader(f)
                 if r["id"]=="c26500" and r["point"]=="ROAD"}
    require(shots["end"] == end, "finish frame")
    for lap, title in enumerate(("first lap","best lap flash","best lap restored","FINAL LAP","YOU LOSE!"),1):
        names = [f"{prefix}{lap}" for prefix in ("pre","lap","post","hud")]
        if lap == 5:
            names.append("end")
        cross = shots[names[1]]
        require(rows[cross-1][15] == lap-1 and rows[cross][15] == lap and
                shots[names[0]]+1 == cross == shots[names[2]]-1, title)
        for n in names:
            j = shots[n]
            # PRE is saved before the new flip. LAP/POST/HUD/END are saved after it.
            ref = j if n.startswith("pre") else j-1
            r = rows[ref]
            v = indexed(folder,report,n)
            shown = min(r[15],4)
            rank = r[7]+1
            require(mask(v,251,24,83,8,16).count(1) == (58,30,38,42,41)[shown] and
                    mask(v,245,269,6,32,32).count(1) == {7:353,8:444}[rank], n)
            expected = list(map(clocks.display,r[16:19]))
            if n in ("post2","hud2"):
                require(r[8]>0 and not any(mask(v,245,4,52,64,8)), n)
                expected[2] = "??:??.??"
            require(clocks.read_clocks(v,DIGITS) == expected, (n,expected))
            cue = mask(v,247,80,89,160,25).count(1)
            if n in ("post4","hud4"):
                require(cue == 990 and r[9]>0, n)
            elif n in ("post5","hud5","end"):
                require(cue == 945 and rows[j][6] == 1, n)
            else:
                require(cue < 10, n)
            output.append(["c26500",n,j,ref,shown,rank,*expected,r[8],r[9],cue,report["frames"][n]["rgb_sha256"]])
        events.append([f"lap-{lap}","c26500",f"crossing {lap}"," ".join(names),
                       " ".join(str(shots[n]) for n in names),title,"PASS","UNTESTED"])

    for place, mode in enumerate((2,7,3),1):
        source = f"test{mode}/00"
        folder = obs.race.HERE/"recorded"/source
        report, rows, end = race(folder)
        r = rows[end]
        v = indexed(folder,report,"end")
        require(report["prepared"] == mode and r[6] and r[7] == r[19] == place-1, source)
        cue = mask(v,247,80,89,160,25).count(1)
        require(cue == (856 if place == 1 else 1214) and
                mask(v,252,269,6,32,32).count(1) == (294,415,406)[place-1], source)
        expected = list(map(clocks.display,r[16:19]))
        if place == 3:
            require(r[8]>0 and not any(mask(v,245,4,52,64,8)), source)
            expected[2] = "??:??.??"
        require(clocks.read_clocks(v,DIGITS) == expected and mask(v,251,24,83,8,16).count(1)==41, source)
        output.append([source,"end",end,end,4,place,*expected,r[8],r[9],cue,report["frames"]["end"]["rgb_sha256"]])
        events.append([f"place-{place}",source,"prepared final lap","end",end,
                       "YOU WIN!" if place==1 else "WELL DONE!","PASS","UNTESTED"])


def verify(root, write):
    require(__debug__, "run Python without -O")
    require(read(root/"recorded/patch.json") == read(REFERENCE/"patch.json"), "patch mismatch")
    templates = glyphs()
    pictures, events, runs, laps, timers = [], [], [], [], []
    for case in CASES:
        validate_case(root/"recorded"/("00-"+case),case,templates,pictures,events,runs,timers)
    check_laps(events,laps)
    tables = [
        ("events","id run trigger checkpoints frames expected dosbox native",events),
        ("runs","case cycles trace_frames road_shots trace_sha256 start_rgb_sha256 dosbox native",runs),
        ("pictures","case shot frame step countdown item boost shield pause flags impulse speed_state speed_visible total_state time lap_time best lap limit place map_x map_y icon_sha256 white_pixels offset black_rows rgb_sha256",pictures),
        ("timers","case use_frame initial paused resumed cleared_frame before dt after speed flags observation",timers),
        ("laps","run shot frame state_frame lap place time lap_time best best_timer final_timer yellow_pixels rgb_sha256",laps)]
    for name, header, records in tables:
        path = root/"catalog"/(name+".csv")
        buf = io.StringIO()
        csv.writer(buf,lineterminator="\n").writerows([header.split(), *records])
        if write:
            path.parent.mkdir(exist_ok=True)
            path.write_text(buf.getvalue())
        else:
            require(path.read_text()==buf.getvalue(),path)
    print(f"PASS {len(events)} cases, {sum(r[2] for r in runs)} frames, {len(pictures)} ROAD + "
          f"{len(runs)} START + {len(laps)} earlier VGA checkpoints. Native UNTESTED")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--fresh",type=Path,help="verify new capture and write its catalog")
    mode.add_argument("--catalog",action="store_true",help="rebuild the recorded catalog")
    args = parser.parse_args()
    verify(args.fresh or HERE, bool(args.fresh or args.catalog))
