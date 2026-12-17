#!/usr/bin/env python3
"""Compact each search group without discarding any of the traces or screenshots."""
import argparse
import gzip
import shutil
import tarfile
from tempfile import TemporaryDirectory
from drive_refill import HERE,Path,require


def pack(work,dest):
    dest.mkdir(parents=True)
    for folder in sorted(work.glob('*/drives')):
        group = folder.parent.name
        with TemporaryDirectory() as tmp:
            root = Path(tmp)/group
            shutil.copytree(folder,root)
            shutil.copyfile(work/(group+'.log'),root/'run.log')
            for path in root.glob('*/*.gz'):
                path.with_suffix('').write_bytes(gzip.decompress(path.read_bytes()))
                path.unlink()
            with tarfile.open(dest/(group+'.tar.xz'),'w:xz',preset=2) as archive:
                archive.add(root,arcname=group)
        print(group,len(list(folder.glob('*/report.json'))),flush=True)


def unpack(source,output):
    output.mkdir(parents=True,exist_ok=True)
    for path in sorted(source.glob('*.tar.xz')):
        name = path.name.removesuffix('.tar.xz')
        require(not (output/name).exists(),name)
        with tarfile.open(path,'r:xz') as archive:
            archive.extractall(output,filter='data')
        for entry in (output/name).glob('*/*'):
            if entry.suffix in ('.OUT','.IN','.VGA','.log'):
                entry.with_name(entry.name+'.gz').write_bytes(gzip.compress(entry.read_bytes(),mtime=0))
                entry.unlink()


if __name__=='__main__':
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('directory',type=Path)
    p.add_argument('--pack-from',type=Path,help='archive all completed work groups into a new directory')
    args = p.parse_args()
    if args.pack_from:
        pack(args.pack_from,args.directory)
    else:
        unpack(HERE/'recorded',args.directory)
