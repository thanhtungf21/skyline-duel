#!/usr/bin/env python3
"""Build the hand overlay contract of SD-11 MB-19: one canvas, mannequin, sample hands, guides, zones.

The hand is a layer drawn over the B body in battle, shared by every outfit and chosen by the
weapon's mechanism (shot or throw), after DDTank 4.1 GameCharacter SHOWGUN/SHOT and
SHOWTHROWS/THROWS. Sizes come from docs/design/body-size-chuan.md#hợp-đồng-lớp-tay-mb-19 and are
fixed here in battle units (feet at the origin, facing right, y down, H = 33 units from skull top
to chin). Every frame is a fit_check kind, so a drawn hand is checked with:

  tools/fit_check.py ve/ban_ngam-gan.png --fit art/equipment/body/chuan/fit/hand/hand.json \
    --kind hand_ban_ngam_gan --preview captures/<ngày>/ban_ngam-gan.png

Output (art/equipment/body/chuan/fit/hand/, ignored by Godot through fit/.gdignore):
  hand.json            canvas, scale, origin, anchors per frame, timing, fit_check kinds
  mannequin.png        armless holding body and B head in grey, the layer is drawn over it
  mau/<frame>-<layer>.png   grey sample hand at the contract sizes (xa, gan, ngon)
  guides/<frame>.png   mannequin, sample hand and marks: shoulder, fist rings, sleeve band, launch
  zones/<frame>-*.png  report and keep-clear masks read by fit_check
  tong-quan.png        every frame side by side for briefs

Sources: art/equipment/body/chuan/fit/body_hold_gun.png (body, 980×386 over StyleB.HOLD_GUN_RECT)
and the grey B head of the MB-18 round 2 capture (same 21.742 px per unit).

Usage:
  tools/build_hand_fit.py [--head PATH] [--out DIR]
  tools/build_hand_fit.py --self-test     # sample hands must pass fit_check with no warning
"""
import argparse
import json
import math
import subprocess
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
FIT = ROOT / "art/equipment/body/chuan/fit"
BODY = FIT / "body_hold_gun.png"
HEAD = ROOT / "captures/2026-12-10/mb18-tay-ngan/out/b2/sprite/mannequin-hold-head.png"

# StyleB.HOLD_GUN_RECT and the head rect of the MB-18 capture, in battle units.
BODY_RECT = (-21.020568, -15.775836, 45.073817, 17.753565)
HEAD_RECT = (-22.400379, -49.811167, 89.22776, 51.788896)
TEXTURE_SCALE = 2
GAME_PX = 980 / BODY_RECT[2]            # 21.742 px per unit in the game textures
PX = GAME_PX * TEXTURE_SCALE             # 43.484 px per unit on the fit canvas
SIZE = (1480, 1000)
ORIGIN = (348, 914)                      # feet; units x -8.0 … 26.0, y -21.0 … 2.0
H = 33.0

REACH_HOLD = 0.35 * H
REACH_MAX = 0.40 * H
UPPER = 0.19 * H
FORE = REACH_MAX - UPPER
FIST = 0.29 * H                          # diameter, outline included; 0.28–0.30 H allowed
FIST_MIN, FIST_MAX = 0.28 * H, 0.30 * H
SLEEVE = 0.14 * H                        # width, outline included; 0.12–0.16 H allowed
SLEEVE_MIN, SLEEVE_MAX = 0.12 * H, 0.16 * H
OUTLINE = 0.012 * H

NEAR_SHOULDER = (3.5, -5.75)
FAR_SHOULDER = (2.0, -6.6)
THROW_LAUNCH = (21.4, -8.6)

