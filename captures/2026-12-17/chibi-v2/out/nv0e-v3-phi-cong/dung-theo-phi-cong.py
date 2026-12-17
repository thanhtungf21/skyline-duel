"""Căn dáng đồ nền NV0e vào số đo chính diện Phi công NV0c."""
from math import hypot
from pathlib import Path
from runpy import run_path
from shutil import copyfile

from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parent
PREVIOUS = OUT.parent / "nv0e-v2-can-tay"
PILOT = OUT.parent / "nv0c"
BASE = run_path(str(OUT.parent / "nv0e-v2" / "dung-nv0e.py"))
rgba = BASE["rgba"]
interp = BASE["interp"]
smooth = BASE["smooth"]
ORDER = BASE["ORDER"]
SIZE = BASE["SIZE"]
RGB = {"nam": "DB8B1B", "nu": "07968A"}

# (x trái, y). Mốc nguồn là điểm đặt trên art vòng 2, phần khớp
# khuất là ước lượng. Mốc đích đọc từ NV0c, với cùng ổ cổ SK1.
SOURCE = {
    "nam": [(451, 810), (393, 971), (386, 1109), (394, 1223),
            (533, 1090), (522, 1286), (511, 1442), (486, 1560)],
    "nu": [(459, 806), (429, 970), (400, 1124), (400, 1229),
           (534, 1091), (530, 1294), (524, 1440), (520, 1560)],
}
TARGET = {
    "nam": [(435, 793), (403, 964), (389, 1114), (400, 1232),
            (527, 1099), (508, 1297), (510, 1448), (486, 1561)],
    "nu": [(446, 793), (418, 972), (388, 1124), (399, 1258),
           (526, 1102), (515, 1335), (510, 1496), (486, 1610)],
}
WAIST = {"nam": (1020, 1037), "nu": (1021, 1030)}
# Bề ngang thân áo mặc định được lấy theo thể tích người dưới cổ lông,
# lớp bomber và đai. Giãn chân ở đoạn dài, giữ chiều cao giày gần bản cũ.
TORSO_WIDTH = {
    "nam": [(750, 1), (780, 1.035), (915, 1.07), (1037, 1.055), (1100, 1.045), (1150, 1.02)],
    "nu": [(750, 1), (780, 1.055), (915, 1.10), (1030, 1.11), (1100, 1.035), (1205, 1.01)],
}

# Khoảng cách tới trục giữa tại khe ngực–bắp tay hay váy–bàn tay.
ARM_TRANSITION = {
    "nam": [(749, 119), (793, 125), (865, 106), (911, 112), (981, 136),
            (1050, 144), (1120, 151), (1170, 151), (1238, 150), (1260, 151)],
    "nu": [(749, 121), (793, 123), (866, 108), (916, 105), (981, 127),
           (1080, 144), (1145, 164), (1193, 179), (1220, 177), (1243, 158), (1271, 150)],
}


def source_point(x, y, sex):
    src = SOURCE[sex]
    dst = TARGET[sex]
    distance = abs(x - 600)
    side = -1 if x < 600 else 1
    waist_before, waist_after = WAIST[sex]
    torso_y = interp(y, [(0, 0), (752, 752), (793, 807),
                        (waist_after, waist_before), (dst[4][1], src[4][1]),
                        (dst[5][1], src[5][1]), (dst[6][1], src[6][1]),
                        (dst[7][1], src[7][1]), (1800, 1800)])
    width = interp(y, TORSO_WIDTH[sex] + [(1250, 1), (1800, 1)]) if y >= 750 else 1
    torso_d = distance / width

    leg_shift = interp(y, [(1110, 0), (dst[5][1], src[5][0] - dst[5][0]),
                           (dst[6][1], src[6][0] - dst[6][0]),
                           (dst[7][1], src[7][0] - dst[7][0]), (1800, 0)]) if y > 1110 else 0
    # Dời cả bắp chân và giày ra ngoài cùng trục chân, bảo toàn khe giữa hai chân.
    torso_d -= leg_shift * smooth(distance / 32)

    ay = [(0, 0), (752, 752)] + [(d[1], s[1]) for s, d in zip(src[:4], dst[:4])]
    ay += [(dst[3][1] + 12, src[3][1] + 12), (1800, 1800)]
    arm_y = interp(y, ay)
    arm_x = [(752, 0)] + [(d[1], s[0] - d[0]) for s, d in zip(src[:4], dst[:4])]
    arm_x += [(dst[3][1] + 14, src[3][0] - dst[3][0]), (1800, 0)]
    shift = interp(y, arm_x) if y > 752 else 0
    arm_width = interp(y, [(752, 1), (865, 1.04), (980, 1 if sex == "nam" else 1.10),
                           (1120, 1.03), (dst[3][1] - 26, 1.14), (dst[3][1], 1.12),
                           (1300, 1)]) if y > 752 else 1
    arm_center = 600 - interp(y, [(752, 481)] + [(d[1], d[0]) for d in dst[:4]] + [(1800, dst[3][0])])
    arm_d = arm_center + (distance - arm_center) / arm_width - shift
    boundary = interp(max(y, 749), ARM_TRANSITION[sex])
    blend_width = 42 if y < 855 else 18
    arm_weight = smooth((distance - boundary + blend_width / 2) / blend_width)
    arm_weight *= smooth((y - 751) / 26) * smooth((dst[3][1] + 25 - y) / 15)
    source_x = (1 - arm_weight) * torso_d + arm_weight * arm_d
    source_y = (1 - arm_weight) * torso_y + arm_weight * arm_y
    return 600 + side * source_x, source_y


