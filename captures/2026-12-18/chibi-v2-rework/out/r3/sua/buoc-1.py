"""R3 fix round, step 1: annotate the Tóc Vuốt xanh problems and try the open-hat mask rule
on Mũ Thuyền trưởng. Reuses the R3 Gate A layers; draws no new art."""
import runpy
from pathlib import Path

from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
C = runpy.run_path(str(HERE.parent / "dung-concept.py"))
A, ART = C["A"], C["ART"]
SIZE, SEX, STACK, ALPHA = C["SIZE"], C["SEX"], C["STACK"], C["ALPHA"]
SHEET, PANEL, LABEL = C["SHEET"], C["PANEL"], C["LABEL"]
compose, keep_hair, current, HAIRS = C["compose"], C["keep_hair"], C["current"], C["HAIRS"]
RED = "#c8322a"
HEAD = (330, 130, 870, 720)


def hairs(sex):
    return {
        HAIRS[0]: {f"toc-{k}": A["LAYER"](sex, f"toc-{k}") for k in ("sau", "truoc")},
        HAIRS[1]: A["ART"]["short"](sex),
        HAIRS[2]: A["ART"]["bob"](sex),
        HAIRS[3]: ART["swept"](sex),
        HAIRS[4]: ART["tousled"](sex),
    }


def open_hat_keep(hat, tuck=6):
    """White keeps hair. Cut only hair above the front brim line; the line runs flat
    past both hat edges so side and long hair below the brim stay."""
    front = hat["non-truoc"].getchannel("A")
    x0, _, x1, _ = front.getbbox()
    px = front.load()
    bottom = {}
    for x in range(x0, x1):
        ys = [y for y in range(SIZE[1]) if px[x, y] > 0]
        if ys:
            bottom[x] = max(ys) - tuck
    left, right = bottom[min(bottom)], bottom[max(bottom)]
    keep = Image.new("L", SIZE, 255)
    draw = ImageDraw.Draw(keep)
    for x in range(SIZE[0]):
        y = bottom.get(x, left if x < x0 else right)
        draw.line((x, 0, x, y), fill=0)
    return keep


def mark(img, box, n, view):
    """Red ring plus number, in canvas coordinates, on a view-cropped copy."""
    draw = ImageDraw.Draw(img)
    x0, y0, x1, y1 = (box[0] - view[0], box[1] - view[1], box[2] - view[0], box[3] - view[1])
    draw.ellipse((x0, y0, x1, y1), outline=RED, width=7)
    cx, cy = x1 - 10, y0 - 6
    draw.ellipse((cx - 24, cy - 24, cx + 24, cy + 24), fill=RED)
    LABEL(img, (cx - 9, cy - 18), str(n), 30, "#ffffff", bold=True)


def swatch(layer):
    """Most common opaque colour of a layer, for the colour note."""
    rgba = layer.convert("RGBA").getdata()
    counts = {}
    for r, g, b, a in rgba:
        if a == 255:
            counts[(r, g, b)] = counts.get((r, g, b), 0) + 1
    return max(counts, key=counts.get)


def swept_sheet():
    sheet = SHEET(1240, 980, "Tóc Vuốt xanh · Lỗi cần sửa",
                  "Trái: hiện hành FigureStage · phải: R3 cổng A · vòng đỏ đánh số theo ghi chú")
    marks = {  # canvas boxes per sex: 1 straight hairline, 2 lost spikes
        "nam": [(1, (430, 395, 790, 470)), (2, (420, 150, 860, 290))],
        "nu": [(1, (420, 400, 790, 470)), (2, (420, 150, 860, 290))],
    }
    for i, sex in enumerate(SEX):
        y = 100 + i * 430
        cur = current("hair_swept", sex, HEAD)
        new = compose(sex, ART["swept"](sex)).crop(HEAD)
        for n, box in marks[sex]:
            mark(new, box, n, HEAD)
        label = C["sex_label"](sex)
        PANEL(sheet, (26, y), (560, 410), f"{label} · Hiện hành", cur)
        PANEL(sheet, (600, y), (560, 410), f"{label} · R3 cổng A", new)
    old = swatch(current("hair_swept", "nam", (480, 170, 720, 300)))
    new = swatch(ART["swept"]("nam")["toc-truoc"])
    draw = ImageDraw.Draw(sheet)
    LABEL(sheet, (30, 940), "3 · Màu chủ đạo: hiện hành", 19)
    draw.rectangle((300, 938, 350, 966), fill=old, outline="#39251e")
    LABEL(sheet, (362, 940), f"#{old[0]:02x}{old[1]:02x}{old[2]:02x}   R3", 19)
    draw.rectangle((520, 938, 570, 966), fill=new, outline="#39251e")
    LABEL(sheet, (582, 940), f"#{new[0]:02x}{new[1]:02x}{new[2]:02x}", 19)
    return sheet


