"""Map the PMODE/W LE layout in the prepared World Rally Fever executables."""

from dataclasses import asdict, dataclass
from hashlib import sha256
import struct


@dataclass(frozen=True)
class LeFixup:
    source_offset: int
    source_address: int
    target_offset: int
    value: int


@dataclass(frozen=True)
class LeImage:
    image: bytes
    image_base: int
    entry_offset: int
    data_file_offset: int
    file_backed_bytes: int
    page_size: int
    page_count: int
    stack_base: int
    stack_size: int
    fixups: tuple[LeFixup, ...]
    duplicate_fixups: int

    @property
    def first_fixup(self) -> LeFixup | None:
        return self.fixups[0] if self.fixups else None

    def file_offset(self, address: int) -> int | None:
        """Return the backing file position for an address in object 1."""
        offset = address - self.image_base
        if 0 <= offset < self.file_backed_bytes:
            return self.data_file_offset + offset
        return None

    def report(self) -> dict:
        return {
            "image_base": self.image_base,
            "image_size": len(self.image),
            "image_sha256": sha256(self.image).hexdigest(),
            "entry_offset": self.entry_offset,
            "data_file_offset": self.data_file_offset,
            "file_backed_bytes": self.file_backed_bytes,
            "page_size": self.page_size,
            "page_count": self.page_count,
            "stack_base": self.stack_base,
            "stack_size": self.stack_size,
            "fixup_count": len(self.fixups),
            "duplicate_fixups": self.duplicate_fixups,
            "first_fixup": asdict(self.first_fixup) if self.first_fixup else None,
        }


def load_le(data: bytes) -> LeImage:
    """Map object 1 at its preferred address, applying its internal offset fixups."""
    if len(data) < 0x40 or data[:2] != b"MZ":
        raise ValueError("expected an MZ header")
    le, = struct.unpack_from("<I", data, 0x3c)
    if not 0x40 <= le <= len(data) - 0xc4 or data[le:le + 4] != b"LE\0\0":
        raise ValueError("expected a little-endian LE header")

    def dword(offset: int) -> int:
        return struct.unpack_from("<I", data, le + offset)[0]

    cpu, = struct.unpack_from("<H", data, le + 8)
    if dword(4) != 0 or cpu != 2 or dword(0x10) != 0x200 or dword(0x74) != 0:
        raise ValueError("expected a 386 PMODE/W LE image without imports")
    if dword(0x44) != 2 or dword(0x18) != 1 or dword(0x20) != 2:
        raise ValueError("expected object 1 to hold the entry and object 2 to hold the stack")

    page_count = dword(0x14)
    page_size = dword(0x28)
    last_page_size = dword(0x2c)
    if not page_count or page_size != 4096 or not 0 < last_page_size <= page_size:
        raise ValueError("expected at least one 4 KiB LE page")
    file_backed_bytes = (page_count - 1) * page_size + last_page_size
    data_start = dword(0x80)
    objects = le + dword(0x40)
    page_map = le + dword(0x48)
    fixup_pages = le + dword(0x68)
    fixup_records = le + dword(0x6c)
    fixup_limit = le + dword(0x70)
    if not (le + 0xc4 <= objects and objects + 48 <= page_map
            and page_map + 4 * page_count <= fixup_pages
            and fixup_pages + 4 * (page_count + 1) == fixup_records <= fixup_limit < data_start
            and data_start + file_backed_bytes == len(data)):
        raise ValueError("LE object, page, fixup or data ranges are inconsistent")

    image_size, image_base, image_flags, image_first, image_pages, _ = struct.unpack_from("<6I", data, objects)
    stack_size, stack_base, stack_flags, stack_first, stack_pages, _ = struct.unpack_from("<6I", data, objects + 24)
    entry_offset = dword(0x1c)
    if not (image_flags == 0x2045 and image_first == 1 and image_pages == page_count
            and entry_offset < file_backed_bytes <= image_size <= page_count * page_size
            and stack_flags == 0x2043 and stack_first == page_count + 1 and stack_pages == 0
            and 0 < dword(0x24) <= stack_size and image_base + image_size <= stack_base
            and stack_base + stack_size <= 1 << 32):
        raise ValueError("unsupported LE object 1 or stack layout")
    for index in range(page_count):
        position = page_map + index * 4
        if data[position:position + 4] != (index + 1).to_bytes(3, "big") + b"\0":
            raise ValueError(f"LE page {index + 1} is not a sequential file-backed page")

    page_offsets = struct.unpack_from(f"<{page_count + 1}I", data, fixup_pages)
    if page_offsets[0] != 0 or page_offsets[-1] != fixup_limit - fixup_records:
        raise ValueError("LE fixup page offsets do not span the fixup records")

    image = bytearray(data[data_start:])
    image.extend(bytes(image_size - file_backed_bytes))
    fixups: dict[int, LeFixup] = {}
    duplicate_fixups = 0
    for page in range(page_count):
        position = fixup_records + page_offsets[page]
        end = fixup_records + page_offsets[page + 1]
        if not fixup_records <= position <= end <= fixup_limit:
            raise ValueError(f"LE fixup page {page + 1} has invalid bounds")
        while position < end:
            if end - position < 7:
                raise ValueError(f"truncated LE fixup at file offset {position:#x}")
            source_type, flags, source, target_object = struct.unpack_from("<BBhB", data, position)
            if source_type != 7 or flags not in (0, 0x10) or target_object != 1:
                raise ValueError(f"unsupported LE fixup at file offset {position:#x}")
            target_format = "<I" if flags == 0x10 else "<H"
            record_size = 5 + struct.calcsize(target_format)
            if position + record_size > end:
                raise ValueError(f"truncated LE fixup target at file offset {position:#x}")
            target, = struct.unpack_from(target_format, data, position + 5)
            source_offset = page * page_size + source
            if not (-3 <= source < page_size and 0 <= source_offset <= image_size - 4 and target < image_size):
                raise ValueError(f"LE fixup at file offset {position:#x} is outside its object")
            fixup = LeFixup(source_offset, image_base + source_offset, target, image_base + target)
            if source_offset in fixups:
                # A dword crossing a page boundary can be listed by both pages.
                if source >= 0 or fixups[source_offset] != fixup:
                    raise ValueError(f"conflicting LE fixup for object offset {source_offset:#x}")
                duplicate_fixups += 1
            else:
                fixups[source_offset] = fixup
                struct.pack_into("<I", image, source_offset, fixup.value)
            position += record_size

    return LeImage(bytes(image), image_base, entry_offset, data_start, file_backed_bytes,
                   page_size, page_count, stack_base, stack_size, tuple(fixups.values()), duplicate_fixups)
