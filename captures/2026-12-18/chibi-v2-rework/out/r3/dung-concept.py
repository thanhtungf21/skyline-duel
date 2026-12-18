"""Build R3 Gate A sheets and verify alpha geometry using the R2 compositor."""
import json
import runpy
from functools import cache
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter

HERE = Path(__file__).resolve().parent
R2 = HERE.parent / "r2"
A = runpy.run_path(str(R2 / "dung-concept.py"))
B = runpy.run_path(str(R2 / "xuat-cong-b.py"))
ART = runpy.run_path(str(HERE / "ve-phu-kien.py"))
SIZE, LAYER, STACK, ALPHA, COUNT = (A[key] for key in ("SIZE", "LAYER", "STACK", "ALPHA", "count"))
SEX, SHEET, PANEL, LABEL = (A[key] for key in ("SEX", "SHEET", "PANEL", "LABEL"))
EYES, ANCHORS = A["EYES"], A["ANCHORS"]
NAMES = {
    "hair_swept": "Tóc Vuốt xanh", "hair_tousled": "Tóc Rối",
    "glasses_lam": "Kính Lam", "glasses_gala": "Kính Dạ Hội",
    "hat_captain": "Mũ Thuyền trưởng", "hat_chieftain": "Mào Tù Trưởng",
    "hat_cloud_cap": "Mũ lưỡi trai Mây",
}
DRAW = {
    "hair_swept": ART["swept"], "hair_tousled": ART["tousled"],
    "glasses_lam": lambda sex: ART["glasses"](sex, False),
    "glasses_gala": lambda sex: ART["glasses"](sex, True),
    "hat_captain": ART["captain"], "hat_chieftain": ART["chieftain"], "hat_cloud_cap": ART["cloud"],
}
HAIRS = ("Tóc nền NV0e", "Tóc Ngắn", "Tóc Nâu cúp", "Tóc Vuốt xanh", "Tóc Rối")
HATS = ("hat_aviator", "hat_chieftain")
HAT_NAMES = {"hat_aviator": "Mũ Phi công R2", "hat_chieftain": NAMES["hat_chieftain"]}
CHIEFTAIN_BOX = (315, 45, 890, 755)
NEAREST = Image.Resampling.NEAREST
# Axial samples across the five broad Rối locks and their four silhouette notches.
# Inclusive endpoints on the source canvas, ordered from left to right.
TOUSLED_WIDTHS = ((360, 335, 360, 390), (398, 214, 455, 214), (540, 172, 629, 172),
                  (676, 172, 740, 172), (840, 227, 840, 286))
TOUSLED_GAPS = ((395, 215, 395, 259), (401, 192, 455, 192),
                (630, 172, 675, 172), (793, 230, 835, 230))


def sex_label(sex):
    return A["BOARD"]["SEX"][sex][0]


def slot_box(item, sex):
    return CHIEFTAIN_BOX if item == "hat_chieftain" else A["BOXES"][item.split("_")[0]][sex]


def keep_hair(hat):
    # R2's white keep-mask: the alpha-255 front inset by three source pixels.
    opaque = hat["non-truoc"].getchannel("A").point(lambda value: 255 if value == 255 else 0)
    return opaque.filter(ImageFilter.MinFilter(7))


def aviator_from_b(sex):
    folder = R2 / "hat_aviator/ingame"
    origins = json.loads((folder / "layers.json").read_text())
    layers = {}
    for name in ("non-sau", "non-truoc", "mat-na-cat-toc"):
        stem = f"{name}-{sex}"
        x, y = origins[stem]
        mode = "L" if name == "mat-na-cat-toc" else "RGBA"
        layer = B["load_layer"](folder / f"{stem}.png", (x, y - B["DOWN"]), mode)
        with Image.open(R2 / f"hat_aviator/concept/mau-{stem}.png") as source:
            assert source.convert(mode).tobytes() == layer.tobytes(), stem
        layers[name] = layer
    return {name: layers[name] for name in ("non-sau", "non-truoc")}, layers["mat-na-cat-toc"]


def eye_window(mask, sex):
    return sum(COUNT(mask.crop(box)) for box in EYES[sex])


def changed_pixels(before, after):
    delta = ImageChops.difference(before, after)
    r, g, b, a = delta.split()
    changed = ImageChops.lighter(ImageChops.lighter(r, g), ImageChops.lighter(b, a))
    return sum(changed.histogram()[1:])


@cache
def base(sex):
    return (LAYER(sex, "than-NV0d"), *A["HEAD"](sex))


