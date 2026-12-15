"""Drive from the grid with the same frame tick counts. No control, car or object state injection."""
from search import HERE,build,grid,verify,raw,digest,require,new_cli,struct,gzip,ThreadPoolExecutor
from argparse import Namespace


def clocked(args,folder,out):
    out.mkdir()
    ticks=bytes(r['delta'] for r in grid.live.parse(raw(folder,'BONUS.OUT')))
    original=grid.live.make_experiment
    def attach(*a,**kw):
        src=out/'live_bonus_probe.S'
        code=src.read_text()
        require(code.count('    call original_contact')==1,src)
        src.write_text(code.replace('    call original_contact','    call .Lsync_elapsed\n    call original_contact'))
        with src.open('a') as stream:
            stream.write('\n.equ RECORDED_FRAMES,'+str(len(ticks))+'\n')
            stream.write((HERE/'clock.S').read_text().replace('tick_values:', 'tick_values: .byte '+','.join(map(str,ticks))))
            elapsed=[str(r['random']) for r in grid.live.parse(raw(folder,'BONUS.OUT'))]
            stream.write('.balign 4\nelapsed_values: .long '+','.join(elapsed)+'\n')
        kw['extra_hooks']+=((0x64664,'e8eb4effff','replay_ticks'),)
        kw['extra_targets']['original_start']=0x59554
        return original(*a,**kw)
    grid.live.make_experiment=attach
    try:
        return build(Namespace(output=out,game=args.game),True)
    finally:
        grid.live.make_experiment=original


def main():
    parser=new_cli(__doc__)
    parser.add_argument('--one',action='store_true')
    args=parser.parse_args()
    args.output.mkdir(parents=True)
    folders=[p.parent for p in sorted((HERE/'recorded').glob('*/*/double.png'))]
    if args.one:folders=folders[:1]
    setup,_=grid.live.build([grid.live.TESTS/'road_replay_probe.c'])
    jobs=[]
    for f in folders:
        out=args.output/f.name
        binary,manifest=clocked(args,f,out)
        jobs.append((f,out,binary,manifest))
    def run(job):
        f,out,binary,manifest=job
        config=grid.live.CONFIG.unpack(raw(f,'DRIVE.IN'))
        work=out/'dosbox'
        status=grid.live.run(args.game,args.dosbox,work,binary,setup,raw(f,'STATE.BIN'),config,
              timeout=90,memory=32,fixture_files=(('ROUTE.IN',raw(f,'ROUTE.IN')),),protected_cycles=60000)
        record=args.output/'results'/f.name
        record.mkdir(parents=True)
        checks={}
        for key in ('HITS.OUT','RIVALS.OUT','DETAIL.OUT','BONUS.OUT','DOUBLE.VGA','dosbox.log'):
            if not (work/key).exists():continue
            data=(work/key).read_bytes()
            ref=raw(f,key)
            checks[key]=dict(bytes=len(data),sha256=digest(data),same=data==ref)
            (record/(key+'.gz')).write_bytes(gzip.compress(data,mtime=0))
        grid.track.write_json(record/'report.json',dict(status=status,binary=manifest,checks=checks))
        print(f.name,status,sorted(k for k,v in checks.items() if v['same']),flush=True)
    with ThreadPoolExecutor(5) as pool:
        list(pool.map(run,jobs))

if __name__=='__main__':
    main()
