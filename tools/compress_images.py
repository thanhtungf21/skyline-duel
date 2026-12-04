#!/usr/bin/env python3
"""Shrink screenshot and preview PNGs before they are pushed.

Each PNG is reduced to a 256-colour palette and saved with PNG optimisation, keeping its name and path so
Markdown links stay valid. A file is rewritten only when the result is smaller. Game art under art/ is left
alone unless --allow-art is given, because sprites and atlases need their full colour.

Usage:
  tools/compress_images.py PATH [PATH ...]      # files or folders
  tools/compress_images.py --since origin/main  # PNGs added or changed in REF..HEAD and the working tree
  tools/compress_images.py --check --since REF  # report only; exit 1 if something could still shrink
"""
import argparse
import io
import subprocess
import sys
from pathlib import Path

from PIL import Image

# Below this saving a file is considered already compressed.
MIN_SAVING = 0.05


def changed_pngs(ref: str) -> list[Path]:
    def lines(*cmd: str) -> list[str]:
        return subprocess.run(cmd, check=True, capture_output=True, text=True).stdout.splitlines()

    names = set(lines("git", "diff", "--name-only", "--diff-filter=AM", f"{ref}...HEAD"))
    names |= set(lines("git", "diff", "--name-only", "--diff-filter=AM", "HEAD"))
    names |= set(lines("git", "ls-files", "--others", "--exclude-standard"))
    return sorted(Path(n) for n in names if n.lower().endswith(".png") and Path(n).exists())


def collect(paths: list[str]) -> list[Path]:
    found: list[Path] = []
    for raw in paths:
        path = Path(raw)
        found.extend(sorted(path.rglob("*.png")) if path.is_dir() else [path])
    return found


def shrink(path: Path) -> bytes | None:
    image = Image.open(path)
    if image.mode == "P":
        return None
    has_alpha = image.mode in ("RGBA", "LA") or "transparency" in image.info
    image = image.convert("RGBA" if has_alpha else "RGB")
    palette = image.quantize(256, method=Image.Quantize.FASTOCTREE)
    buffer = io.BytesIO()
    palette.save(buffer, "PNG", optimize=True)
    data = buffer.getvalue()
    return data if len(data) < path.stat().st_size * (1.0 - MIN_SAVING) else None


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("paths", nargs="*")
    parser.add_argument("--since", metavar="REF", help="compress PNGs added or changed since REF")
    parser.add_argument("--check", action="store_true", help="report without writing")
    parser.add_argument("--allow-art", action="store_true", help="also compress files under art/")
    args = parser.parse_args()
    if not args.since and not args.paths:
        parser.error("give PATHs or --since REF")
    files = (changed_pngs(args.since) if args.since else []) + collect(args.paths)
    if not files:
        print("no PNG to compress")
        return 0
    before = after = pending = 0
    for path in dict.fromkeys(files):
        if path.parts and path.parts[0] == "art" and not args.allow_art:
            print(f"skip (game art) {path}")
            continue
        size = path.stat().st_size
        data = shrink(path)
        before += size
        if data is None:
            after += size
            continue
        after += len(data)
        pending += 1
        if not args.check:
            path.write_bytes(data)
        print(f"{'would shrink' if args.check else 'shrunk'} {path}: {size // 1024} KB -> {len(data) // 1024} KB")
    print(f"total {before // 1024} KB -> {after // 1024} KB")
    return 1 if args.check and pending else 0


if __name__ == "__main__":
    sys.exit(main())
