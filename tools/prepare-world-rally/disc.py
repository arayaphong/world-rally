"""Read the ISO 9660 filesystem in this mixed-mode disc's first track."""

from hashlib import file_digest, sha256
import re


RAW_SECTOR = 2352
BLOCK = 2048
# INDEX 0 of track 2 is 03:10:26 in the verified cue sheet.
TRACK_END = (3 * 60 + 10) * 75 + 26
FILENAME = re.compile(rb"[A-Z0-9_\-.]+")


def both_endian(data, offset, width):
    value = int.from_bytes(data[offset:offset + width], "little")
    if int.from_bytes(data[offset + width:offset + 2 * width], "big") != value:
        raise ValueError("ISO 9660 byte orders disagree")
    return value


class DataTrack:
    def __init__(self, source):
        self.source = source
        self.last_block = TRACK_END
        header = next(self.payload(16, BLOCK))
        if (header[:7] != b"\x01CD001\x01" or header[40:72].rstrip() != b"WRF"
                or both_endian(header, 128, 2) != BLOCK):
            raise ValueError("Unexpected WRF ISO 9660 volume descriptor")
        blocks = both_endian(header, 80, 4)
        if not 16 < blocks <= TRACK_END:
            raise ValueError("ISO 9660 volume crosses the first track")
        self.last_block = blocks
        self.root = header[156:156 + header[156]]

    def payload(self, extent, size):
        sectors = (size + BLOCK - 1) // BLOCK
        if extent + sectors > self.last_block:
            raise ValueError(f"ISO 9660 data at block {extent} crosses the track boundary")
        self.source.seek(extent * RAW_SECTOR)
        for block in range(sectors):
            sector = self.source.read(RAW_SECTOR)
            if (len(sector) != RAW_SECTOR or sector[15] != 2
                    or sector[16:20] != sector[20:24] or sector[18] & 0x20):
                raise ValueError(f"Expected Mode 2 Form 1 at block {extent + block}")
            length = min(size - block * BLOCK, BLOCK)
            yield sector[24:24 + length]

    def entries(self, record, parent, directories):
        extent = both_endian(record, 2, 4)
        size = both_endian(record, 10, 4)
        if extent in directories:
            raise ValueError(f"Repeated ISO 9660 directory at {parent}")
        directories.add(extent)
        # Read the directory before recursing, since children share the image handle.
        blocks = list(self.payload(extent, size))
        names = set()
        for block in blocks:
            offset = 0
            while offset < len(block) and (length := block[offset]):
                entry = block[offset:offset + length]
                offset += length
                if len(entry) != length or length < 34 or 33 + entry[32] > length:
                    raise ValueError(f"Truncated ISO 9660 directory record in {parent}")
                name = entry[33:33 + entry[32]]
                if name in (b"\x00", b"\x01"):
                    continue
                name = name.removesuffix(b";1").removesuffix(b".")
                if (not FILENAME.fullmatch(name) or name in (b".", b"..") or name in names
                        or entry[1] or entry[25] & 0x80 or entry[26:28] != b"\0\0"):
                    raise ValueError(f"Unsupported ISO 9660 record {name!r} in {parent}")
                names.add(name)
                path = parent / name.decode("ascii")
                if entry[25] & 2:
                    yield from self.entries(entry, path, directories)
                else:
                    yield path, both_endian(entry, 2, 4), both_endian(entry, 10, 4)


def extract(image, target):
    inventory = {}
    total_size = 0
    with image.open("rb") as source:
        track = DataTrack(source)
        for path, extent, size in track.entries(track.root, target, set()):
            path.parent.mkdir(parents=True, exist_ok=True)
            digest = sha256()
            with path.open("xb") as output:
                for payload in track.payload(extent, size):
                    output.write(payload)
                    digest.update(payload)
            with path.open("rb") as output:
                if file_digest(output, "sha256").digest() != digest.digest():
                    raise ValueError(f"Extracted file failed verification: {path}")
            inventory[path.relative_to(target).as_posix()] = digest.hexdigest()
            total_size += size
    if (len(inventory), total_size) != (437, 28_393_020):
        raise ValueError(f"Unexpected track 1 inventory: {len(inventory)} files, {total_size} bytes")
    return inventory
