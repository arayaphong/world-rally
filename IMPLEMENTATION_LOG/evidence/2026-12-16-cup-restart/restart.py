"""Start a fresh DOSBox process from the saved profile, then select a cup in INTRO2."""
from profiles import (Path,ThreadPoolExecutor,HERE,drive,race,grid,digest,require,profile,launch,
                     args,BOOT,CHAIN,INTRO,START,RALLY,struct)

ROW=struct.Struct("<17I")
BATCH=b"@cd \\WorldRal\r\nautotype -w 3 -p 0.5 "+(" ".join(["enter",",",","]*38)).encode()+b"\r\n"+race.status_batch(RALLY)
CASES=[(key,cup) for cup in (3,2,1,0) for key in ["0",*CHAIN] if cup==3 or len(key)==1]

def rally(src,out,full):
    body=(drive.TESTS/"rally_integration_observer.S").read_text().split(".section .note")[0]
    body=body.replace("    call write_event\n    pop es","""    call write_event
    cmp byte ptr [seen],0
    je 1f
    mov ax,0x4c00
    int 0x21
1:  cmp byte ptr [stage],3
    jne 2f
    mov byte ptr [seen],1
2:  pop es""")+"\nseen: .byte 0\n"
    f=out/"observe.S"
    f.write_text(body)
    at=len(src)-512
    code,labels=race.assemble(f,"observe",out,at,dict(resume_exec=0xa19,original_status=0xaa2))
    require(at+len(code)+256<=0x282*16,"RALLY allocation")
    data=bytearray(src+code)
    changes=[]
    def change(pos,old,new):
        require(data[pos:pos+len(new)].hex()==old,pos)
        data[pos:pos+len(new)]=new
        changes.append(dict(file=hex(pos),before=old,after=new.hex()))
    for pos,old,label in [(0xa14,"b8004bcd21","observe_exec"),(0x1009,"e896fa","observe_return")]:
        op=b"\xe9" if pos==0xa14 else b"\xe8"
        change(pos+512,old,op+struct.pack("<h",at+labels[label]-pos-3)+b"\x90"*(len(old)//2-3))
    if not full:
        change(0x11e2,"c606f10402",bytes.fromhex("c606f10401"))
    change(2,src[2:6].hex(),struct.pack("<HH",len(data)%512,(len(data)+511)//512))
    return bytes(data),dict(edits=changes,append=digest(code))

def intro(src,out,cup,shortcut=""):
    lib=(grid.live.HERE/"live_bonus_probe.S").read_text()
    body=(lib[lib.index(".macro base"):lib.index(".macro emit")]+(HERE/"cups.S").read_text()+
          lib[lib.index(".Lpicture:"):lib.index(".Lread_options:")].replace("0x155","0x79e")+
          lib[lib.index(".Lopen_output:"):lib.index(".balign 4\nmode:")]+
          "\n.balign 4\nhandle: .long 0\npalette_bytes: .space 768\n")
    layout=race.load_le(src)
    if shortcut:
        pos=struct.unpack_from("<I",layout.image,0x2e21d+16)[0]-0x10000
        token=bytearray(layout.image[pos:].split(b"\0")[0])
        require(len(token)==9 and token[:2]==b"\x13\x21","shortcut")
        if shortcut=="wrong":token[-1]^=1
        scans=bytes(x for v in token for x in (v,v|128))
        body+=(HERE/"keys.S").read_text()+"    .byte "+",".join(map(str,scans))+"\n"
    name="menu"+str(cup)+shortcut
    f=out/(name+".S")
    f.write_text(body)
    code,labels=race.assemble(f,name,out,layout.file_backed_bytes,dict(present=0x2ed87),defines=("CUP="+str(cup),))
    off=layout.data_file_offset+0x2f080
    new=race.branch(b"\xe8",off,len(src)+labels["shown"])
    hooks=[(off,"e802fdffff",new)]
    if shortcut:
        at=layout.data_file_offset+0x2df67
        hooks.append((at,"e4600fbae007",race.branch(b"\xe8",at,len(src)+labels["port_read"])+"90"))
    data,edits=race.patch_road(src,layout,hooks)
    binary,extra=race.append_payload(data,code)
    shift=race.load_le(binary).data_file_offset
    for edit in edits:
        edit["output_file_offset"]=hex(shift+int(edit["object_offset"],16))
    return binary,dict(hooks=edits,append=extra)

def build(root,out,full):
    out.mkdir()
    manifests={}
    binaries={}
    for key in [*BOOT,RALLY,START,INTRO]:
        src=(root/"game/WorldRal"/key).read_bytes()
        require(digest(src)=={**drive.REF,**BOOT}[key],key)
        for n in range(4 if key==INTRO else 1):
            if key==RALLY:binary,patch=rally(src,out,full)
            elif key==INTRO:binary,patch=intro(src,out,n)
            else:binary,patch=src,{}
            manifests[key+"#"+str(n)]=dict(reference=digest(src),experiment=digest(binary),patch=patch)
            binaries[key,n]=binary
    grid.track.write_json(out/"patch.json",manifests)
    return binaries

def run(a):
    root=a.root
    bins=build(root,root/"reads",True)
    def test(pair):
        k,cup=pair
        name=f"boot-{k}-{cup}"
        use={RALLY:bins[RALLY,0],INTRO:bins[INTRO,cup]}
        ok,chain=launch(root,a.dosbox,name,use,profile(root,k),dict(parent=k,cup=cup),BATCH,41000,timeout=90)
        return ok and chain and chain[-1][1] in (1,4) and chain[-2][4]==INTRO
    cases=[("0",3),("1",0),("8",3)] if a.pilot else CASES
    with ThreadPoolExecutor(a.jobs) as pool:
        if not all(list(pool.map(test,cases))):
            raise SystemExit("incomplete boots")

if __name__=="__main__":
    run(args())