def compose(sex, hair, hat=None, glasses=None, mask=None):
    # R2 compose order, with cached immutable NV0e art.
    hat = hat or {}
    empty = A["EMPTY"]
    hair_back = hair.get("toc-sau", empty)
    hair_front = hair.get("toc-truoc", empty)
    if mask is not None:
        hair_back = A["cut"](hair_back, mask)
        hair_front = A["cut"](hair_front, mask)
    return STACK(hat.get("non-sau", empty), hair_back, *base(sex),
                 glasses or empty, hair_front, hat.get("non-truoc", empty))


def lens_checks(sex, metal, hairs):
    opaque = ALPHA(metal)
    iris = ALPHA(LAYER(sex, "mat-trong"))
    blocked = ImageChops.multiply(opaque, iris)
    lash = A["upper_lash"](LAYER(sex, "mat-trang"))
    return {
        "gong_be_day_thiet_ke_px": 18,
        "phan_tram_trong_con_thay": {
            name: round(100 * (1 - COUNT(ImageChops.multiply(
                ImageChops.lighter(opaque, ALPHA(hair["toc-truoc"])), iris)) / COUNT(iris)), 2)
            for name, hair in hairs.items()
        },
        "px_de_len_mi_tren": COUNT(ImageChops.multiply(opaque, lash)),
        "px_de_len_day_trong": COUNT(blocked.crop((0, 572, 1200, 620))),
        "px_gong_trong_hop_mat": eye_window(opaque, sex),
    }


def hat_checks(sex, layers, mask, hairs):
    front = ALPHA(layers["non-truoc"])
    rear = ALPHA(layers["non-sau"])
    behind = ImageChops.subtract(rear, ALPHA(STACK(*base(sex))))
    no_hair = compose(sex, {}, layers)
    leaks = {name: changed_pixels(no_hair, compose(sex, hair, layers, mask=mask))
             for name, hair in hairs.items()}

    # The current NV1 body pipeline includes its own female_hair_back crop.
    if sex == "nu":
        xy = B["GAME_ORIGINS"]["female_hair_back"]
        current = B["load_layer"](B["GAME"] / "female_hair_back.png", (xy[0], xy[1] - B["DOWN"]))
        leaks["female_hair_back hiện hành + tóc trước V3"] = changed_pixels(
            no_hair, compose(sex, {**hairs[HAIRS[0]], "toc-sau": current}, layers, mask=mask))
    return {
        "y_cuoi_vanh": front.getbbox()[3] - 1,
        "y_gioi_han_may": ANCHORS[sex][5][1],
        "px_vanh_vao_hop_mat": eye_window(front, sex),
        "px_long_non_vao_hop_mat": eye_window(rear, sex),
        "px_long_non_vao_hop_mat_con_thay": eye_window(behind, sex),
        "px_toc_giu_trong_mat_na": COUNT(mask),
        "px_toc_lo_sau_khi_cat": leaks,
    }


def sample_locks(mask, segments, value):
    samples = []
    for x0, y0, x1, y1 in segments:
        values = mask.crop((x0, y0, x1+1, y1+1)).histogram()
        length = x1 - x0 + y1 - y0 + 1
        assert values[value] == length, (x0, y0, x1, y1, values[value], length)
        samples.append({"doan_xyxy": (x0, y0, x1, y1), "px": length})
    return samples


def notes_for(sex, item, layers, metal, keep, hairs, out):
    slot = item.split("_")[0]
    box = slot_box(item, sex)
    mask = ALPHA(STACK(*layers.values()))
    report = {"bbox_alpha_128_xyxy": mask.getbbox(), "hop_o_xyxy": box,
              "px_ngoai_hop": COUNT(mask) - COUNT(mask.crop(box))}
    if slot == "hair":
        skull = ALPHA(LAYER(sex, "dau-tron"))
        report["px_vao_hop_mat"] = eye_window(mask, sex)
        report["px_so_ho_y200_430"] = COUNT(ImageChops.subtract(skull, mask).crop((390, 200, 810, 431)))
        if item == "hair_tousled":
            report["lat_do_5_lon"] = sample_locks(mask, TOUSLED_WIDTHS, 255)
            report["lat_do_4_khe"] = sample_locks(mask, TOUSLED_GAPS, 0)
    elif slot == "hat":
        report.update(hat_checks(sex, layers, keep, hairs))
        keep.save(out / f"mau-mat-na-cat-toc-{sex}.png")
    else:
        report.update(lens_checks(sex, metal, hairs))

    assert report["px_ngoai_hop"] == 0, (item, sex, report)
    if slot == "hair":
        assert report["px_vao_hop_mat"] == report["px_so_ho_y200_430"] == 0, (item, sex, report)
        if item == "hair_tousled":
            assert min(s["px"] for s in report["lat_do_5_lon"]) >= 54
            assert min(s["px"] for s in report["lat_do_4_khe"]) >= 36
    elif slot == "hat":
        assert report["y_cuoi_vanh"] < report["y_gioi_han_may"], (item, sex, report)
        assert report["px_vanh_vao_hop_mat"] == report["px_long_non_vao_hop_mat"] == 0, (item, sex, report)
        assert not any(report["px_toc_lo_sau_khi_cat"].values()), (item, sex, report)
    else:
        assert min(report["phan_tram_trong_con_thay"].values()) >= 80, (item, sex, report)
        assert report["px_de_len_mi_tren"] == report["px_de_len_day_trong"] == 0, (item, sex, report)

    for name, art in layers.items():
        filename = out / f"mau-{name}-{sex}.png"
        art.save(filename)
        outer, inner = A["MEASURE"]["measure"](filename)
        summary = A["MEASURE"]["summary"]
        report[f"{name}_net"] = {**{key: summary(values) for key, values in outer.items()},
                                 "inner": summary(inner)}
    return report, mask


