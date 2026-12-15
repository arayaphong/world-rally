"""Deliberately corrupt decoded results in memory, keeping archived DOS data untouched."""
from cross import OUT, IN, verify, require, read_block, inputs, batches, inventory, MATRIX
from verify_cross import ROOT, controls


def run():
    info=verify.read_json(ROOT/'probe-binary.json')
    name,chunk=next(batches({'13':inventory(MATRIX/'grids')['13']},inputs()[0]))
    k=next(i for i,c in enumerate(chunk) if c[1].offset==7180 and c[2].offset==7198)
    data,trace,_=read_block(ROOT/name,info)
    sample=chunk[k:k+1]
    data=data[k*4*IN:(k+1)*4*IN]
    trace=trace[k*4*OUT:(k+1)*4*OUT]
    require(len(list(controls(sample,data,trace)))==1,'baseline')
    print('PASS unchanged LEVEL13-CR00384')
    for label,at,value,error in [('wrong first',3*OUT-4,1,'first/count/offset'),
                                 ('double hit',3*OUT-2,2,'first/count/offset'),
                                 ('wrong row',2*OUT+15,64,'first/count/offset'),
                                 ('wrong effect',3*OUT-4-0x148+0x134,0,'control')]:
        bad=bytearray(trace)
        old=bad[at]
        require(old!=value,label)
        bad[at]=value
        try:
            list(controls(sample,data,bytes(bad)))
        except ValueError as exc:
            require(error in str(exc),exc)
            print('REJECT',label,'byte',k*4*OUT+at,hex(old),'->',hex(value),exc)
        else:
            raise AssertionError(label+' unexpectedly accepted')


if __name__=='__main__':
    run()
