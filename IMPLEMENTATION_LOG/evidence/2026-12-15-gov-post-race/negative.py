"""Change one decoded observation in memory. Reject it for the expected reason."""
from unittest.mock import patch
from verify import HERE,HEAD,ROW,raw,require,verify_run

def reject(case,why):
    try:
        verify_run(HERE/"recorded"/case,{k:[] for k in HEAD})
    except ValueError as exc:
        require(why in str(exc),exc)
        print("rejected",case,why)
    else:
        raise AssertionError((case,why))

def main():
    # check_files still reads the archive. Distort only the semantic verifier's input.
    for case,file,offset,reason in [
        ("first","GOV.OUT",8,"GOV return"),
        ("real-retry","GOV.OUT",195,"GOV return"),
        ("first","GOV.OUT",199,"GOV return"),
        ("cup-pro","GOV.OUT",203,"GOV return"),
        ("retry-two","POST.OUT",108*ROW.size+52+8,"state"),
        ("real-expire","POST.OUT",180*ROW.size+48,"timer"),
        ("real-escape","POST.OUT",207*ROW.size+8,"input"),
        ("cup-tie","POST.OUT",109*ROW.size+272,"final order"),
        ("series","HANDOFF.BIN",12*291+72+8,"transfer"),
        ("series","HANDOFF.BIN",13*291+72+8,"carry"),
        ("cup-proam","AFTER.CFG",57,"config flags")]:
        def altered(f,name):
            data=bytearray(raw(f,name))
            if name==file:data[offset]^=1
            return bytes(data)
        with patch("verify.raw",altered):
            reject(case,reason)
    with patch("verify.stars",return_value=0):
        reject("series","stars")

if __name__=="__main__":
    main()
