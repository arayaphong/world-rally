"""Feed the observed pair and the object at impact into original DOS routines in isolation."""
from events import episodes,cases,HERE,prepare,execute,require,new_cli,pairs
from argparse import Namespace
from rivals import capture

def generate(root):
    pair_rows=[]
    blobs=[]
    for folder,frame,ptr,items,p,key in episodes(root):
        before,after=next((a,b) for f,a,b in pairs(folder) if frame==f)
        pair_rows.append((None,folder.name,frame,before,after))
        blobs.extend(data for _,_,data in cases(p,items))
    return pair_rows,b''.join(blobs)

if __name__=='__main__':
    parser=new_cli(__doc__)
    parser.add_argument('--recorded',type=type(HERE),default=HERE/'recorded')
    args=parser.parse_args()
    pair_rows,objects=generate(args.recorded)
    require(pair_rows,'no dual contacts')
    def stage(name):
        return Namespace(game=args.game,dosbox=args.dosbox,output=args.output/name)
    capture(stage('cars'),[('pairs',pair_rows)])
    task=stage('objects')
    execute(task,*prepare(task),'cases',objects)
    print('Recorded',len(pair_rows),'dual contacts and',len(pair_rows)*10,'controls')
