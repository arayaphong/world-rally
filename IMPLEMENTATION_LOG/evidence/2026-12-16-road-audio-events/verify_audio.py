"""Check guest commands, VGA-to-AVI alignment and captured stereo output separately."""
import csv
from fractions import Fraction
import gzip
import io
import json
import sys
from zipfile import ZipFile
from pathlib import Path
import struct
import numpy as np
from PIL import Image

from capture_audio import HERE, CASES, CD, MOD, WAV, CFG, samples, program, require, digest
from pack_audio import pcm
sys.path.insert(0,str(HERE.parents[2]/"scripts"))
from verify_no_cd import TemplateSearch, mono_3khz, wave_reference, engine_sample, find_engine

RACE = struct.Struct("<32i2816s11i")
EVENT = struct.Struct("<8i")
# Command, occurrence, visual anchor, search interval relative to that image.
SOUNDS = [(33,0,"0",-3.4,-1.1),(62,0,"0",-.2,.95),(62,1,"1",-.25,.95),
          (62,2,"2",-.25,.95),(63,0,"8",-.15,1.4),(55,0,"5",-.10,1.7),
          (51,0,"d",-.1,1.7),(48,0,"i",-.25,1.6),(47,0,"t",-.1,2.5)]
FIELDS = {
    "cases":"id run trigger expected observed dosbox native",
    "runs":"run cd fx frames calls video_frames samples rate pcm_sha256 median_rms music_anchors engine_ncc",
    "anchors":"run shot road_frame avi_first avi_last matches selected_s rgb_sha256",
    "sounds":"run command label guest_frame channel period shot picture_s matched_s delta_ms ncc fitted_hz",
    "commands":"run frame slot lane command action period channel track",
    "pauses":"run enter resume paused_frames j_s m_s quiet_from_s quiet_to_s before_rms after_rms",
    "music":"run pcm_sample_3k reference_sample_3k ncc",
    "pitch":"run road_frame speed command period channel",
    "residual":"run bins_10ms active_bins max_abs median_rms",
}


def clock_frames(folder, case, report, rows, table):
    meta = json.loads((folder/"capture.json").read_text())
    fps = float(Fraction(meta["rate"]))
    data = gzip.decompress((folder/"rgb24.sha256.gz").read_bytes())
    require(70 < fps < 71 and digest(data)==meta["video_sha256"] and
            len(data)==meta["frames"]*32 and meta["start"]==0,case)
    require((meta["source"],meta["hz"],meta["channels"])==("pcm_s16le",48000,2),case)
    index = {}
    for j in range(meta["frames"]):
        index.setdefault(data[j*32:j*32+32].hex(),[]).append(j)
    labels = {}
    for row in rows:
        for n in (row[2]>>8,row[-1]):
            if n:
                require(chr(n).lower() not in labels,"duplicate label")
                labels[chr(n).lower()] = row[0]
    labels["start"] = 80
    require(labels.keys()==report["frames"].keys(),case)
    times = {}
    z = folder/"frames.zip"
    def fetch(key):
        if not z.exists():
            return (folder/key).read_bytes()
        with ZipFile(z) as bundle:
            return bundle.read(key)
    last_menu = -1
    for name,j in labels.items():
        file = name.upper()+".VGA"
        b = gzip.decompress(fetch(file+".gz"))
        require(len(b)==64768 and digest(b)==report["sha256"][file],file)
        palette = np.frombuffer(b[64000:],dtype="u1").astype(float).reshape(-1,3)
        pixels = np.frombuffer(b[:64000],dtype="u1")
        # Staging uses rounding for AVI. The PNG writer uses bit replication.
        key = digest(np.rint(palette*255/63).astype("u1")[pixels].tobytes())
        info = report["frames"][name]
        with Image.open(io.BytesIO(fetch(name+".png"))) as png:
            colors = palette.astype("u1")
            expected = ((colors<<2)|(colors>>4))[pixels].tobytes()
            require(png.size==(320,200) and png.convert("RGB").tobytes()==expected and
                    digest(expected)==info["rgb_sha256"],(case,name))
        hits = index.get(key,[])
        if hits:
            chosen = hits[0]
            # With a frozen scene J and M can be byte-identical around the menu.
            # Use the first hit in the run after the last paused menu image.
            if name=="m":
                later = [h for h in hits if h>last_menu]
                require(later,(case,"no post-menu frame"))
                chosen = later[0]
            if name=="l":
                last_menu = hits[-1]
            times[name] = chosen/fps
        table.append([case,name,j,hits[0] if hits else "",hits[-1] if hits else "",len(hits),
                      round(times[name],6) if hits else "",key])
    require(set("01285dijmtv")<=times.keys(),(case,"missing AVI anchor",labels.keys()-times.keys()))
    audio = pcm(folder/"race.flac")
    require(digest(audio)==meta["pcm_sha256"] and len(audio)==4*meta["samples"] and
            abs(meta["samples"]/48000 - meta["frames"]/fps)<.10,case)
    return labels,times,np.frombuffer(audio,"<i2").reshape(-1,2),meta


