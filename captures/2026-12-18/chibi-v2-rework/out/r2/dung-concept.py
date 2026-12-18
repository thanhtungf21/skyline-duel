"""Compose and measure the four source-coordinate Gate A proposals."""
import json
import runpy
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[4]
BOARD = runpy.run_path(str(HERE.parent / "r1/dung-to.py"))
ART = runpy.run_path(str(HERE / "ve-phu-kien.py"))
SIZE = ART["SIZE"]
LAYER = BOARD["layer"]
STACK = BOARD["stack"]
HEAD = BOARD["head"]
PANEL = BOARD["panel"]
LABEL = BOARD["label"]
SHEET = BOARD["sheet"]
ALPHA = BOARD["alpha"]
NEAREST = Image.Resampling.NEAREST
MEASURE = runpy.run_path(str(ROOT / "tools/measure_line_width.py"))
SEX = {"nam": "male", "nu": "female"}
TITLES = {
    "hair_short": "Tóc Ngắn", "hair_bob": "Tóc Nâu cúp",
    "hat_aviator": "Mũ Phi công", "glasses_round": "Kính Tròn",
}
BOXES = {
    "hair": {"nam": (290, 140, 910, 1110), "nu": (285, 145, 915, 1115)},
    "hat": {"nam": (315, 45, 890, 755), "nu": (310, 45, 895, 755)},
    "glasses": {"nam": (390, 467, 810, 632), "nu": (405, 445, 795, 620)},
}
EYES = {
    "nam": ((463, 467, 579, 606), (625, 467, 741, 606)),
    "nu": ((436, 444, 577, 604), (622, 444, 763, 604)),
}
ANCHORS = {
    "nam": [(529, 553), (672, 553), (435, 532), (760, 532), (600, 553), (600, 471), (600, 527)],
    "nu": [(530, 549), (673, 549), (442, 542), (750, 542), (601, 549), (600, 449), (600, 484)],
}
VIEW = (230, 75, 970, 930)
EMPTY = Image.new("RGBA", SIZE)


def count(mask):
    return mask.histogram()[255]


def upper_lash(image):
    ink = image.convert("L").point(lambda v: 255 if v < 65 else 0)
    clip = Image.new("L", SIZE)
    ImageDraw.Draw(clip).rectangle((440, 470, 760, 542), fill=255)
    return ImageChops.multiply(ImageChops.multiply(ink, ALPHA(image)), clip)


def cut(img, mask):
    part = img.copy()
    part.putalpha(ImageChops.multiply(img.getchannel("A"), mask))
    return part


def compose(sex, hair, hat=None, glasses=None, mask=None):
    hat = hat or {}
    hair_back = hair.get("toc-sau", EMPTY)
    hair_front = hair.get("toc-truoc", EMPTY)
    if mask is not None:
        hair_back = cut(hair_back, mask)
        hair_front = cut(hair_front, mask)
    return STACK(hat.get("non-sau", EMPTY), hair_back, LAYER(sex, "than-NV0d"), *HEAD(sex),
                 glasses or EMPTY, hair_front, hat.get("non-truoc", EMPTY))


def wide_hat():
    chuan = ROOT / "art/equipment/body/chuan"
    entry = json.loads((chuan / "layers.json").read_text())["hat"]["hat_chieftain"]["front"]
    x, y = entry["origin"]
    w, h = entry["size"]
    image = Image.open(chuan / entry["texture"]).convert("RGBA")
    sx, sy = 422 / 893, 503 / 813
    art = image.resize((round(w * sx), round(h * sy)), Image.Resampling.LANCZOS)
    result = Image.new("RGBA", SIZE)
    result.alpha_composite(art, (round(389 + (x - 406) * sx), round(200 + (y - 406) * sy)))
    return result


