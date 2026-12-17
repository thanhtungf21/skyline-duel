"""Export cropped SK1 avatar layers with their approved canvas origins."""
import json
import runpy
from pathlib import Path

HERE = Path(__file__).resolve().parent
PROJECT = HERE.parents[5]
NECK = runpy.run_path(str(HERE / "mau-khop-co.py"))
BUILD = NECK["BUILD"]
BASE = BUILD["default_layer"]
LOAD = NECK["load"]
MOVE = NECK["move"]
COMPOSE = BUILD["compose"]
EXTEND, DOWN = NECK["CHOICES"]["a"]
DEST = PROJECT / "art/equipment/nv1"

layers = {}


def export(name, image):
    origin = image.getchannel("A").getbbox()
    image.crop(origin).save(DEST / f"{name}.png")
    layers[name] = list(origin[:2])


def main():
    DEST.mkdir(parents=True, exist_ok=True)
    variants = NECK["render_variant"](EXTEND, DOWN)
    export("rider", variants["ao-tay-dua-nam"])
    export("cheerleader", variants["ao-co-dong-vien-nu"])
    for sex, name in (("nam", "male"), ("nu", "female")):
        body = BASE(sex, "than-NV0d")
        # The source default body already has the neck aligned to its standing head.
        export(f"{name}_body", NECK["extend_neck"](body, EXTEND))
        export(f"{name}_head", MOVE(NECK["chin_only"](sex), DOWN))
        export(f"{name}_face", MOVE(BASE(sex, "mieng-ma"), DOWN))
        export(f"{name}_whites", MOVE(BASE(sex, "mat-trang"), DOWN))
        export(f"{name}_iris", MOVE(BASE(sex, "mat-trong"), DOWN))
        export(f"{name}_brows", MOVE(COMPOSE(BASE(sex, "mat-sang"), BASE(sex, "long-may")), DOWN))
    export("male_hair", MOVE(BASE("nam", "toc-truoc"), DOWN))
    export("female_hair", MOVE(LOAD("toc-truoc-nu-ban-nhap"), DOWN))
    export("female_hair_back", LOAD("toc-sau-nu-ban-nhap"))
    export("undercut", MOVE(LOAD("toc-undercut-truoc"), DOWN))
    export("shades", MOVE(LOAD("kinh-ram-nam"), DOWN))
    export("fullface", MOVE(LOAD("non-fullface"), DOWN))
    export("cheer_face", MOVE(LOAD("mat-co-dong-vien"), DOWN))
    (DEST / "layers.json").write_text(json.dumps(layers, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