def music(mono,ref):
    # Vote for a common timeline from 300 ms windows using the known track.
    matches = []
    for t in range(12000,45600,600):
        signal = mono[t:t+900]
        if signal.std()<20:
            continue
        lo = t-10800
        scores = TemplateSearch(ref[lo:t-6900],900).scores(signal)
        j = int(scores.argmax())
        if scores[j]>.158:
            matches.append((t,lo+j,float(scores[j])))
    def group(row):
        return [m for m in matches if abs(m[1]-row[1]-.989*(m[0]-row[0]))<105]
    return max((group(row) for row in matches),key=len,default=[])


def match(signal, bank, period, lo, hi):
    # Compare the leading 90 ms at 12 kHz with a small sweep around the MOD period.
    length = 1080
    start = max(0,int(lo*12000))
    region = signal[start:int(hi*12000)+length]
    finder = TemplateSearch(region,length)
    ranks = []
    for hz in np.arange(.998,1.031,.0005)*3546895/period:
        pattern = np.interp(np.arange(length)*hz/12000,np.arange(len(bank)),bank)
        scores = finder.scores(pattern)
        j = int(scores.argmax())
        ranks.append((float(scores[j]),(start+j)/12000,round(hz)))
    return max(ranks)


def verify(root,game,write):
    tables = {k:[] for k in FIELDS}
    manifest = json.loads((root/"recorded/patch.json").read_text())
    require(manifest==json.loads((HERE/"recorded/patch.json").read_text()),"game patch")
    inputs = {key:digest((game/key).read_bytes()) for key in (MOD,WAV,CFG)}
    bank = (game/MOD).read_bytes()
    instruments = {cmd:(label,np.frombuffer(bank[at:at+size],"i1").astype(float))
                   for cmd,at,size,label in samples(bank)}
    ref = wave_reference(game)
    levels = {}

    def test(case, key, trigger, expected, value, passed):
        require(passed,(case,key,expected,value))
        tables["cases"].append([case+"-"+key,case,trigger,expected,value,"PASS","UNTESTED"])

    for case,(song,keep,fx) in CASES.items():
        folder = root/"recorded"/("00-"+case)
        report = json.loads((folder/"report.json").read_text())
        def raw(name):
            return gzip.decompress((folder/(name+".gz")).read_bytes())
        require(report["case"]==case and report["complete"] and report["status"]==0 and
                not report["illegal"] and not report["missing"],case)
        for file,h in report["sha256"].items():
            if not file.endswith(".VGA"):
                require(digest(raw(file))==h,(file,case))
        require(b"Illegal read" not in raw("dosbox.log") and b"Illegal write" not in raw("dosbox.log") and
                raw("STATUS.TXT").strip()==b"0" and raw("STAGES.OUT").hex()=="000001000001" and
                raw("ROAD.OUT")==raw("RALLY.OUT") and len(raw("ROAD.OUT"))==219,case)
        require(raw("PLAN.BIN")==program(case) and digest(raw("STATE.BIN"))==
                "1b4f9352c2c3dff1e33fd8d5ed23ea5624c89455f36c0d381d65124d63d0fe2a",case)
        setup = json.loads(raw("SOURCES.JSN"))
        require(setup==json.loads(gzip.decompress((HERE/"recorded"/folder.name/"SOURCES.JSN.gz").read_bytes()))
                and setup["keep"]==sorted(keep) and setup["song"]==song and setup["level"]==fx and
                {k:v["before"] for k,v in setup["sources"].items()}==inputs,case)
        rows = list(RACE.iter_unpack(raw("PAUSE.OUT")))
        calls = list(EVENT.iter_unpack(raw("SOUND.OUT")))
        require(all(r[0]==j for j,r in enumerate(rows)),case)
        shots,times,a,meta = clock_frames(folder,case,report,rows,tables["anchors"])
        if case in ("mix","long-mix"):
            import wave
            demo = root/("start.wav" if case=="mix" else "pause.wav")
            begin,end = (2,11) if case=="mix" else (16,24)
            segment = a[begin*48000:end*48000].tobytes()
            if write:
                with wave.open(str(demo),"wb") as dst:
                    dst.setparams((2,2,48000,0,"NONE","not compressed"))
                    dst.writeframes(segment)
            with wave.open(str(demo),"rb") as src:
                require(src.getparams()[:3]==(2,2,48000) and src.readframes(src.getnframes())==segment,demo)
        starts = {}
        periods = []
        for frame,kind,offset,lane,cmd,period,channel,track in calls:
            slot,rem = divmod(offset,328)
            require(0<=slot<8 and not rem and lane in (0,8,16) and track==5 and
                    kind in (1,2) and 0<=frame<len(rows) and 0<=channel<8,(case,frame))
            if slot==0:
                if kind==1:
                    require(struct.unpack_from("<H",rows[frame][32],0x124+lane)[0]==cmd,(case,frame,cmd))
                    starts.setdefault(cmd,[]).append((frame,period,channel))
                if cmd==34 and frame<=shots["5"]:
                    periods.append((frame,period))
                    if case=="engine":
                        tables["pitch"].append([case,frame,rows[frame][33],hex(cmd),period,channel])
            if kind==1:
                tables["commands"].append([case,frame,slot,lane,hex(cmd),"start",period,channel,track])
        require([len(starts[n]) for n in (33,62,63,55,51)]==[1,3,1,1,1] and
                starts[55][0][0]==shots["5"] and starts[51][0][0]==shots["d"] and
                rows[shots["d"]][20]&32 and struct.unpack_from("<h",rows[shots["d"]][32],0x118)[0]>0,
                (case,"game event"))
        require(periods[0][1]==330 and periods[-1][1]<130 and rows[shots["5"]][33]>120,case)
        if case=="engine":
            test(case,"period","accelerate to pickup","period falls as HUD speed rises",
                 f"{periods[0][1]} to {periods[-1][1]}",
                 periods[0][1]>periods[-1][1] and rows[periods[0][0]][33]<rows[periods[-1][0]][33])
        mono = mono_3khz(a,48000)
        rms = np.std(mono[:len(mono)//30*30].reshape(-1,30),axis=1)
        levels[case] = round(float(np.median(np.std(mono[12000:45000].reshape(-1,300),axis=1))),2)
        music_hits = music(mono,ref)
        for t,r,score in music_hits:
            tables["music"].append([case,t,r,round(score,5)])
        engine = 0
        if case in ("mix","engine","music","zero","half","cd-half","cd-zero","long-engine","long-mix"):
            try:
                engine = round(find_engine(mono[9000:30000]/32768,engine_sample(game))[0],4)
            except ValueError as exc:
                if "No independent engine waveform match" not in str(exc):
                    raise
            expect_engine = case not in ("music","zero")
            test(case,"motor","accelerate after green","Engine NCC >= 0.77" if expect_engine else
                 "no qualified Engine match",engine,(engine>=.77)==expect_engine)
        tables["runs"].append([case,CD.get(case,255),fx,len(rows),len(calls),meta["frames"],len(a),
                               meta["rate"],meta["pcm_sha256"],levels[case],len(music_hits),engine])
        if case!="cd-half":
            expect_song = song and CD.get(case,255)>0
            test(case,"track","drive from grid","TRACK05 in 10+ windows" if expect_song else
                 "no TRACK05 consensus",len(music_hits),(len(music_hits)>=10)==expect_song)
        if case in ("mix","lights","engine","contact","pickup","use","silent","both-zero"):
            signal = a[:len(a)//4*4].reshape(-1,8).mean(axis=1)
            for cmd,index,name,lo,hi in SOUNDS:
                muted = case in ("silent","both-zero")
                if not muted and cmd not in keep:
                    continue
                frame,period,channel = starts[cmd][index]
                label,sample = instruments[cmd]
                ts = times[name]
                score,at,hz = match(signal,sample,period,ts+lo,ts+hi)
                # Repeated contacts can interrupt one another, so report the group.
                if cmd in (47,48):
                    nearby = [r for r in starts[cmd] if r[0]<=shots["r"]]
                    frame = "/".join(str(r[0]) for r in nearby)
                    channel = "/".join(str(r[2]) for r in nearby)
                tables["sounds"].append([case,hex(cmd),label,frame,channel,period,name,
                                         round(ts,4),round(at,4),round(1000*(at-ts)) if cmd not in (33,47,48) and not muted else "",round(score,4),hz])
                threshold = .28 if case=="mix" else .40 if cmd==51 else .60
                test(case,f"{cmd:02x}-{index+1}",label,"NCC < 0.28" if muted else f"NCC >= {threshold}",
                     round(score,4),score<.28 if muted else score>=threshold)
        enter, resume = shots["j"], shots["m"]
        require(all(r[9] for r in rows[enter:resume]) and not rows[resume][9] and
                not any(enter<=c[0]<resume for c in calls) and resume in [r[0] for r in starts[34]],case)
        if case.startswith("long-"):
            j,m = round(times["j"]*100),round(times["m"]*100)
            spans = np.flatnonzero(np.diff(np.r_[False,rms[j:m+100]<5,False])).reshape(-1,2)
            require(len(spans)>0,(case,"pause gap"))
            left,right = max(spans,key=lambda pair:pair[1]-pair[0])+j
            before = round(float(np.median(rms[j-100:j])))
            after = round(float(np.median(rms[m+65:m+165])))
            tables["pauses"].append([case,enter,resume,resume-enter,j/100,m/100,left/100,right/100,before,after])
            test(case,"pause","ESC to CONTINUE","2+ s near silence bracketed by audio",round((right-left)/100,2),
                 right-left>=200 and min(before,after)>80 and 0<=left-j<=150 and abs(right-m)<100)
        if case in ("silent","both-zero"):
            region = rms[400:3100]
            tables["residual"].append([case,len(region),int(sum(region>25)),int(abs(a[192000:1488000].astype(int)).max()),levels[case]])
            test(case,"floor","muted sources","median below 5 and <10% active bins",
                 levels[case],levels[case]<5 and np.mean(region>25)<.10)
    for key,case,reference in (("fx","half","mix"),("cd","cd-half-only","zero")):
        ratio = round(levels[case]/levels[reference],3)
        test(case,key+"-gain","reduce "+key,"median RMS ratio 0.35 to 0.75",ratio,.35<ratio<.75)
    for name,records in tables.items():
        out = io.StringIO()
        csv.writer(out,lineterminator="\n").writerows([FIELDS[name].split(),*records])
        path = root/"catalog"/(name+".csv")
        if write:
            path.parent.mkdir(exist_ok=True)
            path.write_text(out.getvalue())
        else:
            require(path.read_text()==out.getvalue(),path)
    print("PASS",len(tables["cases"]),"checks,",len(tables["runs"]),"runs,",
          len(tables["anchors"]),"checkpoints. Native UNTESTED")


if __name__=="__main__":
    verify(Path(sys.argv[2]) if len(sys.argv)>2 else HERE,Path(sys.argv[1]),len(sys.argv)>2)