def diagram(sex, item, mask, keep, report):
    slot = item.split("_")[0]
    box = slot_box(item, sex)
    if slot == "hat":
        # The overlay shows both rectangles through the rear layer as well as the brow limit.
        canvas = Image.new("RGBA", SIZE, "#fffaf0")
        draw = ImageDraw.Draw(canvas)
        draw.rectangle(box, fill="#e6efe5", outline="#467656", width=4)
        canvas.alpha_composite(Image.composite(Image.new("RGBA", SIZE, "#ead6c7"), A["EMPTY"],
                                              ALPHA(LAYER(sex, "dau-tron"))))
        canvas.alpha_composite(Image.composite(Image.new("RGBA", SIZE, "#43737b"), A["EMPTY"], mask))
        canvas.alpha_composite(Image.composite(Image.new("RGBA", SIZE, "#8ba987"), A["EMPTY"], keep))
        draw = ImageDraw.Draw(canvas)
        bx, by = ANCHORS[sex][5]
        draw.line((box[0], by, box[2], by), fill="#c46550", width=4)
        draw.ellipse((bx-7, by-7, bx+7, by+7), fill="#ffe2a2", outline="#783c29", width=2)
    else:
        canvas = A["diagram"](sex, slot, mask, None)
        draw = ImageDraw.Draw(canvas)
    for x0, y0, x1, y1 in EYES[sex]:
        draw.rectangle((x0, y0, x1-1, y1-1), outline="#c46550", width=3)
    x, y, right, bottom = box
    LABEL(canvas, (285, 777 if slot != "hair" else 976), f"Hộp ({x}, {y}, {right-x}, {bottom-y})", 28)
    bbox = ", ".join(map(str, report["bbox_alpha_128_xyxy"]))
    LABEL(canvas, (285, 820 if slot != "hair" else 1019), f"Alpha ≥128 ({bbox})", 25)
    if slot == "hat":
        LABEL(canvas, (285, 866), f"Vành y{report['y_cuoi_vanh']} · Mày y{report['y_gioi_han_may']}", 25)
    if item == "hair_tousled":
        for segment in TOUSLED_WIDTHS:
            draw.line(segment, fill="#ffe2a2", width=3)
        for segment in TOUSLED_GAPS:
            draw.line(segment, fill="#ae4a78", width=3)
        LABEL(canvas, (285, 1062), "Vàng nhạt: lọn · hồng tím: khe", 25)
    return canvas


def current(item, sex, view):
    with Image.open(HERE / f"cu/{item}-{SEX[sex]}.png") as snapshot:
        result = Image.new("RGBA", (1200, 2000))
        result.alpha_composite(snapshot.convert("RGBA"), (200, 0))
        return result.crop((view[0], view[1] + 200, view[2], view[3] + 200))


def comparison_sheets(item, out, avatars, diagrams):
    title = NAMES[item]
    compare = SHEET(1196, 570, title, "Cùng tỷ lệ và mốc đầu · hiện trạng FigureStage trên Xvfb")
    geo = SHEET(1010, 720, f"{title} · Hộp và neo",
                "Lục: hộp và vùng giữ tóc (nón) · lam: alpha ≥128 · đỏ: mắt/mày · vàng: neo")
    mini = SHEET(830, 376, f"{title} · Cỡ hiển thị", "Nearest theo đúng số pixel nguồn ở mỗi hệ số")
    view = (216, -148, 984, 850) if item == "hat_chieftain" else (216, 32, 984, 905)
    diagram_bottom = 1125 if item.startswith("hair") else 918
    for i, sex in enumerate(SEX):
        label = sex_label(sex)
        x = 26 + i * 582
        PANEL(compare, (x, 108), (272, 434), f"{label} · Hiện hành", current(item, sex, view))
        PANEL(compare, (x + 286, 108), (272, 434), f"{label} · Đề xuất", avatars[sex], view)
        PANEL(geo, (32 + i * 483, 103), (464, 590), label, diagrams[sex], (255, 36, 945, diagram_bottom))
        avatars[sex].save(out / f"ghep-{sex}.png")
    for i, ratio in enumerate((12, 18)):
        x = 30 + 400 * i
        PANEL(mini, (x, 108), (370, 231), f"1/{ratio} · {'960 × 540' if ratio == 12 else '640 × 360'}")
        for j, sex in enumerate(SEX):
            art = avatars[sex].resize(tuple(round(value / ratio) for value in SIZE), NEAREST)
            mini.alpha_composite(art, (x + 67 + 159 * j, 154))
            LABEL(mini, (x + 69 + 159 * j, 310), sex_label(sex), 17)
    for name, board in (("so-cu-moi", compare), ("hop-va-neo", geo), ("thu-nho", mini)):
        board.save(out / f"{name}.png")