def captain_sheet():
    view = (255, 32, 945, 870)
    sheet = SHEET(30 + 6 * 300, 111 + 5 * 300, "Mũ Thuyền trưởng · Cắt tóc: R3 cổng A và quy tắc nón hở",
                  "Ba cột trái: Nam · ba cột phải: Nữ · mỗi giới: chưa cắt, cắt kiểu R3 (giữ tóc trong chóp), cắt kiểu nón hở (chỉ cắt trên vành)")
    keeps = {}
    for i, sex in enumerate(SEX):
        hat = ART["captain"](sex)
        old, new = keep_hair(hat), open_hat_keep(hat)
        keeps[sex] = (hat, new)
        label = C["sex_label"](sex)
        for row, (name, hair) in enumerate(hairs(sex).items()):
            name = name.replace("Tóc nền", "Nền").replace("Tóc ", "")
            for col, (tag, mask) in enumerate((("Chưa cắt", None), ("R3", old), ("Nón hở", new))):
                art = compose(sex, hair, hat, mask=mask)
                PANEL(sheet, (22 + (3 * i + col) * 300, 102 + row * 300), (288, 288),
                      f"{name} · {tag}", art, view)
    return sheet, keeps


def flaps_sheet():
    """Rear-layer pieces visible beside the ears once hair no longer covers them."""
    view = (300, 140, 900, 620)
    sheet = SHEET(1240, 560, "Mũ Thuyền trưởng · Lớp nón sau lộ cạnh tai",
                  "Đầu không tóc · vòng đỏ: phần lớp nón sau nằm dưới vành, trông như tóc mai giả")
    for i, sex in enumerate(SEX):
        hat = ART["captain"](sex)
        art = compose(sex, {}, hat).crop(view)
        rear = hat["non-sau"].getchannel("A")
        front = hat["non-truoc"].getchannel("A")
        bottom = front.getbbox()[3]
        below = rear.crop((0, bottom - 40, SIZE[0], SIZE[1])).getbbox()
        if below:
            x0, y0, x1, y1 = below
            y0 += bottom - 40
            y1 += bottom - 40
            mark(art, (x0 - 14, y0 - 14, x0 + 70, y1 + 14), 1, view)
            mark(art, (x1 - 70, y0 - 14, x1 + 14, y1 + 14), 2, view)
        PANEL(sheet, (26 + i * 600, 100), (580, 430), C["sex_label"](sex), art)
    return sheet


def mask_sheet(keeps):
    sheet = SHEET(1240, 640, "Mũ Thuyền trưởng · Mặt nạ nón hở",
                  "Trắng giữ tóc · đen cắt tóc · đường cắt là đáy vành trước lùi 6 px, kéo phẳng ra hai bên")
    for i, sex in enumerate(SEX):
        hat, keep = keeps[sex]
        view = (200, 0, 1000, 900)
        tile = Image.merge("RGBA", [keep] * 3 + [Image.new("L", SIZE, 255)])
        ghost = hat["non-truoc"].copy()
        ghost.putalpha(ghost.getchannel("A").point(lambda a: a * 45 // 100))
        tile.alpha_composite(ghost)
        keep.save(HERE / f"mat-na-non-ho-thuyen-truong-{sex}.png")
        PANEL(sheet, (26 + i * 600, 100), (580, 510), C["sex_label"](sex), tile, view)
    return sheet


def main():
    swept_sheet().save(HERE / "toc-vuot-xanh-loi.png")
    sheet, keeps = captain_sheet()
    sheet.save(HERE / "mu-thuyen-truong-cat-toc.png")
    flaps_sheet().save(HERE / "mu-thuyen-truong-non-sau.png")
    mask_sheet(keeps).save(HERE / "mu-thuyen-truong-mat-na.png")


if __name__ == "__main__":
    main()
