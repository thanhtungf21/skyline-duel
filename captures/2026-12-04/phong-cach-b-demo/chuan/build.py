"""Build the draft standard body 'chuan' from the approved round-2 art (gate B draft)."""
import json, sys
from pathlib import Path
from PIL import Image, ImageChops, ImageDraw, ImageFilter
ROOT = Path(__file__).resolve().parent
SX = ROOT.parent / "san-xuat"
sys.path.insert(0, str(ROOT.parents[3] / "tools"))
from fit_check import layer_over, solid
from align_to_mannequin import clean_halo

def box_mask(size, boxes, within=None):
    m = Image.new("L", size, 0); d = ImageDraw.Draw(m)
    for b in boxes: d.rectangle(b, fill=255)
    return ImageChops.multiply(m, within) if within is not None else m

def cut(layer, mask):
    """Clear the layer where mask is set."""
    out = layer.copy(); out.putalpha(ImageChops.multiply(layer.getchannel("A"), ImageChops.invert(mask))); return out

def opened(layer, size=7):
    """Drop slivers thinner than `size` (alignment drift along outlines)."""
    keep = solid(layer).filter(ImageFilter.MinFilter(size)).filter(ImageFilter.MaxFilter(size + 4))
    out = layer.copy(); out.putalpha(ImageChops.multiply(layer.getchannel("A"), keep)); return out

def filled(mask, size=31):
    return mask.filter(ImageFilter.MaxFilter(size)).filter(ImageFilter.MinFilter(size))

# Mannequins.
side = Image.open(SX / "B1-dau-ngang.png").convert("RGBA")
front = Image.open(SX / "can/B2-dau-chinh-dien.png").convert("RGBA")
side.save(ROOT / "head_side.png"); front.save(ROOT / "head_front.png")
for name, path in {"face_side_blink": "B3a-mat-nham.png", "face_side_cry": "can/B3b-mat-khoc.png",
                   "face_side_sad": "can/B3c-mat-buon.png"}.items():
    Image.open(SX / path).convert("RGBA").save(ROOT / f"{name}.png")

zones = {
    # Side head (B1 1479×1464): brow line ≈ y 660, ear (510..700, 735..990).
    "head_side": {"sọ": [(300, 300, 1180, 660)], "gáy": [(300, 660, 560, 1060)],
                  "mặt": [(755, 665, 1045, 990)], "tai": [(510, 735, 700, 990)],
                  "đỉnh": [(300, 300, 1180, 520)]},
    # Front head (B2 padded 1705×1625): brow line ≈ y 742, ears at both sides.
    "head_front": {"sọ": [(380, 380, 1330, 742)], "mặt": [(570, 745, 1140, 1110)],
                   "tai": [(400, 830, 570, 1080), (1135, 830, 1305, 1080)],
                   "đỉnh": [(380, 380, 1330, 600)]},
}
heads = {"head_side": side, "head_front": front}
for canvas, named in zones.items():
    head = solid(heads[canvas])
    for zone, boxes in named.items():
        box_mask(head.size, boxes, head).save(ROOT / f"zones/{canvas}-{zone}.png")

def face(canvas): return Image.open(ROOT / f"zones/{canvas}-mặt.png")

# Hair: what C1/C3 painted over the bald head, minus the redrawn face.
c1 = clean_halo(Image.open(SX / "can/C1-dau-ngang-toc.png"))
c3 = clean_halo(Image.open(SX / "can/C3-dau-chinh-dien-toc.png"))
hair_side = opened(cut(layer_over(c1, side), face("head_side")))
hair_front = opened(cut(layer_over(c3, front), face("head_front")))
hair_side.save(ROOT / "hair_side.png"); hair_front.save(ROOT / "hair_front.png")

# Cap: what C2/C4 painted over the haired head, minus the redrawn face; cover = filled cap shape.
c2 = clean_halo(Image.open(SX / "can/C2-dau-ngang-toc-mu.png"))
c4 = clean_halo(Image.open(SX / "can/C4-dau-chinh-dien-toc-mu.png"))
def below_rim(image, x_from, x_to, y_from):
    """Mask of pixels under the cream rim, in columns x_from..x_to: the fringe that shows below the cap."""
    px = image.load(); w, h = image.size
    mask = Image.new("L", image.size, 0); d = ImageDraw.Draw(mask)
    bottom = {}
    for x in range(x_from, x_to):
        rim = [y for y in range(y_from, h) if px[x, y][3] > 200 and px[x, y][0] > 225 and
               px[x, y][1] > 205 and 140 < px[x, y][2] < 215]
        if rim:
            bottom[x] = max(rim)
    # The rim is scalloped: take the lowest rim point among nearby columns so gaps between bumps count.
    for x in range(x_from, x_to):
        near = [bottom[n] for n in range(x - 18, x + 19) if n in bottom]
        if near:
            d.line((x, max(near) + 4, x, h), fill=255)
    return mask

def drop_skin(layer):
    r, g, b = layer.convert("RGB").split()
    is_skin = ImageChops.multiply(ImageChops.multiply(r.point(lambda v: 255 if v > 225 else 0),
        g.point(lambda v: 255 if 160 < v < 215 else 0)), b.point(lambda v: 255 if 130 < v < 195 else 0))
    return cut(layer, is_skin)

# Leather and hair share one brown, so the cap is everything painted over the bald head except the
# redrawn face and the fringe strip under the rim (that strip belongs to the hair layer).
for name, top, canvas, cols, y_from in (("hat_side", c2, "head_side", (735, 1180), 520),
                                         ("hat_front", c4, "head_front", (640, 1066), 600)):
    painted = cut(layer_over(top, heads[canvas]), face(canvas))
    layer = opened(drop_skin(cut(painted, below_rim(top, *cols, y_from))), 11)
    layer.save(ROOT / f"{name}.png")
    filled(solid(layer)).save(ROOT / f"{name}-cover.png")

fit = {"body": "chuan",
       "canvases": {"head_side": {"size": list(side.size), "mannequin": "head_side.png"},
                    "head_front": {"size": list(front.size), "mannequin": "head_front.png"}},
       "kinds": {}}
for view in ("side", "front"):
    canvas = f"head_{view}"
    report = {"sọ": f"zones/{canvas}-sọ.png"}
    if view == "side": report["gáy"] = f"zones/{canvas}-gáy.png"
    fit["kinds"][f"hair_{view}"] = {"canvas": canvas, "report": report,
        "keep_clear": {"mặt": f"zones/{canvas}-mặt.png", "tai": f"zones/{canvas}-tai.png"}}
    fit["kinds"][f"hat_{view}"] = {"canvas": canvas,
        "report": {"đỉnh": f"zones/{canvas}-đỉnh.png", "tai": f"zones/{canvas}-tai.png"},
        "keep_clear": {"mặt": f"zones/{canvas}-mặt.png"}}
(ROOT / "fit.json").write_text(json.dumps(fit, ensure_ascii=False, indent=2), encoding="utf-8")
print("built", sorted(p.name for p in ROOT.glob("*.png")))

# Hair as drawn under the cap (cover mask applied), and the clean body sheets.
for view in ("side", "front"):
    hair = Image.open(ROOT / f"hair_{view}.png").convert("RGBA")
    cover = Image.open(ROOT / f"hat_{view}-cover.png").convert("L")
    cut(hair, cover).save(ROOT / f"hair_{view}-under-hat.png")
clean_halo(Image.open(SX / "A1-than-dat.png")).save(ROOT / "body_ground.png")
clean_halo(Image.open(SX / "A2-than-cam.png")).save(ROOT / "body_hold.png")
