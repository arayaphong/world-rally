"""Find prior player vs rival candidates and inventory authored moving records."""
from common import *
if __name__=='__main__':
    for n,g in inventory(MATRIX/'grids').items():
        m=[p for p in g if p.rest]
        print(n,len(m),Counter((p.kind,p.descriptor[1]&15,p.sprite) for p in m))
    for root in sys.argv[1:]:
        paths=sorted(Path(root).rglob('BONUS.OUT.gz'))
        contacts=0
        for path in paths:
            data=gzip.decompress(path.read_bytes())
            if not data or len(data)%grid.live.RECORD_SIZE:
                continue
            i=grid.live.FRAME.size+12
            frames=[j for j in range(0,len(data),grid.live.RECORD_SIZE)
                    if struct.unpack_from('<I',data,i+j)[0]&0x4000]
            if frames:
                contacts+=1
                if contacts<=12:
                    r=grid.live.parse(data)[frames[0]//grid.live.RECORD_SIZE]
                    c=r['cars'][0]
                    print(path.parent.name,len(frames),r['frame'],c['distance'],c['lateral'])
        print(Path(root).name,contacts,len(paths))
