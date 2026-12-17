"""Print the inclusive range of game frames from one DOSBox recording."""
from record import HERE,DEMO,MENU,raw
import argparse,csv,sys
parser=argparse.ArgumentParser()
parser.add_argument("case",choices=sorted(p.parent.name for p in HERE.glob("recorded/*/DEMO.OUT.gz")))
parser.add_argument("first",nargs="?",type=int,default=0)
parser.add_argument("last",nargs="?",type=int,default=100000)
parser.add_argument("--scene",choices=("demo","menu","next"),default="demo")
parser.add_argument("--slot",type=int,choices=range(8))
args=parser.parse_args()
stream=csv.writer(sys.stdout,lineterminator="\n")
data=raw(HERE/"recorded"/args.case,args.scene.upper()+".OUT")
if args.scene=="demo":
    stream.writerow(("frame delta elapsed lights incoming scan device fade pause track_end buttons limit notice "
        "exit latch scan_after slot x frac_x speed y frac_y car60 car78 car7c carbc flags card0 total lap_ticks "
        "place car114 lap").split())
    for r in DEMO.iter_unpack(data):
        if args.first<=r[0]<=args.last:
            for i in range(8):
                if args.slot is None or args.slot==i:
                    stream.writerow((*r[:16],i,*r[16+16*i:32+16*i]))
else:
    stream.writerow("update idle delta row fade leaving destination delay phase result marker shade".split())
    for r in MENU.iter_unpack(data):
        if args.first<=r[0]<=args.last:stream.writerow(r)
