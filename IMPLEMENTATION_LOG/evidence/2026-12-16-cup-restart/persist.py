"""Run a sequence against one installation. Never replace or set the profile."""
from profiles import (play,grid,digest,require,launch,args,INTRO,START,RALLY,raw,CFG,BASE)
import restart
STEPS=["wrong","shortcut","reopen","cup-win","cup-amateur","two","cup-proam","three",
       "cup-pro-loss","lost","cup-pro","all","cup-pro","again"]

def build(root,out):
    boots=restart.build(root,out,True)
    menu={RALLY:boots[RALLY,0],INTRO:boots[INTRO,3],START:boots[START,0]}
    variants={}
    patches={}
    for name in ("wrong","shortcut"):
        src=(root/"game/WorldRal"/INTRO).read_bytes()
        data,edits=restart.intro(src,out,3,name)
        variants[name]={**menu,INTRO:data}
        patches[name]=dict(reference=digest(src),experiment=digest(data),patch=edits)
    grid.track.write_json(out/"keys.json",patches)
    sub=out/"results"
    sub.mkdir()
    results={key:data for (key,_),data in play.build(root/"game",sub,{0}).items()}
    return menu,variants,results

def sequence(root,db):
    menu,variants,results=build(root,root/"seq-build")
    work=root/"installed"
    work.mkdir()
    cfg=(root/"game"/CFG).read_bytes()
    require(digest(cfg)==BASE,CFG)
    for i,action in enumerate(STEPS):
        key=f"seq-{i:02}"
        save=action.startswith("cup-")
        if save:
            state=raw(play.HERE/"recorded"/action,"GOV.IN")
            batch=play.BATCH
            bins=results
        else:
            state=None
            batch=restart.BATCH
            bins=variants.get(action,menu)
        ok,chain=launch(root,db,key,bins,cfg,dict(step=i,action=action),batch,41000,state,90,work)
        require(ok and len(chain)==(4 if save else 13),key)
        cfg=raw(root/"recorded"/key,"AFTER.CFG")

if __name__=="__main__":
    a=args()
    sequence(a.root,a.dosbox)
