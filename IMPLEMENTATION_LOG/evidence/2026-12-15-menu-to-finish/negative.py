"""Inject isolated errors into decoded records. Do not modify the archive."""
from verify import HERE,raw,events,validate_chain,require,lap,verify_scores
from unittest.mock import patch

def reject(case,why,func,*args):
    try:
        func(*args)
    except ValueError as exc:
        require(why in str(exc),exc)
        print("rejected",case)
    else:
        raise AssertionError(case)

def main():
    f=next(iter(sorted((HERE/"recorded").glob("*/report.json")))).parent
    chain=events(raw(f,"HANDOFF.BIN"))
    reject("no START","child count",validate_chain,f,chain[2:],[])
    wrong=chain.copy()
    wrong[4]=(*wrong[4][:4],"ROAD.EXE",wrong[4][-1])
    reject("wrong scene","dispatch",validate_chain,f,wrong,[])
    for name,indices,offset,why in [
            ("driver",[3,4,5,6],168,"driver grid"),("cup",[3,4,5,6],195,"selection"),
            ("track",[3,4,5,6],199,"selection"),("name",[3,4,5,6],192,"selection"),
            ("BOINK to ROAD",[6],5,"between children"),("result",[7,8],16,"results in transit")]:
        wrong=chain.copy()
        for i in indices:
            block=bytearray(wrong[i][-1])
            block[offset]^=1
            wrong[i]=(*wrong[i][:-1],bytes(block))
        reject(name,why,validate_chain,f,wrong,[])
    rows=list(lap.RACE.iter_unpack(raw(f,"RACE.OUT")[12:]))
    for name,i,j,why in [("skipped lap",next(r[0] for r in rows if r[15]==2),15,"wrap"),
                         ("duplicate finish",len(rows)-1,21,"rank"),("time after finish",len(rows)-1,16,"time")]:
        altered=rows.copy()
        row=list(rows[i])
        row[j]+=1
        altered[i]=tuple(row)
        reject(name,why,lap.motion,altered,18944,4,0,0,name,[])
    def change(path,name):
        block=bytearray(raw(path,name))
        if name=="GOV.IN":
            block[16:20]=(1).to_bytes(4,"little")
        return bytes(block)
    with patch("check.raw",change):
        reject("GOV input","handoff",lap.transfer,f,"race",0,rows,[],[])
    reject("wrong scoreboard time","score",verify_scores,f,"score",lap.CAR.iter_unpack(change(f,"GOV.IN")[:192]),[])

if __name__=="__main__":
    main()
