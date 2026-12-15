"""Inspect a recorded grid run. The car and the objects are read before and after the DOS contact call."""
from capture_boxes import FIRST, HERE, grid, Path, inputs, require
from geometry import raw, struct, probe, verify, inventory, MATRIX, contains, rows, write_csv
from drive import field

WIDTH=64+probe.CAR_SIZE
RECORD=8+2*WIDTH


def snapshots(folder):
    data=raw(folder,'BOX.OUT')
    require(len(data)%RECORD==0 and len(data)<256*RECORD,folder)
    for i in range(0,len(data),RECORD):
        frame,ptr=struct.unpack_from('<II',data,i)
        before=data[i+8:i+8+WIDTH]
        after=data[i+8+WIDTH:i+RECORD]
        yield frame,ptr,before[:64],before[64:],after[:64],after[64:]


def peek(folder,verbose=False):
    report=verify.read_json(folder/'report.json')
    start=FIRST[report['case']['course']]
    fixed=grid.track.decode(grid.FIXED_ROW,grid.FIXED_FIELDS,raw(folder,'FIXED.OUT'))
    hits={i['frame']:i for i in fixed}
    summary=[]
    for f,ptr,objs,c,after,r in snapshots(folder):
        d=field(c,'distance')
        if not start-5<=d<=start+36:
            continue
        hit=hits.get(f,{})
        xy=struct.unpack_from('<HhhH',objs)
        if verbose:
            print(f,d,field(c,'lateral'),field(c,'height')>>16,field(c,'speed'),hex(field(c,'flags')),
                  field(c,'surface_state'),xy,hit.get('sprite'),field(c,'bonus'),field(r,'bonus'),
                  hex(field(c,'flags')^field(r,'flags')),ptr,field(r,'last_bonus'))
        summary.append((d-start,field(c,'lateral'),hit.get('sprite','-'),field(c,'bonus'),field(r,'bonus')))
    print(folder.name,report['result']['max_distance'],report['result']['last_frame'],len(summary),summary[:8])


if __name__=='__main__':
    import sys
    for path in sorted(Path(sys.argv[1]).glob('*/report.json')):
        if len(raw(path.parent,"BOX.OUT"))==256*RECORD:
            print(path.parent.name, "BUFFER_FULL")
            continue
        peek(path.parent,len(sys.argv)>2)
