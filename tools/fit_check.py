#!/usr/bin/env python3
"""Check a hair, hat, glasses or outfit image against the standard body before it is fitted.

Every wearable is drawn over the mannequin of its slot, on the slot's fixed canvas, so the
attachment point and scale come from the canvas and never from the item's own bounds. This tool
blocks technical faults and reports style figures for the reviewer:

  FAIL  canvas size differs from the slot canvas
  FAIL  drawn pixels touch the canvas edge (the art was cut off)
  INFO  coverage of each report zone, e.g. how much of the nape the hair covers
  WARN  drawn pixels inside a keep-clear zone, e.g. hair over the eyes

Coverage is never a failure: a hairstyle that leaves the nape bare on purpose is valid. The reviewer
decides from the figures and the preview.

The standard body lives in a fit file (JSON) next to its mannequin and zone masks:

  {
    "body": "chuan",
    "canvases": {"head_side": {"size": [1024, 1024], "mannequin": "head_side.png"}},
    "kinds": {
      "hair_side": {
        "canvas": "head_side",
        "report": {"sọ": "zones/head_side-so.png", "gáy": "zones/head_side-gay.png"},
        "keep_clear": {"mặt": "zones/head_side-mat.png"}
      }
    }
  }

Mask PNGs have the canvas size; a pixel belongs to the zone where its alpha (or, without alpha,
its luminance) is at least 128. Paths are relative to the fit file.

Usage:
  tools/fit_check.py ITEM.png --fit FIT.json --kind hair_side
  tools/fit_check.py HEAD_WITH_HAIR.png --fit FIT.json --kind hair_side --over-mannequin
  tools/fit_check.py ITEM.png --fit FIT.json --kind hair_side --preview OUT.png
  tools/fit_check.py --self-test

--over-mannequin takes an image drawn by editing the mannequin itself (hair painted onto the bald
head) and keeps only the pixels that differ from the mannequin. Exit status is 1 when a check fails.
"""
import argparse
import json
import sys
import tempfile
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw

# A pixel counts as drawn, or as part of a zone, from this alpha upwards.
SOLID = 128
# Drawn pixels this close to the canvas edge mean the art was clipped.
EDGE_MARGIN = 2
# Share of a keep-clear zone that may be covered before it is reported.
KEEP_CLEAR_RATIO = 0.005
# Per-channel difference that separates a painted pixel from the mannequin.
DIFF_TOLERANCE = 24


def solid(mask: Image.Image) -> Image.Image:
    """Return a 1-bit-like L image: 255 where the mask is set."""
    if mask.mode in ("RGBA", "LA") or "transparency" in mask.info:
        channel = mask.convert("RGBA").getchannel("A")
    else:
        channel = mask.convert("L")
    return channel.point(lambda v: 255 if v >= SOLID else 0)


def count(mask: Image.Image) -> int:
    return mask.histogram()[255]


def layer_over(item: Image.Image, mannequin: Image.Image) -> Image.Image:
    """Keep the pixels the artist painted over the mannequin; clear the rest."""
    item = item.convert("RGBA")
    base = mannequin.convert("RGBA")
    diff = ImageChops.difference(item, base)
    changed = None
    for channel in diff.split():
        part = channel.point(lambda v: 255 if v > DIFF_TOLERANCE else 0)
        changed = part if changed is None else ImageChops.lighter(changed, part)
    out = item.copy()
    out.putalpha(ImageChops.multiply(item.getchannel("A"), changed))
    return out


def load_kind(fit_path: Path, kind: str) -> tuple[dict, dict, Path]:
    fit = json.loads(fit_path.read_text(encoding="utf-8"))
    if kind not in fit.get("kinds", {}):
        raise SystemExit(f"{fit_path}: no kind '{kind}'. Known: {', '.join(fit.get('kinds', {}))}")
    spec = fit["kinds"][kind]
    canvas = fit["canvases"][spec["canvas"]]
    return spec, canvas, fit_path.parent


