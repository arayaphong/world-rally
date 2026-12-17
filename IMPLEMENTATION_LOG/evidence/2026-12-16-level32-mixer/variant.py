from pathlib import Path
from road import race,drive,require,BASE
HERE=Path(__file__).resolve().parent
MODES={"plain":0,"nested":1,"guard":2,"wait":3,"restore":4,"select":5,"replay":6,"match":7}
def experiment(src,out,key):
    kind,frame=key.split("-")
    f=out/"ROAD.S"
    body=f.read_text().replace(".Lcheck_end:\n",""".Lcheck_end:
    cmp dword ptr [ebx+FRAME],320
    jne 1f
    lea edx,[ebx+race_photo]
    call .Lpicture
1:
""")
    f.write_text(body+'\nrace_photo: .asciz "C:\\\\DRIVE.VGA"\n')
    data,info=drive.grid_photos(src,out)
    le=race.load_le(data)
    at=le.file_backed_bytes
    source=HERE/"fill.S"
    if MODES[kind]>=5:
        source=out/"adapt.S"
        body=(HERE/"fill.S").read_text()
        body=body.replace("    mov [ebp+inner],eax","    mov [ebp+inner],eax\n"+(HERE/(kind+".S")).read_text())
        source.write_text(body)
    code,labels=race.assemble(source,"fill",out,at,dict(worker=0x88e25,dispatch=0x934e8),
        defines=[f"FRAME={int(frame)}",f"MODE={MODES[kind]}"])
    off=le.data_file_offset+0x934a1
    edits=[(off,"66b88000eb41",race.branch(b"\xe9",off,len(data)+labels["observe"])+"90")]
    if MODES[kind]<3:edits.append((le.data_file_offset+0x88e1d,"fb","fa"))
    patched,changes=race.patch_road(data,le,edits)
    binary,extra=race.append_payload(patched,code)
    final=race.load_le(binary).data_file_offset
    for c in changes:c["output_file_offset"]=hex(final+int(c["object_offset"],16))
    return binary,dict(at=hex(at),mode=MODES[kind],frame=int(frame),driver=info,hooks=changes,
                       append=extra,spin=[hex(BASE+at+labels[k]) for k in ("spin","after")]),at
