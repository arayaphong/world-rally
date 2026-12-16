"""Export a saved time range in CSV, inclusive, without starting the game."""
import argparse,csv,sys,struct
from record import HERE,CASES,raw
p=argparse.ArgumentParser()
p.add_argument("case",choices=sorted(set(CASES)-{"keys-7s"}))
p.add_argument("first",type=int,nargs="?",default=1)
p.add_argument("last",type=int,nargs="?",default=16384)
p.add_argument("--counters",action="store_true")
a=p.parse_args()
if a.counters and a.case not in ("start-61","start-62"):
    p.error("the extended record is available for start-61 and start-62")
cols="update phase age scan delta timer scroll_q16 fade1 fade2 text_offset speed enter space escape button joystick"
if a.counters:cols+=" active counter"
stream=csv.writer(sys.stdout,lineterminator="\n")
stream.writerow(cols.split())
folder=HERE/("counters" if a.counters else "recorded")/a.case
for row in struct.iter_unpack("<18I" if a.counters else "<16I",raw(folder,"ROLL.OUT")):
    if a.first<=row[0]<=a.last:stream.writerow(row)