# Frame: near fist, far fist, elbow side ("down" for prone holding, "forward" when wound up),
# fingers layer present (a weapon is in the near hand), DDTank frame, seconds.
FRAMES = {
    "chong_cam":    ((12.0, -8.6),   (9.6, -8.2),  "down",    False, "STAND 0",        None),
    "ban_rut":      ((13.6, -6.9),   (10.6, -6.6), "down",    True,  "SHOWGUN 19-20",  0.09),
    "ban_ngam":     ((15.03, -5.09), (11.4, -5.0), "down",    True,  "SHOWGUN 21",     0.09),
    "ban_giat":     ((13.05, -5.20), (10.2, -5.05), "down",   True,  "SHOT 22",        0.045),
    "ban_giu":      ((14.04, -5.15), (10.8, -5.0), "down",    True,  "STOPSHOT 23",    0.045),
    "nem_rut":      ((13.5, -8.1),   (10.6, -6.8), "down",    True,  "SHOWTHROWS 28-29", 0.115),
    "nem_ngam":     ((14.90, -7.58), (11.2, -6.2), "down",    True,  "SHOWTHROWS 30",  0.115),
    "nem_lay_da_1": ((8.0, -11.0),   (13.4, -5.6), "forward", True,  "THROWS 31",      0.025),
    "nem_lay_da_2": ((0.2, -12.0),   (15.0, -5.4), "forward", True,  "THROWS 32",      0.025),
    "nem_nha":      ((16.53, -7.84), (10.0, -5.6), "down",    False, "THROWS 33",      0.08),
    "nem_theo_da":  ((15.8, -6.4),   (10.6, -5.6), "down",    False, "STOPTHROWS 34",  None),
}
STRIPS = {
    "ban": {"rut": ["chong_cam", "ban_rut", "ban_ngam"], "ban": ["ban_giat", "ban_giu"],
            "thu": ["ban_giu", "ban_rut", "chong_cam"], "seconds": {"rut": 0.18, "ban": 0.09, "thu": 0.18},
            "launch": "đầu nòng từng súng (hold.launch_point), đo lại ở cổng B"},
    "nem": {"rut": ["chong_cam", "nem_rut", "nem_ngam"],
            "nem": ["nem_lay_da_1", "nem_lay_da_2", "nem_nha", "nem_theo_da"],
            "thu": ["nem_theo_da", "nem_rut", "chong_cam"], "seconds": {"rut": 0.23, "nem": 0.13, "thu": 0.25},
            "launch": list(THROW_LAUNCH)},
}

GREY = {"sleeve": (150, 150, 150, 255), "fist": (205, 205, 205, 255), "line": (70, 70, 70, 255),
        "far": (120, 120, 120, 255), "far_fist": (175, 175, 175, 255)}


def px(point):
    return (ORIGIN[0] + point[0] * PX, ORIGIN[1] + point[1] * PX)


def elbow(shoulder, fist, side):
    dx, dy = fist[0] - shoulder[0], fist[1] - shoulder[1]
    span = math.hypot(dx, dy)
    if span > REACH_MAX + 1e-6:
        raise ValueError(f"fist {fist} is {span / H:.3f} H from the shoulder, more than 0.40 H")
    along = (UPPER * UPPER - FORE * FORE + span * span) / (2 * span)
    rise = math.sqrt(max(UPPER * UPPER - along * along, 0.0))
    ux, uy = dx / span, dy / span
    candidates = [(shoulder[0] + ux * along - uy * rise, shoulder[1] + uy * along + ux * rise),
                  (shoulder[0] + ux * along + uy * rise, shoulder[1] + uy * along - ux * rise)]
    key = (lambda p: p[1]) if side == "down" else (lambda p: p[0])
    return max(candidates, key=key)


def capsule(draw, a, b, width, fill):
    a, b = px(a), px(b)
    r = width * PX / 2
    draw.line([a, b], fill=fill, width=round(2 * r))
    for x, y in (a, b):
        draw.ellipse((x - r, y - r, x + r, y + r), fill=fill)


def disk(draw, center, diameter, fill):
    x, y = px(center)
    r = diameter * PX / 2
    draw.ellipse((x - r, y - r, x + r, y + r), fill=fill)


def mask():
    return Image.new("L", SIZE, 0)


def arm_masks(shoulder, fist, side):
    """Core band, keep-clear band and fist ring of one arm, as L masks."""
    joint = elbow(shoulder, fist, side)
    core, band, ring = mask(), mask(), mask()
    d = ImageDraw.Draw(core)
    for a, b in ((shoulder, joint), (joint, fist)):
        capsule(d, a, b, SLEEVE_MIN - OUTLINE, 255)
    d = ImageDraw.Draw(band)
    for a, b in ((shoulder, joint), (joint, fist)):
        capsule(d, a, b, SLEEVE_MAX + 0.10 * H, 255)
    for a, b in ((shoulder, joint), (joint, fist)):
        capsule(d, a, b, SLEEVE_MAX + 0.01 * H, 0)
    disk(d, fist, FIST_MAX + 0.14 * H, 0)
    disk(d, shoulder, 0.30 * H, 0)
    d = ImageDraw.Draw(ring)
    disk(d, fist, FIST_MAX + 0.10 * H, 255)
    disk(d, fist, FIST_MAX + 0.01 * H, 0)
    # The sleeve enters the fist from the wrist, and a bent upper arm can pass close by: leave both open.
    for a, b in ((shoulder, joint), (joint, fist)):
        capsule(d, a, b, SLEEVE_MAX + 0.02 * H, 0)
    fist_core = mask()
    disk(ImageDraw.Draw(fist_core), fist, FIST_MIN - 2 * OUTLINE, 255)
    return joint, core, band, ring, fist_core


