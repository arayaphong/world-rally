"""Pure-Python converter between WRF indexed RAW/PAR assets and 8-bit Indexed PNG."""

from struct import pack, unpack_from
import zlib

PNG_SIGNATURE = b"\x89PNG\r\n\x1a\n"
RAW_SIGNATURE = b"mhwanh\x00\x04"
RAW_HEADER = 32
PALETTE_BYTES = 256 * 3
PAR_ROW_HEADER = 20
RUN_HEADER = 4
LEFT_GUARD = 0x1FFE
RIGHT_GUARD = 0x1FFF


def _chunk(tag, payload):
    return pack(">I", len(payload)) + tag + payload + pack(">I", zlib.crc32(tag + payload) & 0xFFFFFFFF)


def encode_indexed_png(width, height, palette, pixels, *, transparent_zero=False):
    if width <= 0 or height <= 0:
        raise ValueError(f"Invalid PNG dimensions {width}x{height}")
    if len(palette) != PALETTE_BYTES:
        raise ValueError(f"Expected {PALETTE_BYTES}-byte RGB palette, got {len(palette)}")
    if len(pixels) != width * height:
        raise ValueError(f"Expected {width * height} pixels, got {len(pixels)}")

    raw_scanlines = bytearray((width + 1) * height)
    stride = width + 1
    mv = memoryview(pixels)
    for y in range(height):
        start = y * stride + 1
        raw_scanlines[start:start + width] = mv[y * width:(y + 1) * width]

    chunks = [
        _chunk(b"IHDR", pack(">IIBBBBB", width, height, 8, 3, 0, 0, 0)),
        _chunk(b"PLTE", bytes(palette)),
    ]
    if transparent_zero:
        chunks.append(_chunk(b"tRNS", b"\x00"))
    chunks.append(_chunk(b"IDAT", zlib.compress(raw_scanlines, level=6)))
    chunks.append(_chunk(b"IEND", b""))
    return PNG_SIGNATURE + b"".join(chunks)


def raw_to_png(raw_bytes):
    if len(raw_bytes) < RAW_HEADER + PALETTE_BYTES or raw_bytes[:8] != RAW_SIGNATURE:
        raise ValueError("Invalid mhwanh RAW header")
    width, height, colors = unpack_from(">HHH", raw_bytes, 8)
    if colors != 256 or width == 0 or height == 0:
        raise ValueError(f"Unsupported RAW dimensions/colors: {width}x{height} ({colors})")
    expected_size = RAW_HEADER + PALETTE_BYTES + width * height
    if len(raw_bytes) != expected_size:
        raise ValueError(f"RAW size mismatch: expected {expected_size}, got {len(raw_bytes)}")
    palette = raw_bytes[RAW_HEADER:RAW_HEADER + PALETTE_BYTES]
    pixels = raw_bytes[RAW_HEADER + PALETTE_BYTES:]
    return encode_indexed_png(width, height, palette, pixels, transparent_zero=False)


def par_to_png(par_bytes, palette):
    size = len(par_bytes)
    offset = 0
    rows = []
    width = None

    while offset < size:
        if size - offset < PAR_ROW_HEADER + RUN_HEADER:
            raise ValueError(f"Truncated PAR row at {offset:#x}")
        link, = unpack_from("<I", par_bytes, offset)
        nxt = size if link == 0xFFFFFFFF else link
        if nxt > size or (link != 0xFFFFFFFF and nxt == size) or nxt <= offset or nxt - offset < PAR_ROW_HEADER + RUN_HEADER:
            raise ValueError(f"Invalid PAR row link at {offset:#x}")

        start = offset + PAR_ROW_HEADER
        at = start
        length = 0
        last = 0
        literal = False
        runs = []
        while nxt - at >= RUN_HEADER:
            run, = unpack_from("<H", par_bytes, at + 2)
            if run == 0 or (at == start and run < LEFT_GUARD):
                raise ValueError(f"Invalid PAR run at {at:#x}")
            at += RUN_HEADER
            if literal:
                if run > nxt - at:
                    raise ValueError(f"Truncated PAR literal at {at:#x}")
                lit = par_bytes[at:at + run]
                if 0 in lit:
                    raise ValueError(f"PAR literal contains reserved transparent index 0 at {at:#x}")
                runs.append((True, lit))
                at += run
            else:
                runs.append((False, run))
            length += run
            last = run
            literal = not literal

        if not literal or last < RIGHT_GUARD or length <= LEFT_GUARD + RIGHT_GUARD:
            raise ValueError(f"Invalid PAR row termination at {offset:#x}")

        row_width = length - LEFT_GUARD - RIGHT_GUARD
        if width is None:
            width = row_width
        elif row_width != width:
            raise ValueError(f"Inconsistent PAR row width {row_width}, expected {width}")

        row = bytearray(width)
        x = runs[0][1] - LEFT_GUARD
        for is_lit, payload in runs[1:]:
            if is_lit:
                row[x:x + len(payload)] = payload
                x += len(payload)
            else:
                x += payload
        rows.append(row)
        offset = nxt

    if not rows or not width:
        raise ValueError("Empty PAR image")
    pixels = b"".join(rows)
    return encode_indexed_png(width, len(rows), palette, pixels, transparent_zero=True)


