"""Rebuild the supported FADE.EXE as a relocatable DOS MZ executable."""

import argparse
from hashlib import sha256
from io import BytesIO
from pathlib import Path
from struct import Struct, pack, unpack
import sys
from tempfile import NamedTemporaryFile


FADE_PATH = "LOGO/FADE.EXE"
PACKED_SHA256 = "21812675bf6ccecc6265e24d53bb0f8924b09c2713cc1c28b6390a8e4f9c5abd"
MZ_HEADER = Struct("<14H")


def read_exact(stream, size):
    data = stream.read(size)
    if len(data) != size:
        raise ValueError("Truncated FADE LZEXE stream")
    return data


class PackedImage:
    """Read LZEXE's interleaved flag words and byte commands."""

    def __init__(self, data):
        self.stream = BytesIO(data)
        self.flags = self.word()
        self.bits_left = 16

    def byte(self):
        return read_exact(self.stream, 1)[0]

    def word(self):
        return int.from_bytes(read_exact(self.stream, 2), "little")

    def bit(self):
        value = self.flags & 1
        self.bits_left -= 1
        if self.bits_left:
            self.flags >>= 1
        else:
            # The next flag word precedes any bytes of the current command.
            self.flags = self.word()
            self.bits_left = 16
        return value

    def decode(self, limit):
        output = bytearray()
        while True:
            if self.bit():
                output.append(self.byte())
                if len(output) > limit:
                    raise ValueError("FADE exceeds declared LZEXE memory")
                continue
            if self.bit():
                low, descriptor = self.byte(), self.byte()
                distance = 8192 - ((descriptor >> 3) * 256 + low)
                count = 2 + (descriptor & 7)
                if count == 2:
                    extension = self.byte()
                    if extension == 0:
                        return output
                    if extension == 1:
                        continue  # The DOS stub adjusts its segment window here.
                    count = extension + 1
            else:
                count = 2 + 2 * self.bit() + self.bit()
                distance = 256 - self.byte()
            if distance > len(output) or len(output) + count > limit:
                raise ValueError("Invalid FADE LZEXE back-reference")
            for _ in range(count):
                output.append(output[-distance])


def decode_relocations(data, image_size):
    stream = BytesIO(data)
    address = 0
    table = bytearray()
    while True:
        delta = read_exact(stream, 1)[0]
        if delta == 0:
            delta = int.from_bytes(read_exact(stream, 2), "little")
            if delta == 1:
                return table
            if delta == 0:
                address += 0xfff0
                continue
        address += delta
        if address + 2 > image_size:
            raise ValueError("FADE LZEXE relocation points outside the image")
        segment, offset = divmod(address, 16)
        table.extend(pack("<HH", offset, segment))


def unpack_fade(packed):
    if sha256(packed).hexdigest() != PACKED_SHA256:
        raise ValueError("Unsupported or damaged packed FADE.EXE (SHA-256)")
    (magic, last, pages, relocations, header_paras, minimum, maximum,
     _, _, _, _, packed_cs, table_at, overlay) = MZ_HEADER.unpack_from(packed)
    packed_header = header_paras * 16
    file_size = (pages - 1) * 512 + (last or 512)
    if (magic, relocations, table_at, overlay, packed[0x1c:0x20], file_size) != (
        0x5a4d, 0, 0x1c, 0, b"LZ91", len(packed)
    ):
        raise ValueError("Unexpected packed FADE MZ header")
    stub = packed_header + packed_cs * 16
    ip, cs, sp, ss, stream_paras, growth, stub_size, _ = unpack("<8H", packed[stub:stub + 16])
    stream_start = stub - stream_paras * 16
    if not packed_header <= stream_start < stub < stub + 0x158 < stub + stub_size <= file_size:
        raise ValueError("Invalid packed FADE layout")
    image = PackedImage(packed[stream_start:stub]).decode((stream_paras + growth) * 16)
    table = decode_relocations(packed[stub + 0x158:stub + stub_size], len(image))

    # Recover the minimum allocation from the compression and stub overhead.
    added = growth + (stub_size + 15) // 16 + 9
    minimum -= added
    if maximum != 0xffff:
        maximum -= added
    if not 0 <= minimum <= maximum or cs * 16 + ip >= len(image):
        raise ValueError("Invalid unpacked FADE entry or allocation")
    header_size = (MZ_HEADER.size + len(table) + 15) // 16 * 16
    size = header_size + len(image)
    header = MZ_HEADER.pack(magic, size % 512, (size + 511) // 512, len(table) // 4,
                            header_size // 16, minimum, maximum, ss, sp, 0, ip, cs, MZ_HEADER.size, 0)
    return (header + table).ljust(header_size, b"\0") + image


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    try:
        executable = unpack_fade(args.source.read_bytes())
        fields = MZ_HEADER.unpack_from(executable)
        with NamedTemporaryFile(dir=args.output.parent, delete=False) as file:
            temporary = Path(file.name)
            try:
                file.write(executable)
                file.close()
                temporary.chmod(0o644)
                temporary.replace(args.output)
            finally:
                temporary.unlink(missing_ok=True)
    except (OSError, ValueError) as error:
        print(error, file=sys.stderr)
        return 1
    print(f"FADE sha256={sha256(executable).hexdigest()} image={len(executable) - fields[4] * 16} "
          f"relocations={fields[3]} entry={fields[11]:04X}:{fields[10]:04X} "
          f"stack={fields[7]:04X}:{fields[8]:04X}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