def sample_arm(layer, shoulder, fist, side, sleeve, fist_fill):
    joint = elbow(shoulder, fist, side)
    d = ImageDraw.Draw(layer)
    for a, b in ((shoulder, joint), (joint, fist)):
        capsule(d, a, b, SLEEVE, GREY["line"])
    for a, b in ((shoulder, joint), (joint, fist)):
        capsule(d, a, b, SLEEVE - 2 * OUTLINE, sleeve)
    disk(d, fist, FIST, GREY["line"])
    disk(d, fist, FIST - 2 * OUTLINE, fist_fill)


def sample_fingers(layer, fist):
    d = ImageDraw.Draw(layer)
    x, y = px(fist)
    r = FIST * PX / 2
    for i in range(3):
        top = y - r * 0.45 + i * r * 0.32
        d.rounded_rectangle((x + r * 0.05, top, x + r * 0.78, top + r * 0.26), radius=r * 0.12,
                            fill=GREY["fist"], outline=GREY["line"], width=max(2, round(OUTLINE * PX)))


def mannequin(head_path):
    canvas = Image.new("RGBA", SIZE, (0, 0, 0, 0))
    head = Image.open(head_path).convert("RGBA")
    head = head.resize((head.width * TEXTURE_SCALE, head.height * TEXTURE_SCALE), Image.LANCZOS)
    _paste(canvas, head, px(HEAD_RECT[:2]))
    body = Image.open(BODY).convert("RGBA")
    # Take out the old drawn-in arm (MB-18): clear it past the torso, and fill the part that runs
    # under the shoulder pad with the torso's own grey so the silhouette stays closed.
    torso = body.getpixel((470, 270))
    d = ImageDraw.Draw(body)
    d.polygon([(598, 186), (980, 186), (980, 386), (606, 386), (606, 296)], fill=(0, 0, 0, 0))
    d.polygon([(502, 252), (585, 228), (598, 186), (606, 186), (606, 296), (575, 296), (530, 276)], fill=torso)
    body = body.resize((body.width * TEXTURE_SCALE, body.height * TEXTURE_SCALE), Image.LANCZOS)
    _paste(canvas, body, px(BODY_RECT[:2]))
    grey = canvas.convert("LA").convert("RGBA")
    return grey


def _paste(canvas, image, at):
    x, y = round(at[0]), round(at[1])
    left, top = max(0, -x), max(0, -y)
    crop = image.crop((left, top, image.width, image.height))
    canvas.alpha_composite(crop, dest=(max(0, x), max(0, y)))


def kinds_for(name, frame):
    near, far, side, fingers, _, _ = frame
    kinds, files = {}, {}
    for layer, shoulder, fist in (("gan", NEAR_SHOULDER, near), ("xa", FAR_SHOULDER, far)):
        joint, core, band, ring, fist_core = arm_masks(shoulder, fist, side)
        stem = f"{name}-{layer}"
        files.update({f"zones/{stem}-tay-ao.png": core, f"zones/{stem}-ngoai-tay-ao.png": band,
                      f"zones/{stem}-ngoai-nam.png": ring, f"zones/{stem}-nam.png": fist_core})
        points = {"nắm": [round(v) for v in px(fist)]}
        if layer == "gan":
            points["vai"] = [round(v) for v in px(shoulder)]
        report = {"nắm": f"zones/{stem}-nam.png"}
        keep = {"ngoài nắm": f"zones/{stem}-ngoai-nam.png"}
        if layer == "gan":
            report["tay áo"] = f"zones/{stem}-tay-ao.png"
            keep["ngoài tay áo"] = f"zones/{stem}-ngoai-tay-ao.png"
        kinds[f"hand_{name}_{layer}"] = {"canvas": "hand", "frames": [[0, 0, *SIZE]], "points": points,
                                         "point_radius": {k: round(0.06 * H * PX) for k in points},
                                         "report": report, "keep_clear": keep, "elbow": [round(v) for v in px(joint)]}
    if fingers:
        x, y = px(near)
        r = (FIST_MAX / 2 + 0.08 * H) * PX
        kinds[f"hand_{name}_ngon"] = {"canvas": "hand", "frames": [[round(x - r), round(y - r), round(2 * r), round(2 * r)]],
                                      "points": {"nắm": [round(x), round(y)]},
                                      "point_radius": {"nắm": round(FIST_MAX / 2 * PX)}}
    return kinds, files


