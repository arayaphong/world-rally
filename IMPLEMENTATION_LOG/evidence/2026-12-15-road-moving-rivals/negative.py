"""Verify rejection of single byte faults on decoded DOS observations, never changing the archive."""
import chain
import moving
import overlap
from common import HERE,raw,require,inventory,inputs,MATRIX,OUT,POUT,pair
from verify_contacts import seam
from rivals import cases


def challenge(topic,source,offset,audit):
    audit(source)
    edited=bytearray(source)
    edited[offset]^=1
    try:
        audit(bytes(edited))
    except ValueError:
        print('REJECT',topic,'byte',offset,hex(source[offset]),'->',hex(edited[offset]))
        return
    raise AssertionError('accepted '+topic)


def main():
    tracks=inputs()[0]
    groups=inventory(MATRIX/'grids')
    first=next(moving.generate(groups['01']))
    record=raw(HERE/'moving/MOVE01-0','OBJTEST.OUT')[:OUT]
    challenge('MOVE01-0 velocity',record,moving.MOVING_START+12,lambda r:moving.check(first,r))
    order=next(row for row in overlap.shared(groups) if row[3]=='AB')
    record=raw(HERE/'overlap/joint-0','OBJTEST.OUT')[2*OUT:3*OUT]
    challenge('joint-0 second object state',record,moving.MOVING_START+32+10,
              lambda r:overlap.check(order,r))
    mode,tag,ref,_,_=next(test for test in cases(tracks) if test[0]=='seam')
    record=raw(HERE/'rivals/seam-0','CARPAIR.OUT')[:POUT]
    challenge('seam-0 queue',record,28+0x104,lambda r:seam(tag,ref,pair.snapshot(r)))
    prior=raw(HERE/'duel/duel','CARPAIR.OUT')[:POUT]
    combined=chain.second_stage([next(chain.samples(groups,tracks))],prior)[0][1][0]
    record=raw(HERE/'combined/combined','OBJTEST.OUT')[:OUT]
    challenge('combined retained queue',record,OUT-4-8*328+0x104,lambda r:chain.check(combined,r))
    challenge('combined sound',record,OUT-4-328+0x134,lambda r:chain.check(combined,r))


if __name__=='__main__':
    main()
