"""Read the player clocks from the recorded, indexed VGA frames near the timeout."""
import gzip
from pathlib import Path

REF = Path(__file__).resolve().parent.parent / "2026-12-16-menu-cups/recorded"
# The three END screens in the preceding test set contain all ten digits.
EXAMPLES = [("amateur-24000", 16, "033217"), ("amateur-41000", 16, "032495"),
            ("pro-am-23000", 16, "044884"), ("pro-am-23000", 52, "005361")]


def masks(data, top):
    for left in (4, 12, 28, 36, 52, 60):
        yield bytes(data[y*320+x] == 0xf5 for y in range(top, top+8) for x in range(left, left+8))


def reference():
    digits = {}
    for run, top, label in EXAMPLES:
        data = gzip.decompress((REF / run / "END.VGA.gz").read_bytes())
        for glyph, digit in zip(masks(data, top), label, strict=True):
            if not any(glyph) or digits.setdefault(glyph, digit) != digit:
                raise ValueError((run, digit))
    if len(digits) != 10 or len(set(digits.values())) != 10:
        raise ValueError("incomplete clock reference")
    return digits


def read_clocks(data, digits):
    def clock(top):
        text = "".join(digits.get(mask, "?") for mask in masks(data, top))
        return f"{text[:2]}:{text[2:4]}.{text[4:]}"
    return [clock(y) for y in (16, 34, 52)]


def display(ticks):
    return f"{ticks//4200:02d}:{ticks//70%60:02d}.{((ticks%70)*0x16db6)>>16:02d}"