def check(item: Image.Image, spec: dict, canvas: dict, root: Path) -> dict:
    """Run every check and return the findings; 'ok' is False when a check fails."""
    size = tuple(canvas["size"])
    result = {"ok": True, "fail": [], "warn": [], "coverage": {}, "keep_clear": {}}
    if item.size != size:
        result["ok"] = False
        result["fail"].append(f"canvas {item.size[0]}×{item.size[1]}, expected {size[0]}×{size[1]}")
        return result

    drawn = solid(item)
    margin = int(spec.get("edge_margin", EDGE_MARGIN))
    inner = Image.new("L", size, 255)
    ImageDraw.Draw(inner).rectangle(
        (margin, margin, size[0] - 1 - margin, size[1] - 1 - margin), fill=0)
    at_edge = count(ImageChops.multiply(drawn, inner))
    if at_edge:
        result["ok"] = False
        result["fail"].append(f"{at_edge} px touch the canvas edge (art cut off); widen the canvas or redraw")

    for name, path in spec.get("report", {}).items():
        zone = solid(Image.open(root / path))
        area = count(zone)
        covered = count(ImageChops.multiply(drawn, zone))
        result["coverage"][name] = round(covered / area, 3) if area else None

    for name, path in spec.get("keep_clear", {}).items():
        zone = solid(Image.open(root / path))
        area = count(zone)
        covered = count(ImageChops.multiply(drawn, zone))
        share = covered / area if area else 0.0
        result["keep_clear"][name] = round(share, 3)
        if share > float(spec.get("keep_clear_ratio", KEEP_CLEAR_RATIO)):
            result["warn"].append(
                f"covers {share:.0%} of '{name}'; needs the reviewer's explicit approval")
    return result