def measure(id_, sex, layers, diagnostic, metal, out):
    slot = id_.split("_")[0]
    masks = [ALPHA(image) for image in layers.values()]
    mask = ALPHA(STACK(*layers.values()))
    box = BOXES[slot][sex]
    leaked = count(mask) - count(mask.crop(box))
    assert leaked == 0, (id_, sex, leaked)
    stats = {"bbox_alpha_128": list(mask.getbbox()), "px_ngoai_hop": leaked}
    if slot == "hair":
        hair = ALPHA(layers["toc-truoc"])
        stats["px_vao_cua_so_mat"] = sum(count(hair.crop(eye)) for eye in EYES[sex])
        skull = ALPHA(LAYER(sex, "dau-tron"))
        assert stats["px_vao_cua_so_mat"] == 0, (id_, sex, stats["px_vao_cua_so_mat"])
        if id_ == "hair_short":
            stats["px_so_ho_y200_430"] = count(ImageChops.subtract(skull, hair).crop((390, 200, 810, 431)))
            assert stats["px_so_ho_y200_430"] == 0, (id_, sex)
        if "toc-sau" in layers:
            stats["px_hai_lop_toc_chong_nhau"] = count(ImageChops.multiply(*masks))
    elif slot == "hat":
        brim = layers["non-truoc"]
        stats["y_cuoi_vanh"] = ALPHA(brim).getbbox()[3] - 1
        assert stats["y_cuoi_vanh"] <= ANCHORS[sex][5][1], (id_, sex)
        stats["px_toc_giu_trong_mat_na"] = count(diagnostic)
    else:
        dark = ALPHA(metal)
        iris = ALPHA(LAYER(sex, "mat-trong"))
        whites = LAYER(sex, "mat-trang")
        stats["phan_tram_trong_con_thay"] = round(100 * (1 - count(ImageChops.multiply(dark, iris)) / count(iris)), 2)
        stats["px_de_len_day_trong"] = count(ImageChops.multiply(dark, iris).crop((0, 572, 1200, 620)))
        stats["px_de_len_mi_tren"] = count(ImageChops.multiply(dark, upper_lash(whites)))
        assert stats["phan_tram_trong_con_thay"] >= 80, (id_, sex)
        assert stats["px_de_len_mi_tren"] == stats["px_de_len_day_trong"] == 0, (id_, sex)
    for name, art in layers.items():
        target = out / f"mau-{name}-{sex}.png"
        art.save(target)
        outer, inside = MEASURE["measure"](target)
        stats[name + "_net"] = {key: MEASURE["summary"](value) for key, value in outer.items()}
        stats[name + "_net"]["inner"] = MEASURE["summary"](inside)
    return stats, mask


def diagram(sex, slot, mask, keep):
    diagram = Image.new("RGBA", SIZE, "#fffaf0")
    draw = ImageDraw.Draw(diagram)
    box = BOXES[slot][sex]
    draw.rectangle(box, fill="#e6efe5", outline="#467656", width=4)
    slim = ALPHA(LAYER(sex, "dau-tron"))
    diagram.alpha_composite(Image.composite(Image.new("RGBA", SIZE, "#ead6c7"), EMPTY, slim))
    if slot != "hat":
        for eye in EYES[sex]:
            draw.rectangle(eye, fill="#f1dcd1", outline="#c46550", width=3)
    diagram.alpha_composite(Image.composite(Image.new("RGBA", SIZE, "#43737b"), EMPTY, mask))
    draw = ImageDraw.Draw(diagram)
    draw.rectangle(box, outline="#467656", width=4)
    if slot == "hat":
        cutoff = ANCHORS[sex][5][1]
        draw.line((box[0], cutoff, box[2], cutoff), fill="#c46550", width=4)
        diagram.alpha_composite(Image.composite(Image.new("RGBA", SIZE, "#8ba987"), EMPTY, keep))
    elif slot == "hair":
        for eye in EYES[sex]:
            draw.rectangle(eye, outline="#c46550", width=3)
    anchors = ANCHORS[sex]
    if slot == "hair":
        draw.line((600, 142, 600, 940), fill="#d19853", width=3)
        indices = (2, 3, 6)
    elif slot == "glasses":
        indices = (0, 1, 2, 3, 4)
    else:
        indices = (5,)
    for i in indices:
        x, y = anchors[i]
        draw.ellipse((x-6, y-6, x+6, y+6), fill="#ffe2a2", outline="#783c29", width=2)
    return diagram


def current(id_, sex):
    img = Image.open(HERE / f"cu/{id_}-{SEX[sex]}.png").convert("RGBA")
    result = Image.new("RGBA", SIZE)
    result.alpha_composite(img, (200, 0))
    return result


