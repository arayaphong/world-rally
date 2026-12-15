"""Reject corrupt events without relying on file hashes or precomputed tables."""
from verify import HERE, Frame, ROW, check_frame, handoff, raw, require
from unittest.mock import patch


def reject(label,needle,func,*args):
    try:
        func(*args)
    except ValueError as exc:
        require(needle in str(exc),exc)
        print("rejected",label)
    else:
        raise AssertionError(label)


def main():
    directory=HERE/"recorded/00-queued"
    data=[Frame(*r) for r in ROW.iter_unpack(raw(directory,"PAUSE.OUT"))]
    at=next(r.frame for r in data if r.step==20)
    old,r=data[at-1:at+1]
    for name,offset in (("player boost",0x118),("AI position",2*328+36),("ranking",2624)):
        altered=bytearray(r.data)
        altered[offset]^=1
        reject(name,"car or ranking changed",check_frame,name,old,r._replace(data=bytes(altered)))
    reject("clock drift","paused clock",check_frame,"clock",old,r._replace(elapsed=r.elapsed+1))
    reject("AI queue","timer or AI",check_frame,"queue",old,r._replace(queue=r.queue-1))
    press=next(r for r in data if r.step==50)
    reject("premature resume","decision",check_frame,"press",data[press.frame-1],press._replace(pause=0))
    state=raw(directory,"STATE.BIN")

    def corrupt(path,key):
        value=bytearray(raw(path,key))
        if key in ("ROAD.OUT","RALLY.OUT"):
            value[203]=6
        return bytes(value)
    with patch("verify.raw",corrupt):
        reject("wrong QUIT transition","quit block",handoff,directory,"case","queued",state,{},data[-1])


if __name__=="__main__":
    main()
