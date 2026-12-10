#!/usr/bin/env python3
"""Mannequins, extraction and packing for the model B lying and holding body sheets (MB-17).

The body sheets (`body_ground.png`: three lying frames side by side; `body_hold.png`: the holding
torso, upper arm and forearm) are too wide and too small for an image generator to redraw in one
go without drifting. Each frame gets its own fixed canvas instead, with the model B head seated on
it exactly as the game seats it. The head never changes, so `align_to_mannequin.py` can lay an
edited image back on the canvas, and the head shows the generator the body's true proportions.

  tools/pack_body_sheet.py build
      Read the layout from StyleB (tools/body_fit_layout.gd, through Godot), write one mannequin
      per canvas (grey Pilot body + head), a guide image with the frame, neck, sole and joints, the
      head zone, and the canvases and kinds in fit.json.
  tools/pack_body_sheet.py split SHEET --sheet ground|hold --out-dir DIR [--name pilot]
      Cut an existing sheet into canvas layers (the reverse of pack).
  tools/pack_body_sheet.py extract ALIGNED.png --canvas body_ground_0 --out LAYER.png
      Keep the body of an aligned edit: pixels inside the canvas frames, outside the head zone.
  tools/pack_body_sheet.py pack --ground L0 L1 L2 --hold H --out-dir DIR --name NAME
      Write body_NAME_ground.png and body_NAME_hold.png in the layout StyleB.BODY_SHEETS reads.

Flow for a new outfit: give the generator the mannequin of each canvas (one at a time), then
`align_to_mannequin.py align EDIT --base fit/body_ground_0.png --ignore <frame box>` with the frame
box printed by `build`, `extract`, `fit_check.py LAYER --kind body_ground_0`, and finally `pack`.

`--self-test` checks split, pack and extract on the Pilot sheets and synthetic images. PIL only.
"""
import argparse
import json
import math
import subprocess
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
BODY = ROOT / "art/equipment/body/chuan"
FIT = BODY / "fit/fit.json"
MARGIN = 32
# Head zone grows by this many canvas pixels so the head outline never stays in an extracted body.
HEAD_GROW = 2
# The head zone is cleared, then refilled from the body around it this deep (canvas pixels): the
# head bobs with breathing and tilts when firing, so a band under its edge can show.
UNDER_HEAD_FILL = 16
# The lowest drawn row may sit this many canvas pixels off the sole line before fit_check warns.
SOLE_TOLERANCE = 12
# The neck sits under the head, so the check is that the body reaches the head: at least this
# share of a ring just outside the head zone is body (the Pilot and Nhẫn Giả sheets: about 0.1).
HEAD_TOUCH = 0.03
GROUND_CANVASES = ["body_ground_0", "body_ground_1", "body_ground_2"]
HOLD_CANVASES = ["body_hold"]


def godot_layout() -> dict:
    out = subprocess.run(["godot", "--headless", "--path", str(ROOT), "--script",
                          "res://tools/body_fit_layout.gd"], capture_output=True, text=True, check=True)
    line = next(text for text in out.stdout.splitlines() if text.startswith("{"))
    return json.loads(line)


# ---- geometry -------------------------------------------------------------------------------

def texture_rect(frame: list, origin: list, scale: int, size: tuple) -> tuple:
    """Sheet texture pixels covering a frame (canvas pixels), rounded outwards and clamped."""
    x, y, w, h = frame
    x0 = max(0, math.floor((x - origin[0]) / scale))
    y0 = max(0, math.floor((y - origin[1]) / scale))
    x1 = min(size[0], math.ceil((x + w - origin[0]) / scale))
    y1 = min(size[1], math.ceil((y + h - origin[1]) / scale))
    return x0, y0, x1, y1


def head_placement(spec: dict, head: dict, head_size: tuple) -> tuple:
    """Top left (sheet canvas pixels) and size of the scaled head canvas."""
    s = spec["head"]["scale"]
    nx, ny = spec["head"]["neck_at"]
    return (nx - head["neck"][0] * s, ny - head["neck"][1] * s), (head_size[0] * s, head_size[1] * s)


