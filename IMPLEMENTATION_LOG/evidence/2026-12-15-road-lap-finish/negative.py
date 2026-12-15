"""Test that invalid race data is rejected even when container checksums are bypassed."""
from check import HERE, RACE, motion, raw, transfer, require, verify_scores, CAR
import struct
from unittest.mock import patch


def rejects(name,call,expected):
    try:
        call()
    except ValueError as exc:
        require(expected in str(exc),exc)
        print(name,"rejected",exc)
    else:
        raise AssertionError(name)


def main():
    f=HERE/"recorded/frames/00"
    race=raw(f,"RACE.OUT")
    base=struct.unpack_from("<I",race)[0]
    rows=list(RACE.iter_unpack(race[12:]))
    for name,frame,index,reason in [("missed lap",1291,15,"wrap"),("clock after finish",4947,16,"time"),
                                    ("second rank write",4947,21,"rank")]:
        altered=rows.copy()
        sample=list(altered[frame])
        sample[index]+=-1 if name=="missed lap" else 1
        altered[frame]=tuple(sample)
        rejects(name,lambda:motion(altered,18944,4,0,90,name,[]),reason)

    def damaged(folder,key):
        block=bytearray(raw(folder,key))
        if key=="GOV.IN":
            block[5*24+16]^=1
        return bytes(block)

    with patch("check.raw",damaged):
        rejects("changed GOV input",lambda:transfer(f,"score",base,rows,[],[]),"handoff")
    records=CAR.iter_unpack(damaged(f,"GOV.IN")[:192])
    rejects("stale display",lambda:verify_scores(f,"stale",records,[]),"stale")


if __name__=="__main__":
    main()
