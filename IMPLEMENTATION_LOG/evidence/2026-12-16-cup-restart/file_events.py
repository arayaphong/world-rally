"""Check whether a same-value SETUP.CFG was written during the DOSBox run."""
import ctypes,os,struct,tempfile
from pathlib import Path
from contextlib import contextmanager
from profiles import CFG,args,require,profile,launch,raw,play,ThreadPoolExecutor
import persist,restart

OPS={1:"read",2:"modify",4:"attrib",8:"close-rw",16:"close-ro",32:"open"}
HEADER=struct.Struct("iIII")
TRIALS={"boot":"7","wrong":"0","shortcut":"0","cup-pro-loss":"7","cup-win":"0","cup-pro":"f"}

@contextmanager
def monitor(w,assets,log):
    libc=ctypes.CDLL(None,use_errno=True)
    fd=libc.inotify_init1(os.O_NONBLOCK|os.O_CLOEXEC)
    require(fd>=0,"inotify")
    try:
        names={libc.inotify_add_watch(fd,os.fsencode(w/path),sum(OPS)):path for path in assets}
        require(-1 not in names and len(names)==len(assets),"watch")
        def drain():
            while True:
                try:data=os.read(fd,65536)
                except BlockingIOError:return
                if not data:return
                pos=0
                while pos<len(data):
                    wd,mask,_,length=HEADER.unpack_from(data,pos)
                    pos+=HEADER.size+length
                    require(wd in names and not mask&0x4000,"queue overflow")
                    for bit,op in OPS.items():
                        if mask&bit:
                            log.append([names[wd],op])
                            yield names[wd],op
        yield drain
    finally:
        os.close(fd)

def main(a):
    root=a.root
    with tempfile.TemporaryDirectory(dir=root) as tmp:
        menu,variants,results=persist.build(root,Path(tmp)/"build")
        def test(action):
            k=TRIALS[action]
            save=action.startswith("cup-")
            bins=results if save else variants.get(action,menu)
            batch=play.BATCH if save else restart.BATCH
            seed=raw(play.HERE/"recorded"/action,"GOV.IN") if save else None
            log=[]
            ok,chain=launch(root,a.dosbox,"io-"+action,bins,profile(root,k),
                dict(action=action,parent=k,io=log),batch,41000,seed,90,watch=lambda w,assets:monitor(w,assets,log))
            require(ok and len(chain)==(4 if save else 13),action)
        with ThreadPoolExecutor(a.jobs) as pool:
            list(pool.map(test,TRIALS))

if __name__=="__main__":
    main(args())