def canvas_bounds(spec: dict, origin: list, head_box: tuple) -> tuple:
    """Offset (sheet canvas pixels of the canvas's top left) and size of a body canvas."""
    boxes = [(x, y, x + w, y + h) for x, y, w, h in spec["frames"]] + [head_box]
    left = min(b[0] for b in boxes) - MARGIN
    top = min(b[1] for b in boxes) - MARGIN
    right = max(b[2] for b in boxes) + MARGIN
    bottom = max(b[3] for b in boxes) + MARGIN
    # Keep texture pixels on even canvas pixels so split and pack are exact.
    ox = math.floor(left) - (math.floor(left) - int(origin[0])) % 2
    oy = math.floor(top) - (math.floor(top) - int(origin[1])) % 2
    width = math.ceil(right) - ox
    height = math.ceil(bottom) - oy
    return (ox, oy), (width + width % 2, height + height % 2)


def local(point: list, offset: list) -> list:
    return [round(point[0] - offset[0], 2), round(point[1] - offset[1], 2)]


# ---- pixels ---------------------------------------------------------------------------------

def upscale(image: Image.Image, scale: int) -> Image.Image:
    return image.resize((image.width * scale, image.height * scale), Image.NEAREST)


def downscale(image: Image.Image, scale: int) -> Image.Image:
    """Average each scale×scale block with alpha weighting; uniform blocks stay exact."""
    image = image.convert("RGBA")
    w, h = image.width // scale, image.height // scale
    src = image.tobytes()
    stride = image.width * 4
    out = bytearray(w * h * 4)
    for y in range(h):
        for x in range(w):
            first = (y * scale) * stride + (x * scale) * 4
            block = [src[(y * scale + dy) * stride + (x * scale + dx) * 4:][:4]
                     for dy in range(scale) for dx in range(scale)]
            target = (y * w + x) * 4
            if all(p == block[0] for p in block):
                out[target:target + 4] = src[first:first + 4]
                continue
            alpha = sum(p[3] for p in block)
            if alpha == 0:
                continue
            for c in range(3):
                out[target + c] = round(sum(p[c] * p[3] for p in block) / alpha)
            out[target + 3] = round(alpha / len(block))
    return Image.frombytes("RGBA", (w, h), bytes(out))


def visible_equal(a: Image.Image, b: Image.Image) -> bool:
    """Same size and same pixels wherever either is not fully transparent."""
    if a.size != b.size:
        return False
    a, b = a.convert("RGBA"), b.convert("RGBA")
    ab, bb = a.tobytes(), b.tobytes()
    for i in range(0, len(ab), 4):
        if (ab[i + 3] or bb[i + 3]) and ab[i:i + 4] != bb[i:i + 4]:
            return False
    return True


def grey_mannequin(body: Image.Image) -> Image.Image:
    """Pilot body as a light grey figure: outline and folds stay, colours and badges fade."""
    lum = body.convert("L").point(lambda v: round(178 + (v - 150) * 0.45))
    out = Image.merge("RGBA", (lum, lum, lum, body.getchannel("A")))
    return out


# ---- fit file -------------------------------------------------------------------------------

def load_fit(path: Path = FIT) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def sheet_of(fit: dict, canvas: str) -> tuple[dict, dict]:
    spec = fit["canvases"][canvas]
    return spec, fit["sheets"][spec["sheet"]]


def split(sheet_image: Image.Image, sheet: str, fit: dict) -> dict:
    """Canvas layers (canvas pixels) of a sheet image, keyed by canvas name."""
    scale = fit["texture_scale"]
    big = upscale(sheet_image.convert("RGBA"), scale)
    layers = {}
    for name in (GROUND_CANVASES if sheet == "ground" else HOLD_CANVASES):
        spec, info = sheet_of(fit, name)
        layer = Image.new("RGBA", tuple(spec["size"]))
        for frame in spec["sheet_frames"]:
            x0, y0, x1, y1 = texture_rect(frame, info["origin"], scale, sheet_image.size)
            part = big.crop((x0 * scale, y0 * scale, x1 * scale, y1 * scale))
            at = (int(info["origin"][0] + x0 * scale - spec["sheet_offset"][0]),
                  int(info["origin"][1] + y0 * scale - spec["sheet_offset"][1]))
            layer.alpha_composite(part, at)
        layers[name] = layer
    return layers


