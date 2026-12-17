"""Bind each AVI frame to a VGA capture by exact RGB, preserve both clocks and lossless PCM."""
from concurrent.futures import ThreadPoolExecutor
import gzip
import json
from pathlib import Path
import subprocess
import sys

from capture_audio import CASES, digest, require


def pcm(path):
    return subprocess.check_output(["ffmpeg","-v","error","-i",path,"-map","0:a","-f","s16le","-"])


def pack(root,case):
    work = root/("00-"+case)
    folder = root/"recorded"/work.name
    avi, = (work/"capture").glob("*.avi")
    info = json.loads(subprocess.check_output(["ffprobe","-v","error","-show_streams","-of","json",avi]))
    video, audio = info["streams"]
    require((video["width"],video["height"],video["codec_name"]) == (320,200,"zmbv"),case)
    require((audio["codec_name"],audio["channels"],audio["sample_rate"]) == ("pcm_s16le",2,"48000"),case)
    require(float(video["start_time"]) == float(audio["start_time"]) == 0,case)
    flac = folder/"race.flac"
    subprocess.run(["ffmpeg","-v","error","-y","-i",avi,"-map","0:a","-c:a","flac",flac],check=True)
    sound = pcm(avi)
    require(sound == pcm(flac), "lossless PCM")
    lines = subprocess.check_output(["ffmpeg","-v","error","-i",avi,"-map","0:v","-pix_fmt","rgb24",
                                     "-fps_mode","passthrough","-f","framehash","-hash","sha256","-"])
    hashes = bytearray()
    for line in lines.decode().splitlines():
        if line.startswith("#"):
            continue
        _,_,index,_,size,sha = line.split(",")
        require(int(index) == len(hashes)//32 and int(size) == 192000,case)
        hashes.extend(bytes.fromhex(sha))
    require(len(hashes)==32*int(video["nb_frames"]),case)
    (folder/"rgb24.sha256.gz").write_bytes(gzip.compress(hashes,mtime=0))
    meta = dict(avi_sha256=digest(avi.read_bytes()), rate=video["avg_frame_rate"], frames=len(hashes)//32,
                video_sha256=digest(hashes), samples=len(sound)//4, pcm_sha256=digest(sound),
                source=audio["codec_name"], channels=2, hz=48000, start=0)
    (folder/"capture.json").write_text(json.dumps(meta,indent=2)+"\n")
    print(case,meta["frames"],meta["samples"],flush=True)


if __name__ == "__main__":
    with ThreadPoolExecutor(3) as pool:
        list(pool.map(lambda name:pack(Path(sys.argv[1]),name),CASES))
