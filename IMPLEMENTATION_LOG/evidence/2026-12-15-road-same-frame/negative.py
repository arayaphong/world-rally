"""Check the audit against corrupt records, without writing to evidence files."""
from verify import HERE, episodes, live, batches, PIN, POUT, OUT, MOVING_START, cases, control


def changed(data, index):
    return data[:index] + type(data)([data[index] ^ 1]) + data[index+1:]


def rejects(label, test, *args):
    try:
        test(*args)
    except ValueError as exc:
        if label not in str(exc):
            raise
        return
    raise AssertionError(label)


if __name__=='__main__':
    ep=next(episodes(HERE/'recorded'))
    folder,f,ptr,items,p,key=ep
    pin,pout,source,trace=batches(HERE/'replayed')
    pair=pin[:PIN],pout[:POUT]
    live(ep,*pair)
    rejects('object pointer',live,(*ep[:2],ptr+1,*ep[3:]),*pair)
    for index,at,label in [(1,0,'hit mismatch'),(1,1,'processing order'),
                           (3,6,'object chain'),(6,0x104,'impact response')]:
        second=list(items[1])
        if index==1 and at==1:
            h=second[1]
            second[1]=(h[0],items[0][1][1],*h[2:])
        else:
            second[index]=changed(second[index],at)
            if index==3:
                second[1]=changed(second[1],7)
        sample=(*ep[:3],[items[0],tuple(second)],p,key)
        rejects(label,live,sample,*pair)
    variant=next(cases(p,items))
    control(ep,*variant,trace[:OUT])
    rejects('replay object',control,ep,*variant,changed(trace[:OUT],MOVING_START+12))
    print('Rejected 6 corruptions: pointer, frame, duplicate car, intermediate object, queue, final object')