def pack(layers: dict, sheet: str, fit: dict) -> Image.Image:
    """One sheet texture from its canvas layers; pixels outside the frames are dropped."""
    scale = fit["texture_scale"]
    info = fit["sheets"][sheet]
    size = tuple(info["texture_size"])
    out = Image.new("RGBA", size)
    for name in (GROUND_CANVASES if sheet == "ground" else HOLD_CANVASES):
        spec = fit["canvases"][name]
        layer = layers[name].convert("RGBA")
        if layer.size != tuple(spec["size"]):
            raise SystemExit(f"{name}: layer is {layer.size[0]}×{layer.size[1]}, canvas is "
                             f"{spec['size'][0]}×{spec['size'][1]}")
        for frame in spec["sheet_frames"]:
            x0, y0, x1, y1 = texture_rect(frame, info["origin"], scale, size)
            lx = int(info["origin"][0] + x0 * scale - spec["sheet_offset"][0])
            ly = int(info["origin"][1] + y0 * scale - spec["sheet_offset"][1])
            part = layer.crop((lx, ly, lx + (x1 - x0) * scale, ly + (y1 - y0) * scale))
            out.alpha_composite(downscale(part, scale), (x0, y0))
    return out


def extract(aligned: Image.Image, canvas: str, fit: dict, root: Path) -> Image.Image:
    """Body pixels of an aligned edit: inside the frames, the head zone refilled from the body."""
    spec = fit["canvases"][canvas]
    frames = Image.new("L", tuple(spec["size"]), 0)
    draw = ImageDraw.Draw(frames)
    for x, y, w, h in spec["frames"]:
        draw.rectangle((x, y, x + w - 1, y + h - 1), fill=255)
    head = Image.open(root / spec["head_zone"]).convert("L").filter(ImageFilter.MaxFilter(2 * HEAD_GROW + 1))
    out = aligned.convert("RGBA")
    out.putalpha(ImageChops.multiply(out.getchannel("A"), ImageChops.subtract(frames, head)))
    return fill_under(out, ImageChops.multiply(head, frames), UNDER_HEAD_FILL)