def preview(item: Image.Image, spec: dict, canvas: dict, root: Path, out: Path) -> None:
    """Mannequin, zones tinted, item on top: one image for the reviewer."""
    base = Image.new("RGBA", item.size, (255, 255, 255, 255))
    mannequin = canvas.get("mannequin")
    if mannequin:
        base.alpha_composite(Image.open(root / mannequin).convert("RGBA"))
    tints = [(0, 160, 255, 70), (0, 200, 120, 70), (255, 170, 0, 70)]
    for index, path in enumerate(spec.get("report", {}).values()):
        base.alpha_composite(_tint(root / path, tints[index % len(tints)]))
    for path in spec.get("keep_clear", {}).values():
        base.alpha_composite(_tint(root / path, (255, 40, 60, 90)))
    shown = item.convert("RGBA")
    shown.putalpha(shown.getchannel("A").point(lambda v: v * 3 // 4))
    base.alpha_composite(shown)
    base.save(out)


def _tint(path: Path, color: tuple) -> Image.Image:
    zone = solid(Image.open(path))
    layer = Image.new("RGBA", zone.size, color[:3] + (0,))
    layer.putalpha(zone.point(lambda v: color[3] if v else 0))
    return layer


def report(name: str, result: dict) -> str:
    lines = [f"{name}: {'OK' if result['ok'] else 'FAIL'}"]
    lines += [f"  FAIL {text}" for text in result["fail"]]
    lines += [f"  WARN {text}" for text in result["warn"]]
    for zone, share in result["coverage"].items():
        lines.append(f"  INFO covers {zone}: {'—' if share is None else f'{share:.0%}'}")
    return "\n".join(lines)


def self_test() -> None:
    """Build a tiny mannequin and zones, then check the cases the rules promise."""
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        size = (100, 100)
        head = Image.new("RGBA", size)
        ImageDraw.Draw(head).ellipse((25, 20, 75, 80), fill=(250, 200, 170, 255))
        head.save(root / "head.png")
        zones = {"so": (25, 20, 75, 45), "gay": (25, 45, 40, 70), "mat": (55, 50, 75, 65)}
        for name, box in zones.items():
            mask = Image.new("L", size, 0)
            ImageDraw.Draw(mask).rectangle(box, fill=255)
            mask.save(root / f"{name}.png")
        fit = {"canvases": {"head": {"size": list(size), "mannequin": "head.png"}},
               "kinds": {"hair": {"canvas": "head", "report": {"sọ": "so.png", "gáy": "gay.png"},
                                  "keep_clear": {"mặt": "mat.png"}}}}
        (root / "fit.json").write_text(json.dumps(fit), encoding="utf-8")
        spec, canvas, base = load_kind(root / "fit.json", "hair")

        def hair(boxes: list) -> Image.Image:
            image = Image.new("RGBA", size)
            for box in boxes:
                ImageDraw.Draw(image).rectangle(box, fill=(120, 60, 30, 255))
            return image

        full = check(hair([(22, 16, 78, 46), (22, 46, 40, 72)]), spec, canvas, base)
        assert full["ok"] and not full["warn"], full
        assert full["coverage"]["sọ"] == 1.0 and full["coverage"]["gáy"] == 1.0, full

        # A deliberately bare nape is valid: reported, not failed.
        bare = check(hair([(22, 16, 78, 46)]), spec, canvas, base)
        assert bare["ok"] and bare["coverage"]["gáy"] < 0.1, bare

        # Big fluffy hair is valid while it stays inside the canvas.
        fluffy = check(hair([(4, 3, 96, 46), (4, 46, 40, 90)]), spec, canvas, base)
        assert fluffy["ok"], fluffy

        clipped = check(hair([(0, 10, 78, 46)]), spec, canvas, base)
        assert not clipped["ok"] and "edge" in clipped["fail"][0], clipped

        wrong = check(Image.new("RGBA", (90, 100)), spec, canvas, base)
        assert not wrong["ok"] and "canvas" in wrong["fail"][0], wrong

        fringe = check(hair([(22, 16, 78, 60)]), spec, canvas, base)
        assert fringe["ok"] and fringe["warn"], fringe

        # Hair painted onto the mannequin itself is separated from the head.
        painted = head.copy()
        ImageDraw.Draw(painted).rectangle((22, 16, 78, 46), fill=(120, 60, 30, 255))
        layer = layer_over(painted, head)
        over = check(layer, spec, canvas, base)
        assert over["ok"] and over["coverage"]["sọ"] == 1.0 and over["coverage"]["gáy"] < 0.1, over
        assert layer.getpixel((50, 70))[3] == 0, "untouched head pixels must be cleared"

        preview(layer, spec, canvas, base, root / "preview.png")
        assert Image.open(root / "preview.png").size == size
    print("fit_check self-test: PASS")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("items", nargs="*", type=Path, help="item PNGs on the slot canvas")
    parser.add_argument("--fit", type=Path, help="fit file of the standard body")
    parser.add_argument("--kind", help="item kind in the fit file, e.g. hair_side")
    parser.add_argument("--over-mannequin", action="store_true",
                        help="items were painted onto the mannequin; keep only the painted pixels")
    parser.add_argument("--preview", type=Path, help="write a review image (one item only)")
    parser.add_argument("--json", action="store_true", help="print results as JSON")
    parser.add_argument("--self-test", action="store_true")
    args = parser.parse_args()

    if args.self_test:
        self_test()
        return 0
    if not args.items or not args.fit or not args.kind:
        parser.error("give ITEM.png, --fit and --kind (or --self-test)")
    if args.preview and len(args.items) != 1:
        parser.error("--preview takes one item")

    spec, canvas, root = load_kind(args.fit, args.kind)
    mannequin = Image.open(root / canvas["mannequin"]) if args.over_mannequin else None
    results = {}
    for path in args.items:
        item = Image.open(path).convert("RGBA")
        if mannequin is not None and item.size == mannequin.size:
            item = layer_over(item, mannequin)
        results[str(path)] = check(item, spec, canvas, root)
        if args.preview:
            preview(item, spec, canvas, root, args.preview)
    if args.json:
        print(json.dumps(results, ensure_ascii=False, indent=2))
    else:
        print("\n".join(report(name, result) for name, result in results.items()))
    return 0 if all(result["ok"] for result in results.values()) else 1


if __name__ == "__main__":
    sys.exit(main())
