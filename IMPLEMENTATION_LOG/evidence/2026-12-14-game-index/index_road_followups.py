#!/usr/bin/env python3
"""Index the ROAD targets outside the scope of the retained drive call map."""

from collections import defaultdict
import csv
from pathlib import Path
import re
import sys


LOG = Path(__file__).resolve().parents[2]
EDGES = LOG / "evidence/2026-12-06-road-drive-call-map/call-edges.csv"


def main():
    groups = defaultdict(list)
    with EDGES.open(newline="") as source:
        for edge in csv.DictReader(source):
            if edge["target_scope"] == "outside_routine_set":
                groups[int(edge["target_le"], 16)].append(edge)

    # The initial call-map notes repeat the input addresses. Search later ROAD
    # notes for leads to studies with a narrower scope.
    notes = {
        path.name: path.read_text()
        for path in sorted(LOG.glob("2026-12-*-road-*.md"))
        if "2026-12-07" <= path.name < "2026-12-14"
    }
    writer = csv.writer(sys.stdout, lineterminator="\n")
    writer.writerow(("target_le", "callers_le", "sites_le", "edge_kinds", "notes_mentioning_offset", "review_status"))
    for target, edges in sorted(groups.items()):
        address = re.compile(rf"(?i)(?<!\w)0x0*{target:x}(?![0-9a-f])")
        references = [name for name, note in notes.items() if address.search(note)]
        writer.writerow((
            hex(target),
            " ".join(dict.fromkeys(edge["caller_le"] for edge in edges)),
            " ".join(edge["site_le"] for edge in edges),
            " ".join(dict.fromkeys(edge["kind"] for edge in edges)),
            " ".join(references),
            "CHECK_REFERENCES" if references else "OPEN",
        ))


if __name__ == "__main__":
    main()
