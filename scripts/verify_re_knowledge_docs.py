#!/usr/bin/env python3
"""Verify the game knowledge base and optionally copy its pages."""

import argparse
from collections import Counter
from pathlib import Path
import re
from tempfile import NamedTemporaryFile
import unicodedata
from urllib.parse import unquote, urlsplit


PROJECT = Path(__file__).resolve().parents[1]
INDEX = Path("README.md")
EVIDENCE = Path("evidence.md")
PHASE_ONE = (INDEX, Path("architecture/game-runtime.md"), Path("scenes/README.md"))
ROAD_PAGES = (Path("scenes/road/README.md"), Path("scenes/road/simulation.md"))
MEDIA_PAGES = (
    Path("subsystems/resource-loading.md"),
    Path("scenes/road/rendering.md"),
    Path("subsystems/sound.md"),
)
PHASE_PAGES = {
    1: PHASE_ONE,
    2: PHASE_ONE + ROAD_PAGES,
    3: PHASE_ONE + ROAD_PAGES + MEDIA_PAGES,
    4: PHASE_ONE + ROAD_PAGES + MEDIA_PAGES + (EVIDENCE,),
}
LINK = re.compile(r'\]\(\s*(?:<([^>]+)>|([^\s)]+))(?:\s+"[^"]*")?\s*\)')
ANCHOR = re.compile(r"""<a\s+(?:id|name)\s*=\s*["']([^"']+)["']""", re.I)
FENCE = re.compile(r"^ {0,3}(`{3,}|~{3,})")


def heading_id(heading):
    """Form the Markdown heading fragment, preserving Thai letters and marks."""
    value = heading.replace("`", "").strip().lower()
    return "".join(
        char for char in value
        if char in "-_ " or unicodedata.category(char)[0] in "LNM"
    ).replace(" ", "-")


def read_page(path):
    anchors = set()
    headings = Counter()
    links = []
    fence = ""
    for number, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        if fence:
            if line.strip().startswith(fence) and set(line.strip()) == {fence[0]}:
                fence = ""
            continue
        marker = FENCE.match(line)
        if marker:
            fence = marker[1]
            continue
        heading = re.match(r"^ {0,3}#{1,6}\s+(.+?)(?:\s+#+)?\s*$", line)
        names = []
        if heading:
            base = heading_id(heading[1])
            count = headings[base]
            headings[base] += 1
            names.append(f"{base}-{count}" if count else base)
        prose = re.sub(r"(`+)(.+?)\1", "", line)
        names.extend(ANCHOR.findall(prose))
        for name in names:
            if name in anchors:
                raise ValueError(f"{path}:{number}: duplicate anchor {name!r}")
            anchors.add(name)
        for match in LINK.finditer(prose):
            links.append((number, match[1] or match[2]))
    return anchors, links


def page_list(root, phase):
    required = PHASE_PAGES[phase]
    if phase != 4:
        return required
    # Keep the original chapters mandatory and validate new chapters as they are added.
    discovered = {p.relative_to(root) for p in root.rglob("*")
                  if p.suffix.lower() == ".md" and not p.is_dir()}
    return (*required, *sorted(discovered.difference(required)))


def verify(root, phase):
    root = root.resolve()
    pages = {}
    for page in page_list(root, phase):
        path = root / page
        if not path.resolve().is_relative_to(root):
            raise ValueError(f"{path}: page resolves outside the docs directory")
        pages[page] = read_page(path)

    graph = {page: set() for page in pages}
    checked = 0
    for page, (_, links) in pages.items():
        cites_evidence = False
        for line, href in links:
            url = urlsplit(href)
            if url.scheme in {"https", "http", "mailto"}:
                continue
            where = f"{page}:{line}: {href}"
            target = Path(unquote(url.path))
            if url.scheme or url.netloc or target.is_absolute():
                raise ValueError(f"{where}: expected a relative document link")
            relative = page.parent / target if url.path else page
            resolved = (root / relative).resolve()
            if not resolved.is_relative_to(root):
                raise ValueError(f"{where}: target is outside the docs directory")
            dest = resolved.relative_to(root)
            if dest not in pages:
                raise ValueError(f"{where}: target is outside the phase {phase} pages")
            if url.fragment and unquote(url.fragment) not in pages[dest][0]:
                raise ValueError(f"{where}: anchor does not exist")
            if dest == EVIDENCE and url.fragment:
                cites_evidence = True
            graph[page].add(dest)
            checked += 1
        if phase == 4 and page != EVIDENCE and not cites_evidence:
            raise ValueError(f"{page}: expected a link to a specific record in {EVIDENCE}")

    reached = set()
    pending = [INDEX]
    while pending:
        page = pending.pop()
        if page not in reached:
            reached.add(page)
            # Chapters must be discoverable through the architectural navigation.
            if page != EVIDENCE:
                pending.extend(graph[page] - reached)
    missing = set(pages) - reached
    if missing:
        names = ", ".join(str(page) for page in sorted(missing))
        raise ValueError(f"Unreachable from {INDEX}: {names}")
    print(f"{root}: {len(pages)} phase {phase} pages, {checked} local links verified")


def copy_pages(source, destination, phase):
    destination = destination.resolve()
    pages = page_list(source, phase)
    if phase == 4:
        if source.resolve() in destination.parents:
            raise ValueError(f"{destination}: copying inside the source would duplicate its pages")
        extra = set(page_list(destination, phase)) - set(pages)
        if extra:
            raise ValueError(f"{destination}: unexpected Markdown pages: {sorted(extra)}")
    for page in pages:
        path = destination / page
        if not path.resolve().is_relative_to(destination):
            raise ValueError(f"{path}: copy would leave the docs directory")
        if path.exists() and not path.is_file():
            raise ValueError(f"{path}: expected a file")
        if path.parent.exists() and not path.parent.is_dir():
            raise ValueError(f"{path.parent}: expected a directory")
    for page in pages:
        path = destination / page
        data = (source / page).read_bytes()
        if path.is_file() and path.read_bytes() == data:
            continue
        path.parent.mkdir(parents=True, exist_ok=True)
        temp = NamedTemporaryFile(dir=path.parent, delete=False)
        tmp = Path(temp.name)
        try:
            with temp:
                temp.write(data)
            tmp.chmod(0o644)
            tmp.replace(path)
        finally:
            tmp.unlink(missing_ok=True)
    verify(destination, phase)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--phase", type=int, choices=PHASE_PAGES, default=4,
                        help="check the entire knowledge base (4, default) or a legacy edition (1-3)")
    parser.add_argument("--docs", type=Path, default=PROJECT / "docs/knowledge")
    parser.add_argument("--copy-to", type=Path, metavar="DOCS",
                        help="copy the checked files here and verify them again")
    args = parser.parse_args()
    phase = args.phase
    try:
        verify(args.docs, phase)
        if args.copy_to:
            copy_pages(args.docs, args.copy_to, phase)
    except (OSError, UnicodeError, ValueError) as error:
        parser.exit(1, f"Verification failed: {error}\n")


if __name__ == "__main__":
    main()