def build(out: Path, head_path: Path) -> dict:
    for sub in ("mau", "guides", "zones"):
        (out / sub).mkdir(parents=True, exist_ok=True)
    base = mannequin(head_path)
    base.save(out / "mannequin.png")
    spec = {
        "about": "SD-11 MB-19 hand overlay contract. Built by tools/build_hand_fit.py; do not edit by hand. "
                 "Units: battle units, feet at the origin, facing right, y down, H = 33 (skull top to chin). "
                 "See docs/design/body-size-chuan.md#hợp-đồng-lớp-tay-mb-19",
        "body": "chuan", "texture_scale": TEXTURE_SCALE,
        "canvases": {"hand": {"size": list(SIZE), "mannequin": "mannequin.png"}},
        "units": {"px_per_unit": round(PX, 4), "game_px_per_unit": round(GAME_PX, 4), "origin_px": list(ORIGIN),
                  "H": H, "rect": [round(-ORIGIN[0] / PX, 4), round(-ORIGIN[1] / PX, 4),
                                   round(SIZE[0] / PX, 4), round(SIZE[1] / PX, 4)]},
        "sizes_H": {"reach_hold": 0.35, "reach_max": 0.40, "upper_arm": 0.19, "forearm": 0.21,
                    "fist": [0.28, 0.29, 0.30], "sleeve": [0.12, 0.14, 0.16], "outline": 0.012},
        "shoulders": {"gan": list(NEAR_SHOULDER), "xa": list(FAR_SHOULDER)},
        "layers": ["xa (dưới thân)", "thân", "vũ khí", "gan (tay áo + nắm)", "ngon (ôm chuôi)"],
        "strips": STRIPS, "frames": {}, "kinds": {},
    }
    sheet = []
    for name, frame in FRAMES.items():
        near, far, side, fingers, ddtank, seconds = frame
        kinds, files = kinds_for(name, frame)
        spec["kinds"].update(kinds)
        for rel, image in files.items():
            image.save(out / rel)
        spec["frames"][name] = {"near_fist": list(near), "far_fist": list(far), "elbow_side": side,
                                "near_elbow": [round(v, 3) for v in elbow(NEAR_SHOULDER, near, side)],
                                "far_elbow": [round(v, 3) for v in elbow(FAR_SHOULDER, far, side)],
                                "reach_H": round(math.dist(NEAR_SHOULDER, near) / H, 3),
                                "fingers": fingers, "ddtank": ddtank, "seconds": seconds}
        layers = {}
        for layer, shoulder, fist, fill, fist_fill in (("xa", FAR_SHOULDER, far, GREY["far"], GREY["far_fist"]),
                                                       ("gan", NEAR_SHOULDER, near, GREY["sleeve"], GREY["fist"])):
            image = Image.new("RGBA", SIZE, (0, 0, 0, 0))
            sample_arm(image, shoulder, fist, side, fill, fist_fill)
            image.save(out / f"mau/{name}-{layer}.png")
            layers[layer] = image
        if fingers:
            image = Image.new("RGBA", SIZE, (0, 0, 0, 0))
            sample_fingers(image, near)
            image.save(out / f"mau/{name}-ngon.png")
            layers["ngon"] = image
        guide = Image.new("RGBA", SIZE, (34, 44, 60, 255))
        guide.alpha_composite(layers["xa"])
        guide.alpha_composite(base)
        guide.alpha_composite(layers["gan"])
        if "ngon" in layers:
            guide.alpha_composite(layers["ngon"])
        _marks(guide, name, frame)
        _save_palette(guide, out / f"guides/{name}.png")
        sheet.append((name, guide))
    (out / "hand.json").write_text(json.dumps(spec, ensure_ascii=False, indent=1) + "\n")
    _overview(out, sheet)
    return spec


