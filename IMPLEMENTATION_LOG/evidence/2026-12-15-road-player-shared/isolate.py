"""Replay the car pair then separate the moving object and nearby fixed contact."""
from argparse import Namespace
from hunt import HERE,grid,inventory,MATRIX,require,contacts,new_cli
from events import pairs,struct,probe,field,prepare,execute,car_at
from rivals import capture

FRAME=324
HIT='13-b318-6'
MISS='13-b318-5'
ROOT=HERE/'recorded/pace'
def layout():
    objs={o.key:o for o in inventory(MATRIX/'grids')['13']}
    return objs['LEVEL13-075-M00032'],objs['LEVEL13-075-F03544']

def pair_data():
    for name in (HIT,MISS):
        [(before,after)]=[(a,z) for f,a,z in pairs(ROOT/name) if f==FRAME]
        yield None,name,FRAME,before,after

def samples():
    m,s=layout()
    require(m.row==s.row==75 and m.local==s.local==0 and m.heights==s.heights,'placements')
    for _,name,f,before,after in pair_data():
        variants=['both','moving','fixed','empty']
        if name==HIT:
            variants+=['player','rival','reverse','player_recover','rival_recover','at_end','past_end']
        for mode in variants:
            moving=mode not in ('fixed','empty')
            fixed=mode in ('both','fixed')
            # Use row 1 with the original five heights. Both cars start in the preceding row.
            blob=bytearray(probe.fixture(heights=m.heights,descriptors={0:m.descriptor,3:s.descriptor},
                objects={0:probe.MOVING.pack(0,m.side,m.z,64,*m.rest)} if moving else {},
                rows={1:((3,s.side,s.z,0),) if fixed else (),3:()}))
            for j in range(8):
                at=len(blob)-(8-j)*328
                struct.pack_into('<I',blob,at+0xd0,probe.RECOVER)
                if j not in (0,6) or (j==0 and mode=='rival') or (j==6 and mode=='player'):
                    continue
                car=bytearray(car_at(after,6-j if mode=='reverse' else j))
                distance=field(car,'distance')-4800+64
                if j==0 and mode in ('at_end','past_end'):
                    distance=64+int(mode=='past_end')
                if (j==0 and mode=='player_recover') or (j==6 and mode=='rival_recover'):
                    struct.pack_into('<I',car,0xd0,field(car,'previous')|probe.RECOVER)
                struct.pack_into('<I',car,0x24,distance)
                struct.pack_into('<i',car,0x110,-1)
                blob[at:at+328]=car
            yield name,mode,bytes(blob)

if __name__=='__main__':
    args=new_cli(__doc__).parse_args()
    def stage(name):
        return Namespace(game=args.game,dosbox=args.dosbox,output=args.output/name)
    capture(stage('cars'),[('pairs',list(pair_data()))])
    task=stage('objects')
    execute(task,*prepare(task),'cases',b''.join(data for _,_,data in samples()))