def zero_png_pixels(png_bytes):
    if len(png_bytes) < len(PNG_SIGNATURE) or png_bytes[:8] != PNG_SIGNATURE:
        raise ValueError("Invalid PNG signature")
    pos = 8
    width = height = 0
    palette = None
    while pos + 8 <= len(png_bytes):
        length, tag = unpack_from(">I4s", png_bytes, pos)
        pos += 8
        if pos + length + 4 > len(png_bytes):
            raise ValueError("Truncated PNG chunk")
        payload = png_bytes[pos:pos + length]
        pos += length + 4
        if tag == b"IHDR":
            if length != 13:
                raise ValueError("Invalid IHDR chunk")
            width, height, depth, color_type, *_ = unpack_from(">IIBBBBB", payload)
            if depth != 8 or color_type != 3 or width == 0 or height == 0:
                raise ValueError("Expected 8-bit indexed PNG")
        elif tag == b"PLTE":
            if length == 0 or length % 3 != 0 or length > PALETTE_BYTES:
                raise ValueError("Invalid PLTE chunk")
            palette = payload.ljust(PALETTE_BYTES, b"\x00")
        elif tag == b"IEND":
            break
    if not width or not height or palette is None:
        raise ValueError("Missing IHDR or PLTE in PNG")
    return encode_indexed_png(width, height, palette, bytes(width * height), transparent_zero=False)


def logo_dat_to_pngs(logo_bytes):
    pos = 0
    pngs = []
    while pos < len(logo_bytes):
        if len(logo_bytes) - pos < 4 + PALETTE_BYTES:
            raise ValueError(f"Truncated LOGO.DAT record at {pos:#x}")
        w, h = unpack_from("<HH", logo_bytes, pos)
        if w != 320 or h == 0 or h > 200:
            raise ValueError(f"Unexpected LOGO.DAT dimensions {w}x{h}")
        record_size = 4 + PALETTE_BYTES + w * h
        if len(logo_bytes) - pos < record_size:
            raise ValueError(f"Truncated LOGO.DAT pixels at {pos:#x}")
        palette = logo_bytes[pos + 4:pos + 4 + PALETTE_BYTES]
        pixels = logo_bytes[pos + 4 + PALETTE_BYTES:pos + record_size]
        pngs.append(encode_indexed_png(w, h, palette, pixels, transparent_zero=False))
        pos += record_size
    if len(pngs) != 2 or pos != len(logo_bytes):
        raise ValueError(f"Expected 2 records in LOGO.DAT, got {len(pngs)}")
    return pngs


def cod_to_png(cod_bytes, width, height, count, palette):
    if not count or count > len(cod_bytes) // 8 or not width or not height:
        raise ValueError("Invalid COD dimensions or header")
    body = memoryview(cod_bytes)[count * 8:]
    body_len = len(body)
    raster = bytearray(width * height * count)
    frame_size = width * height

    for glyph in range(count):
        pixel, cmd = unpack_from("<II", cod_bytes, glyph * 8)
        pixel_end = cmd
        if pixel > cmd or cmd >= body_len:
            raise ValueError(f"Invalid COD offsets for glyph {glyph}")
        base = glyph * frame_size
        x = y = 0
        while True:
            if cmd >= body_len:
                raise ValueError(f"Unexpected end of COD commands at glyph {glyph}")
            op = body[cmd]
            cmd += 1
            if op == 0xC3:
                break
            if op == 0x03:
                if cmd >= body_len or body[cmd] != 0xFA or x != width or y >= height:
                    raise ValueError(f"Invalid COD newline at glyph {glyph}")
                cmd += 1
                x = 0
                y += 1
            elif op in (0xA4, 0xA5):
                run = 1 if op == 0xA4 else 4
                if run > width - x or run > pixel_end - pixel or y >= height:
                    raise ValueError(f"Invalid COD literal run at glyph {glyph}")
                dst = base + y * width + x
                raster[dst:dst + run] = body[pixel:pixel + run]
                x += run
                pixel += run
            elif op == 0x47:
                x += 1
            elif op in (0x83, 0x81):
                length = 1 if op == 0x83 else 4
                if body_len - cmd < 1 + length or body[cmd] != 0xC7:
                    raise ValueError(f"Invalid COD skip at glyph {glyph}")
                cmd += 1
                skip = body[cmd] if length == 1 else unpack_from("<I", body, cmd)[0]
                if skip > width - x:
                    raise ValueError(f"COD skip exceeds row width at glyph {glyph}")
                cmd += length
                x += skip
            else:
                raise ValueError(f"Unknown COD opcode {op:#x} at glyph {glyph}")
            if x > width:
                raise ValueError(f"COD row overflow at glyph {glyph}")

    return encode_indexed_png(width, height * count, palette, bytes(raster), transparent_zero=True)