def _font(size):
    for path in ("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", "/usr/share/fonts/truetype/noto/NotoSans-Regular.ttf"):
        if Path(path).exists():
            return ImageFont.truetype(path, size)
    return ImageFont.load_default(size)


def _marks(image, name, frame):
    near, far, side, _, ddtank, seconds = frame
    d = ImageDraw.Draw(image)
    joint = elbow(NEAR_SHOULDER, near, side)
    for a, b in ((NEAR_SHOULDER, joint), (joint, near)):
        d.line([px(a), px(b)], fill=(255, 170, 40, 255), width=3)
    for diameter, color in ((FIST_MIN, (90, 220, 255, 255)), (FIST_MAX, (90, 220, 255, 255))):
        x, y = px(near)
        r = diameter * PX / 2
        d.ellipse((x - r, y - r, x + r, y + r), outline=color, width=3)
    for point, color in ((NEAR_SHOULDER, (255, 60, 60, 255)), (FAR_SHOULDER, (255, 120, 120, 255)),
                         (joint, (255, 170, 40, 255)), (near, (90, 220, 255, 255)), (far, (160, 200, 255, 255)),
                         ((0.0, 0.0), (120, 230, 120, 255))):
        x, y = px(point)
        d.ellipse((x - 9, y - 9, x + 9, y + 9), outline=color, width=4)
    if name == "nem_nha":
        x, y = px(THROW_LAUNCH)
        d.line((x - 22, y, x + 22, y), fill=(120, 255, 140, 255), width=4)
        d.line((x, y - 22, x, y + 22), fill=(120, 255, 140, 255), width=4)
    # Scale bar: 0.35 H and 1 H from the feet line.
    y = SIZE[1] - 30
    x0 = 40
    d.line((x0, y, x0 + H * PX, y), fill=(255, 255, 255, 200), width=4)
    d.line((x0, y - 14, x0 + REACH_HOLD * PX, y - 14), fill=(255, 170, 40, 255), width=6)
    seconds_text = f"{seconds:.3f} s" if seconds else "giữ"
    d.text((40, 30), f"{name} · {ddtank} · {seconds_text} · vai→nắm {math.dist(NEAR_SHOULDER, near) / H:.2f} H",
           fill=(255, 255, 255, 255), font=_font(40))
    d.text((40, y - 60), "1 H = 33 đơn vị · cam: 0,35 H", fill=(255, 255, 255, 220), font=_font(30))


def _save_palette(image, path):
    """Guides are reading aids, not game art: keep them small."""
    image.convert("RGB").quantize(256, method=Image.Quantize.MEDIANCUT).save(path, optimize=True)


def _overview(out, sheet):
    scale = 0.3
    tile = (round(SIZE[0] * scale), round(SIZE[1] * scale))
    cols = 4
    rows = math.ceil(len(sheet) / cols)
    board = Image.new("RGBA", (cols * tile[0], rows * tile[1]), (20, 26, 36, 255))
    for i, (_, image) in enumerate(sheet):
        board.alpha_composite(image.resize(tile, Image.LANCZOS), dest=((i % cols) * tile[0], (i // cols) * tile[1]))
    _save_palette(board, out / "tong-quan.png")


def self_test(out: Path) -> int:
    spec = json.loads((out / "hand.json").read_text())
    failed = 0
    for kind in spec["kinds"]:
        frame, layer = kind[len("hand_"):].rsplit("_", 1)
        run = subprocess.run([sys.executable, str(ROOT / "tools/fit_check.py"), str(out / f"mau/{frame}-{layer}.png"),
                              "--fit", str(out / "hand.json"), "--kind", kind], capture_output=True, text=True)
        warned = "WARN" in run.stdout or "FAIL" in run.stdout
        if run.returncode or warned:
            failed += 1
            print(f"{kind}: mẫu không đạt\n{run.stdout}{run.stderr}")
    print(f"{len(spec['kinds'])} kind, {failed} lỗi")
    return 1 if failed else 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--head", type=Path, default=HEAD)
    parser.add_argument("--out", type=Path, default=FIT / "hand")
    parser.add_argument("--self-test", action="store_true")
    args = parser.parse_args()
    if args.self_test:
        return self_test(args.out)
    build(args.out, args.head)
    print(f"Đã dựng {args.out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