def sheets(id_, out, avatars, diagrams, mixes):
    title = TITLES[id_]
    compare = SHEET(1196, 584, title, "Cùng tỉ lệ và mốc đầu · ảnh hiện hành từ FigureStage A2")
    geo = SHEET(1010, 638, f"{title} · Hộp và neo",
                "Xanh lá: hộp; xanh lam: alpha ≥128; đỏ: vùng mắt hoặc giới hạn vành; vàng: neo")
    mini = SHEET(830, 376, f"{title} · Cỡ hiển thị", "Nearest, giữ đúng số pixel nguồn ở từng hệ số")
    for i, sex in enumerate(SEX):
        label = BOARD["SEX"][sex][0]
        x = 26 + i * 582
        PANEL(compare, (x, 112), (272, 435), f"{label} · Hiện hành", current(id_, sex), VIEW)
        PANEL(compare, (x + 286, 112), (272, 435), f"{label} · Đề xuất", avatars[sex], VIEW)
        PANEL(geo, (32 + i * 483, 103), (464, 507), label, diagrams[sex], (255, 42, 945, 1130))
        avatars[sex].save(out / f"ghep-{sex}.png")
    for i, ratio in enumerate((12, 18)):
        x = 30 + 400 * i
        PANEL(mini, (x, 108), (370, 231), f"1/{ratio} · {'960 × 540' if ratio == 12 else '640 × 360'}")
        for j, sex in enumerate(SEX):
            art = avatars[sex].resize(tuple(round(v / ratio) for v in SIZE), NEAREST)
            mini.alpha_composite(art, (x + 67 + 159 * j, 154))
            LABEL(mini, (x + 69 + 159 * j, 310), BOARD["SEX"][sex][0], 17)
    columns = len(mixes) // 2
    mix = SHEET(30 + 379 * columns, 958, f"{title} · Phối",
                "Mặt nạ giữ tóc bên trong chóp mũ" if id_ == "hat_aviator" else "Đối chiếu cùng Mào Tù Trưởng hiện hành")
    for i, (name, avatar) in enumerate(mixes):
        x = 22 + 379 * (i % columns)
        y = 102 + 419 * (i // columns)
        PANEL(mix, (x, y), (358, 396), name, avatar, (240, 0, 960, 892))
    for filename, image in (("so-cu-moi", compare), ("hop-va-neo", geo), ("thu-nho", mini), ("phoi", mix)):
        image.save(out / f"{filename}.png")


def main():
    parts = {}
    metal = {}
    masks = {}
    plain = {}
    for sex in SEX:
        plain[sex] = {f"toc-{layer}": LAYER(sex, f"toc-{layer}") for layer in ("truoc", "sau")}
        glasses, metal[sex] = ART["rounds"](sex)
        hat = ART["aviator"](sex)
        opaque = hat["non-truoc"].getchannel("A").point(lambda value: 255 if value == 255 else 0)
        masks[sex] = opaque.filter(ImageFilter.MinFilter(7))
        parts[sex] = {"hair_short": ART["short"](sex), "hair_bob": ART["bob"](sex),
                      "hat_aviator": hat, "glasses_round": glasses}
    widest = {"non-truoc": wide_hat()}

    for id_ in TITLES:
        out = HERE / id_ / "concept"
        out.mkdir(parents=True, exist_ok=True)
        avatars, diagrams, mixes, report = {}, {}, [], {}
        for sex in SEX:
            layers = parts[sex][id_]
            stats, mask = measure(id_, sex, layers, masks[sex], metal[sex], out)
            label = BOARD["SEX"][sex][0]
            slot = id_.split("_")[0]
            if slot == "hat":
                avatars[sex] = compose(sex, plain[sex], layers, mask=masks[sex])
                naked = compose(sex, {}, layers)
                masks[sex].save(out / f"mau-mat-na-cat-toc-{sex}.png")
                stats["px_toc_lo_sau_khi_cat"] = 0
                for label_hair, hair in (("tóc nền", plain[sex]), ("Tóc Ngắn", parts[sex]["hair_short"]),
                                        ("Tóc Nâu cúp", parts[sex]["hair_bob"])):
                    proof = compose(sex, hair, layers, mask=masks[sex])
                    delta = ImageChops.difference(naked, proof)
                    changed = delta.getbbox(alpha_only=False)
                    assert changed is None, (sex, label_hair, changed)
                    mixes.append((f"{label} · {label_hair}", proof))
                raw = compose(sex, plain[sex], layers)
                mixes.append((f"{label} · Tóc nền trước cắt", raw))
            elif slot == "hair":
                avatars[sex] = compose(sex, layers)
                mixes.extend([(f"{label} · Tóc riêng", avatars[sex]),
                              (f"{label} · Mào Tù Trưởng", compose(sex, layers, widest))])
            else:
                avatars[sex] = compose(sex, plain[sex], glasses=layers["kinh"])
                mixes.extend([(f"{label} · Kính với tóc nền", avatars[sex]),
                              (f"{label} · Tóc Ngắn", compose(sex, parts[sex]["hair_short"], glasses=layers["kinh"])),
                              (f"{label} · Mào Tù Trưởng", compose(sex, plain[sex], widest, layers["kinh"]))])
            diagrams[sex] = diagram(sex, slot, mask, masks[sex])
            report[sex] = stats
        (out / "so-do.json").write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n")
        print(id_, json.dumps(report, ensure_ascii=False))
        sheets(id_, out, avatars, diagrams, mixes)


if __name__ == "__main__":
    main()