def mix_sheet(item, parts, hairs, combo_hats, avatars):
    slot = item.split("_")[0]
    columns = 4 if slot == "hat" else (3 if slot == "hair" else 4)
    rows = len(HAIRS) if slot == "hat" else 2
    subtitle = ("Mỗi hàng một kiểu tóc · so trước và sau cắt ở cả hai giới" if slot == "hat"
                else "Mũ Phi công dùng lớp cổng B đặt lại ở gốc V3 · tóc đã cắt khi đội nón")
    sheet = SHEET(30 + columns * 356, 111 + rows * 337, f"{NAMES[item]} · Phối", subtitle)
    view = (255, 32, 945, 870)

    def panel(row, col, label, art):
        PANEL(sheet, (22 + col * 356, 102 + row * 337), (337, 320), label, art, view)

    for i, sex in enumerate(SEX):
        label = sex_label(sex)
        if slot == "hat":
            art = parts[sex][item]
            keep = keep_hair(art)
            for row, (name, hair) in enumerate(hairs[sex].items()):
                panel(row, 2*i, f"{label} · {name} · Trước", compose(sex, hair, art))
                panel(row, 2*i+1, f"{label} · {name} · Sau", compose(sex, hair, art, mask=keep))
        else:
            panel(i, 0, f"{label} · Đề xuất", avatars[sex])
            hair = parts[sex][item] if slot == "hair" else hairs[sex][HAIRS[0]]
            glasses = None if slot == "hair" else parts[sex][item]["kinh"]
            for col, hat in enumerate(HATS, start=1):
                layers, keep = combo_hats[sex][hat]
                panel(i, col, f"{label} · {HAT_NAMES[hat]}", compose(sex, hair, layers, glasses, keep))
            if slot == "glasses":
                panel(i, 3, f"{label} · Tóc Rối", compose(sex, hairs[sex]["Tóc Rối"], glasses=glasses))
    return sheet


def main():
    parts, hairs, combo_hats, frames = {}, {}, {}, {}
    for sex in SEX:
        parts[sex], frames[sex] = {}, {}
        for item, draw in DRAW.items():
            sketch = draw(sex)
            if item.startswith("glasses"):
                sketch, frames[sex][item] = sketch
            parts[sex][item] = sketch
        hairs[sex] = {
            HAIRS[0]: {f"toc-{key}": LAYER(sex, f"toc-{key}") for key in ("sau", "truoc")},
            HAIRS[1]: A["ART"]["short"](sex),
            HAIRS[2]: A["ART"]["bob"](sex),
            HAIRS[3]: parts[sex]["hair_swept"],
            HAIRS[4]: parts[sex]["hair_tousled"],
        }
        chief = parts[sex]["hat_chieftain"]
        combo_hats[sex] = {"hat_aviator": aviator_from_b(sex), "hat_chieftain": (chief, keep_hair(chief))}

    for item, title in NAMES.items():
        out = HERE / item / "concept"
        out.mkdir(parents=True, exist_ok=True)
        avatars, diagrams, reports = {}, {}, {}
        for sex in SEX:
            layers = parts[sex][item]
            keep = keep_hair(layers) if item.startswith("hat") else None
            reports[sex], mask = notes_for(sex, item, layers, frames[sex].get(item), keep, hairs[sex], out)
            diagrams[sex] = diagram(sex, item, mask, keep, reports[sex])
            hair = layers if item.startswith("hair") else hairs[sex][HAIRS[0]]
            avatars[sex] = compose(sex, hair, layers if keep is not None else None, layers.get("kinh"), keep)
        (out / "so-do.json").write_text(json.dumps(reports, ensure_ascii=False, indent=2) + "\n")
        comparison_sheets(item, out, avatars, diagrams)
        mix_sheet(item, parts, hairs, combo_hats, avatars).save(out / "phoi.png")
        print(title, flush=True)


if __name__ == "__main__":
    main()