def rebuild(body, sex):
    # Lưới biến dạng nghịch giữ nét/tô ảnh gốc, tách phép căn dọc của tay
    # khỏi thân để chỉnh cổ tay, ngón và chân độc lập.
    mesh = []
    for y in range(752, 1624, 8):
        for x in range(276, 924, 8):
            points = [(x, y), (x, y + 8), (x + 8, y + 8), (x + 8, y)]
            quad = tuple(coord for point in points for coord in source_point(*point, sex))
            mesh.append(((x, y, x + 8, y + 8), quad))
    new = body.transform(SIZE, Image.Transform.MESH, mesh, Image.Resampling.BICUBIC)
    new.paste(body.crop((0, 0, 1200, 752)), (0, 0))
    return new


def pose_sheet(pilot, before, dressed, bald, sex):
    box = (262, 140, 938, 1640)
    w, h = 325, 720
    sheet = Image.new("RGB", (w * 4, h + 41), "#f3e5d7")
    draw = ImageDraw.Draw(sheet)
    labels = ("Phi công NV0c", "NV0e trước sửa", "Thân mới · mốc khớp", "Ghép đủ lớp")
    for i, (im, label) in enumerate(zip((pilot, before, bald, dressed), labels)):
        bg = BASE["checker"]((676, 1500))
        bg.alpha_composite(im.crop(box))
        sheet.paste(bg.resize((w, h), Image.Resampling.LANCZOS).convert("RGB"), (i * w, 0))
        draw.text((i * w + 11, h + 8), label, fill="#39291f", font=BASE["FONT"])
    for i, points in ((0, TARGET[sex]), (1, SOURCE[sex]), (2, TARGET[sex])):
        def project(pt):
            return (i * w + (pt[0] - box[0]) * w / 676, (pt[1] - box[1]) * h / 1500)
        for chain, color in ((points[:4], "#0b8983"), (points[4:7], "#a34365")):
            for nodes in (chain, [(1200 - x, y) for x, y in chain]):
                coords = [project(pt) for pt in nodes]
                draw.line(coords, fill=color, width=2)
                for x, y in coords:
                    draw.ellipse((x - 3, y - 3, x + 3, y + 3), fill=color, outline="white")
    sheet.save(OUT / f"so-ti-le-{sex}.png")


def main():
    for sex, color in RGB.items():
        layers = {k: rgba(PREVIOUS / f"{k}-{sex}.png") for k in ORDER}
        before = BASE["composite"](layers, bytes.fromhex(color), hair=False)
        body = layers["than-NV0d"]
        layers["than-NV0d"] = rebuild(body, sex)
        for name in ORDER:
            target = OUT / f"{name}-{sex}.png"
            if name == "than-NV0d":
                layers[name].save(target)
            else:
                copyfile(PREVIOUS / target.name, target)
        copyfile(PREVIOUS / f"thu-mau-mat-{sex}.png", OUT / f"thu-mau-mat-{sex}.png")
        layers = {k: rgba(OUT / f"{k}-{sex}.png") for k in ORDER}
        bald = BASE["composite"](layers, bytes.fromhex(color), hair=False)
        dressed = BASE["composite"](layers, bytes.fromhex(color))
        pilot = rgba(PILOT / f"phac-chinh-dien-{sex}.png")
        bald.save(OUT / f"troc-khong-toc-{sex}.png")
        dressed.save(OUT / f"ghep-lai-{sex}.png")
        pose_sheet(pilot, before, dressed, bald, sex)
        pilot_alpha = pilot.getchannel("A").point(BASE["A128"])
        print(sex, "NV0c đế alpha128", pilot_alpha.getbbox()[3] - 1)
        for key, art in (("NV0e cũ", before), ("NV0e mới", bald)):
            a = art.getchannel("A").point(BASE["A128"])
            stops = [max(y for y in range(1190, 1275) if a.crop((lo, y, hi, y + 1)).getbbox())
                     for lo, hi in ((310, 424), (776, 890))]
            print(sex, key, "đế alpha128", a.getbbox()[3] - 1, "đầu ngón hai bên", stops)
            if key == "NV0e mới":
                assert abs(a.getbbox()[3] - 1 - TARGET[sex][-1][1]) <= 2
                assert all(abs(stop - TARGET[sex][3][1]) <= 2 for stop in stops)
                assert abs(stops[0] - stops[1]) <= 1
        for name, points in (("cũ", SOURCE[sex]), ("đích", TARGET[sex])):
            print(sex, name, [round(hypot(points[b][0] - points[a][0], points[b][1] - points[a][1]), 1)
                              for a, b in ((0, 1), (1, 2), (2, 3), (4, 5), (5, 6))])
        assert layers["than-NV0d"].crop((0, 0, 1200, 752)).tobytes() == body.crop((0, 0, 1200, 752)).tobytes()


if __name__ == "__main__":
    main()
