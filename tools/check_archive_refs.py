#!/usr/bin/env python3
"""Fail when live game code, tests or tools reference archived files or item ids.

Archived material lives in `archive/` (code, data, tests, tools) and
`art/archive/` (images). Both carry `.gdignore`, so Godot never imports them.
This check keeps them from coming back by accident:

1. Any path into `archive/` or `art/archive/` inside a scanned file is an error.
   Comments in .gd/.py/.gdshader are skipped, so a note like
   "## archived in art/archive/map-cu/" stays allowed.
2. Any archived item id written as a quoted string ("id" or 'id') is an error.
   Ids come from every `archived_ids.txt` under the two archive roots: one id
   per line, `#` starts a comment.

Usage: python3 -I tools/check_archive_refs.py [--root DIR]
Exit 0 when clean, 1 when references are found.
"""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

ARCHIVE_ROOTS = ("archive", "art/archive")
SCAN_DIRS = ("equipment", "ui", "battle", "tests", "tools")
SCAN_SUFFIXES = {".gd", ".tscn", ".tres", ".py", ".json", ".gdshader", ".cfg", ".godot"}
SKIP_PARTS = {".godot", ".git", "captures", "archive", "__pycache__"}
SELF = Path(__file__).resolve()

PATH_RE = re.compile(r"(?<![\w/])(?:res://)?(?:art/)?archive/")
COMMENT_SUFFIXES = {".gd", ".py", ".gdshader", ".cfg", ".godot"}


def load_ids(root: Path) -> dict[str, str]:
    ids: dict[str, str] = {}
    for base in ARCHIVE_ROOTS:
        for f in sorted((root / base).rglob("archived_ids.txt")):
            for line in f.read_text(encoding="utf-8").splitlines():
                item = line.split("#", 1)[0].strip()
                if item:
                    ids[item] = str(f.relative_to(root))
    return ids


def scan_files(root: Path) -> list[Path]:
    files: list[Path] = []
    for d in SCAN_DIRS:
        base = root / d
        if base.is_dir():
            files += [p for p in base.rglob("*") if p.is_file()]
    # Scenes, resources and project settings outside the scan dirs.
    for suffix in (".tscn", ".tres"):
        files += list(root.rglob(f"*{suffix}"))
    if (root / "project.godot").is_file():
        files.append(root / "project.godot")
    out = []
    seen = set()
    for p in files:
        rel = p.relative_to(root)
        if p.suffix not in SCAN_SUFFIXES or p.resolve() == SELF:
            continue
        if any(part in SKIP_PARTS for part in rel.parts[:-1]):
            continue
        if rel not in seen:
            seen.add(rel)
            out.append(p)
    return sorted(out)


def strip_comment(line: str, suffix: str) -> str:
    """Drop a trailing # or ; comment that is not inside a string literal."""
    if suffix not in COMMENT_SUFFIXES:
        return line
    marks = ";#" if suffix in {".cfg", ".godot"} else "#"
    quote = ""
    i = 0
    while i < len(line):
        c = line[i]
        if quote:
            if c == "\\":
                i += 1
            elif c == quote:
                quote = ""
        elif c in "\"'":
            quote = c
        elif c in marks:
            return line[:i]
        i += 1
    return line


def check(root: Path) -> list[str]:
    ids = load_ids(root)
    id_re = None
    if ids:
        alt = "|".join(re.escape(i) for i in sorted(ids, key=len, reverse=True))
        id_re = re.compile(r"([\"'])(" + alt + r")\1")
    problems = []
    for p in scan_files(root):
        try:
            text = p.read_text(encoding="utf-8")
        except (UnicodeDecodeError, OSError):
            continue
        rel = p.relative_to(root)
        for n, raw in enumerate(text.splitlines(), 1):
            line = strip_comment(raw, p.suffix)
            if PATH_RE.search(line):
                problems.append(f"{rel}:{n}: path into archive: {raw.strip()[:120]}")
            if id_re:
                for m in id_re.finditer(line):
                    src = ids[m.group(2)]
                    problems.append(f"{rel}:{n}: archived id '{m.group(2)}' ({src})")
    return problems


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n", 1)[0])
    ap.add_argument("--root", default=Path(__file__).resolve().parent.parent, type=Path)
    args = ap.parse_args()
    root = args.root.resolve()
    problems = check(root)
    ids = load_ids(root)
    if problems:
        print("\n".join(problems))
        print(f"\n{len(problems)} reference(s) to archived material. "
              "Archived files and ids must not be loaded, copied or reused unless the user asks.")
        return 1
    print(f"check_archive_refs: clean ({len(ids)} archived id(s), {len(scan_files(root))} files scanned)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
