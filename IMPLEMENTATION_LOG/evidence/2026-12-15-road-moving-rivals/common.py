"""Shared DOS-only fixture and trace readers."""
import sys
from pathlib import Path
import struct
import gzip
from collections import Counter
HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent/'2026-12-15-road-cross-row'))
from cross import (inventory,MATRIX,inputs,grid,probe,raw,verify,require,write_csv,field,
                   signed_word,digest,prepare,execute,read_block,IN,OUT,selection)
from verify_matrix import check_log
import check_road_car_contact_dosbox as pair

PIN=len(pair.fixture(*pair.CASES[0][1:4]))
POUT=pair.OUTPUT_SIZE
SIZE=4+PIN+POUT
DETAIL=8+2*(32+probe.CAR_SIZE)
def pairs(folder):
    data=raw(folder,'RIVALS.OUT')
    require(len(data)%SIZE==0 and len(data)<96*SIZE,folder)
    for i in range(0,len(data),SIZE):
        yield struct.unpack_from('<I',data,i)[0],data[i+4:i+4+PIN],data[i+4+PIN:i+SIZE]


def new_cli(doc):
    import argparse
    parser=argparse.ArgumentParser(description=doc)
    for arg in ('game','dosbox','output'):
        parser.add_argument(arg,type=lambda s:Path(s).resolve())
    return parser