def fill_under(image: Image.Image, hole: Image.Image, depth: int) -> Image.Image:
    """Grow the body into `hole` by about `depth` pixels with the colours next to it."""
    out = image.copy()
    for _ in range(max(1, depth // 4)):
        smeared = out.convert("RGBa").filter(ImageFilter.BoxBlur(4)).convert("RGBA")
        reach = ImageChops.multiply(hole, smeared.getchannel("A").point(lambda v: 255 if v >= 64 else 0))
        grown = smeared.copy()
        grown.putalpha(255)
        out = Image.composite(grown, out, ImageChops.subtract(reach, out.getchannel("A")))
    return out


# ---- build ----------------------------------------------------------------------------------

def build(layout: dict, fit_path: Path = FIT) -> dict:
    root = fit_path.parent
    fit = load_fit(fit_path)
    head_image = Image.open(root / layout["head"]["mannequin"]).convert("RGBA")
    fit["texture_scale"] = int(layout["texture_scale"])
    fit.setdefault("sheets", {})
    for sheet, info in layout["sheets"].items():
        texture = Image.open(BODY / info["pilot"])
        fit["sheets"][sheet] = {"origin": [int(v) for v in info["origin"]], "texture_size": list(texture.size),
                                "pilot": f"../{info['pilot']}"}
    boxes = {}
    for name, spec in layout["canvases"].items():
        origin = layout["sheets"][spec["sheet"]]["origin"]
        at, _ = head_placement(spec, layout["head"], head_image.size)
        hs = spec["head"]["scale"]
        hb = head_image.getchannel("A").getbbox()
        head_box = (at[0] + hb[0] * hs, at[1] + hb[1] * hs, at[0] + hb[2] * hs, at[1] + hb[3] * hs)
        offset, canvas_size = canvas_bounds(spec, origin, head_box)
        frames = [[round(x - offset[0], 2), round(y - offset[1], 2), w, h] for x, y, w, h in spec["frames"]]
        fit["canvases"][name] = {
            "size": list(canvas_size), "mannequin": f"{name}.png", "guide": f"{name}-guide.png",
            "head_zone": f"zones/{name}-đầu.png", "sheet": spec["sheet"], "sheet_offset": list(offset),
            "sheet_frames": spec["frames"], "frames": frames,
            "head": {"at": local(at, offset), "scale": spec["head"]["scale"]},
            "neck": local(spec["neck"], offset),
        }
        points = {key: local(value, offset) for key, value in spec["joints"].items()}
        fit["kinds"][name] = {
            "canvas": name, "frames": frames, "points": points,
            "touch": {"đầu": {"zone": f"zones/{name}-đầu.png", "grow": HEAD_GROW, "min_share": HEAD_TOUCH}},
            "sole": {"y": round(spec["sole"]["y"] - offset[1], 2), "frame": spec["sole"]["frame"],
                     "tolerance": SOLE_TOLERANCE},
        }
        boxes[name] = frames
    fit_path.write_text(json.dumps(fit, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    pilot_layers = {}
    for sheet, info in fit["sheets"].items():
        pilot_layers.update(split(Image.open(BODY / layout["sheets"][sheet]["pilot"]), sheet, fit))
    for name, layer in pilot_layers.items():
        spec = fit["canvases"][name]
        hs = spec["head"]["scale"]
        head = head_image.resize((round(head_image.width * hs), round(head_image.height * hs)), Image.LANCZOS)
        head_at = (round(spec["head"]["at"][0]), round(spec["head"]["at"][1]))
        mannequin = grey_mannequin(layer)
        mannequin.alpha_composite(head, head_at)
        mannequin.save(root / spec["mannequin"])
        zone = Image.new("L", tuple(spec["size"]), 0)
        zone.paste(head.getchannel("A").point(lambda v: 255 if v >= 128 else 0), head_at)
        zone.save(root / spec["head_zone"])
        guide(mannequin, fit["kinds"][name], spec["neck"]).save(root / spec["guide"])
    return boxes


def guide(mannequin: Image.Image, kind: dict, neck: list) -> Image.Image:
    """Mannequin with the frame (blue), sole line (green), neck (red) and joints (orange)."""
    out = Image.new("RGBA", mannequin.size, (255, 255, 255, 255))
    out.alpha_composite(mannequin)
    draw = ImageDraw.Draw(out)
    for x, y, w, h in kind["frames"]:
        draw.rectangle((x, y, x + w - 1, y + h - 1), outline=(40, 110, 255, 255), width=3)
    frame = kind["frames"][kind["sole"]["frame"]]
    y = kind["sole"]["y"]
    draw.line((frame[0], y, frame[0] + frame[2], y), fill=(0, 170, 90, 255), width=3)
    for px, py in kind["points"].values():
        draw.ellipse((px - 7, py - 7, px + 7, py + 7), outline=(255, 140, 0, 255), width=3)
    draw.ellipse((neck[0] - 7, neck[1] - 7, neck[0] + 7, neck[1] + 7), outline=(230, 30, 50, 255), width=3)
    return out


# ---- self test ------------------------------------------------------------------------------

def self_test() -> None:
    fit = load_fit()
    if "sheets" not in fit:
        raise SystemExit("fit.json has no body sheets: run build first")
    for sheet in ("ground", "hold"):
        info = fit["sheets"][sheet]
        original = Image.open(BODY / info["pilot"].removeprefix("../")).convert("RGBA")
        layers = split(original, sheet, fit)
        assert visible_equal(pack(layers, sheet, fit), original), f"{sheet}: split → pack changed pixels"

    flat = Image.new("RGBA", (4, 2))
    flat.putpixel((0, 0), (200, 10, 10, 255))
    flat.putpixel((1, 0), (200, 10, 10, 255))
    flat.putpixel((0, 1), (200, 10, 10, 255))
    flat.putpixel((1, 1), (200, 10, 10, 255))
    flat.putpixel((2, 0), (0, 0, 255, 255))
    small = downscale(flat, 2)
    assert small.getpixel((0, 0)) == (200, 10, 10, 255), "uniform block stays exact"
    assert small.getpixel((1, 0)) == (0, 0, 255, 64), "transparent pixels do not darken colour"

    name = "body_ground_0"
    spec = fit["canvases"][name]
    aligned = Image.new("RGBA", tuple(spec["size"]), (90, 140, 60, 255))
    body = extract(aligned, name, fit, FIT.parent)
    x, y, w, h = spec["frames"][0]
    assert body.getpixel((2, 2))[3] == 0, "outside the frame is cleared"
    head = Image.open(FIT.parent / spec["head_zone"]).convert("L")
    hx, hy = next((px, py) for py in range(int(y), int(y + h)) for px in range(int(x), int(x + w))
                  if head.getpixel((px, py)) == 255)
    assert body.getpixel((hx, hy))[3] == 255, "the head zone edge is refilled from the body"
    assert all(abs(c - w) <= 3 for c, w in zip(body.getpixel((hx, hy)), (90, 140, 60))), \
        "the refill takes the body colour"
    hole = Image.new("L", (40, 20), 0)
    ImageDraw.Draw(hole).rectangle((0, 0, 39, 9), fill=255)
    strip = Image.new("RGBA", (40, 20), (90, 140, 60, 255))
    ImageDraw.Draw(strip).rectangle((0, 0, 39, 9), fill=(0, 0, 0, 0))
    filled = fill_under(strip, hole, 4)
    assert filled.getpixel((20, 8))[3] == 255 and filled.getpixel((20, 0))[3] == 0, "fills a band, not the hole"
    assert body.getpixel((int(x + 4), int(y + h - 4)))[3] == 255, "body inside the frame stays"
    print("pack_body_sheet self-test: PASS")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--self-test", action="store_true")
    sub = parser.add_subparsers(dest="command")
    p_build = sub.add_parser("build", help="mannequins, guides, head zones and fit kinds")
    p_build.add_argument("--layout", type=Path, help="layout JSON instead of asking Godot")
    p_split = sub.add_parser("split", help="cut a sheet into canvas layers")
    p_split.add_argument("sheet_image", type=Path)
    p_split.add_argument("--sheet", choices=["ground", "hold"], required=True)
    p_split.add_argument("--out-dir", type=Path, required=True)
    p_split.add_argument("--name", default="layer")
    p_extract = sub.add_parser("extract", help="keep the body of an aligned edit")
    p_extract.add_argument("aligned", type=Path)
    p_extract.add_argument("--canvas", required=True)
    p_extract.add_argument("--out", type=Path, required=True)
    p_pack = sub.add_parser("pack", help="write the two body sheets of an outfit")
    p_pack.add_argument("--ground", type=Path, nargs=3, required=True, metavar="LAYER")
    p_pack.add_argument("--hold", type=Path, required=True, metavar="LAYER")
    p_pack.add_argument("--out-dir", type=Path, required=True)
    p_pack.add_argument("--name", required=True)
    args = parser.parse_args()

    if args.self_test:
        self_test()
        return 0
    if args.command == "build":
        layout = json.loads(args.layout.read_text()) if args.layout else godot_layout()
        for name, frames in build(layout).items():
            boxes = " ".join(f"--ignore {round(x)},{round(y)},{round(x + w)},{round(y + h)}"
                             for x, y, w, h in frames)
            print(f"{name}: {boxes}")
        return 0
    fit = load_fit()
    if args.command == "split":
        args.out_dir.mkdir(parents=True, exist_ok=True)
        for name, layer in split(Image.open(args.sheet_image), args.sheet, fit).items():
            path = args.out_dir / f"{args.name}-{name}.png"
            layer.save(path)
            print(path)
        return 0
    if args.command == "extract":
        extract(Image.open(args.aligned), args.canvas, fit, FIT.parent).save(args.out)
        print(args.out)
        return 0
    if args.command == "pack":
        args.out_dir.mkdir(parents=True, exist_ok=True)
        ground = pack(dict(zip(GROUND_CANVASES, map(Image.open, args.ground))), "ground", fit)
        hold = pack({"body_hold": Image.open(args.hold)}, "hold", fit)
        for sheet, image in (("ground", ground), ("hold", hold)):
            path = args.out_dir / f"body_{args.name}_{sheet}.png"
            image.save(path)
            print(path)
        return 0
    parser.error("give build, split, extract, pack or --self-test")
    return 2


if __name__ == "__main__":
    sys.exit(main())
