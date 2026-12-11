"""Export the approved standard body 'chuan' into art/: game textures cropped to a shared box per
canvas (so every head layer keeps one origin), and the full-canvas fit kit under fit/ (.gdignore)."""
import json, shutil
from pathlib import Path
from PIL import Image
ROOT = Path(__file__).resolve().parent
ART = ROOT.parents[3] / "art/equipment/body/chuan"
FIT = ART / "fit"
(FIT / "zones").mkdir(parents=True, exist_ok=True)
(FIT / ".gdignore").write_text("", encoding="utf-8")

def union_box(names, pad=8):
    box = None
    for n in names:
        b = Image.open(ROOT / f"{n}.png").getchannel("A").getbbox()
        box = b if box is None else (min(box[0], b[0]), min(box[1], b[1]), max(box[2], b[2]), max(box[3], b[3]))
    return (box[0] - pad, box[1] - pad, box[2] + pad, box[3] + pad)

groups = {
    "side": ["head_side", "face_side_blink", "face_side_cry", "face_side_sad", "hair_side",
             "hair_side-under-hat", "hat_side"],
    "front": ["head_front", "hair_front", "hair_front-under-hat", "hat_front"],
    "ground": ["body_ground"], "hold": ["body_hold"],
}
origins = {}
for group, names in groups.items():
    box = union_box(names)
    origins[group] = box[:2]
    for n in names:
        Image.open(ROOT / f"{n}.png").convert("RGBA").crop(box).save(ART / f"{n.replace('-', '_')}.png", optimize=True)
for p in ["head_side.png", "head_front.png", "fit.json", "hat_side-cover.png", "hat_front-cover.png"]:
    shutil.copy(ROOT / p, FIT / p)
for p in (ROOT / "zones").glob("*.png"):
    shutil.copy(p, FIT / "zones" / p.name)
for v in ("side", "front"):
    for n in (f"hair_{v}", f"hat_{v}"):
        shutil.copy(ROOT / f"{n}.png", FIT / f"{n}.png")
print(json.dumps(origins))