def _maw_image_at(maw_bytes, offset, header):
    if offset > len(maw_bytes) or len(maw_bytes) - offset < header:
        raise ValueError(f"Incomplete MAW sprite header at {offset:#x}")
    dim = 0 if header == 4 else 8
    if header != 4 and maw_bytes[offset:offset + 6] != b"mhwanh":
        raise ValueError(f"Invalid MAW image signature at {offset:#x}")
    w, h = unpack_from(">HH", maw_bytes, offset + dim)
    length = w * h
    if not w or not h or length > len(maw_bytes) - offset - header:
        raise ValueError(f"Truncated MAW pixels at {offset:#x}")
    start = offset + header
    return w, h, maw_bytes[start:start + length]


def maw_motion_frames(maw_bytes, *, is_body):
    frames = []
    offset = 0
    header = 12 if is_body else 4
    while offset < len(maw_bytes):
        w, h, pixels = _maw_image_at(maw_bytes, offset, header)
        frames.append((w, h, bytearray(pixels)))
        offset += len(pixels) + (12 + 6 * h if is_body else 4)
    if offset != len(maw_bytes) or len(frames) != 27:
        raise ValueError(f"Expected 27 complete MAW motion frames, got {len(frames)}")
    return frames


def apply_car_details(frames, directory, pixels, parts, phase):
    record_size = 4 + parts * 8
    if len(directory) != len(frames) * record_size:
        raise ValueError("Invalid car detail directory size")
    patched = [(w, h, bytearray(buf)) for w, h, buf in frames]
    for i, (w, h, buf) in enumerate(patched):
        rec_at = i * record_size
        offset, = unpack_from("<I", directory, rec_at)
        for part in range(parts):
            rect_at = rec_at + 4 + part * 8
            if unpack_from("<I", directory, rect_at)[0] == 0xFFFFFFFF:
                continue
            x, y, rw, rh = unpack_from("<HHHH", directory, rect_at)
            area = rw * rh
            if x + rw > w or y + rh > h or offset > len(pixels) or area > (len(pixels) - offset) // 2:
                raise ValueError(f"Invalid car detail rectangle in frame {i}")
            for dy in range(rh):
                for dx in range(rw):
                    idx = (y + dy) * w + x + dx
                    if buf[idx]:
                        buf[idx] = (pixels[offset + phase * area + dy * rw + dx] + 32) & 0xFF
            offset += 2 * area
    return patched


def maw_indexed_frames(maw_bytes, count, base, header):
    if len(maw_bytes) < base or count > (base - 4) // 4:
        raise ValueError("Incomplete MAW directory")
    frames = []
    for i in range(count):
        rel, = unpack_from("<I", maw_bytes, i * 4 + 4)
        frames.append(_maw_image_at(maw_bytes, base + rel, header))
    return frames


def maw_object_contacts_text(maw_bytes, count=29):
    if len(maw_bytes) < 120 or count > (120 - 4) // 4:
        raise ValueError("Incomplete OBJS MAW directory")
    lines = ["# H id sprite_height sound | id kind param depth left top right bottom\n"]
    for obj_id in range(count):
        rel, = unpack_from("<I", maw_bytes, obj_id * 4 + 4)
        offset = 120 + rel
        if offset > len(maw_bytes) or len(maw_bytes) - offset < 72 or maw_bytes[offset + 32:offset + 36] != b"TANG":
            raise ValueError(f"Missing TANG contact descriptor for object {obj_id}")
        _, sprite_height = unpack_from(">HH", maw_bytes, offset + 8)
        desc = maw_bytes[offset + 36:offset + 72]
        flags, depth = unpack_from("<HH", desc, 0)
        kind = flags >> 12
        param = (flags >> 8) & 15
        sound = (flags >> 4) & 15
        lines.append(f"H {obj_id} {sprite_height} {sound}\n")
        for box in range(4):
            left, top, right, bottom = unpack_from("<hhhh", desc, 4 + box * 8)
            if (left == -32768 and top == -32768) or (left == -1 and top == -1):
                break
            if left > right:
                raise ValueError(f"Invalid contact bounds for object {obj_id}")
            lines.append(f"{obj_id} {kind} {param} {depth} {left} {top} {right} {bottom}\n")
    return "".join(lines)

