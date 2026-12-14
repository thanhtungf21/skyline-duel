"""Dàn ảnh bằng các khung Godot đã xuất, giữ số đo theo pixel trận."""
from pathlib import Path
import sys

from PIL import Image

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "concept"))
from dung_to import GOLD, MUTED, WHITE, Sheet

RENDER = HERE / "render"
SHOTS = RENDER / "moc"
MOMENTS = {
    "spawn": (0, 55, 118, 169, 280),
    "hover": (0, 400, 800, 1200, 1600),
    "pickup": (0, 55, 120, 265, 420),
}


def resize(image, factor):
    return image.resize(tuple(round(dim*factor) for dim in image.size), Image.Resampling.NEAREST)


def frame(tag, phase, ms):
    return Image.open(SHOTS / f"{tag}-{phase}-{ms:03d}.png")


def storyboard():
    sheet = Sheet(1264, 1015, "B2", "Nhịp hoạt ảnh trong Godot",
                  "Bến Mây · nguồn 960×540. Ảnh cắt có tâm và khung nhặt để đối chiếu từng mốc.", gate="B")
    phases = (("spawn", "Xuất hiện · 280 ms", ("Tia", "Vầng sáng", "Thân ~0,95", "Vượt ~1,15", "Ổn định 1,00")),
              ("hover", "Lơ lửng · chu kỳ 1,6 s", ("Tâm", "−2,5 px", "Tâm", "+2,5 px", "Tâm")),
              ("pickup", "Bóng nổ · 120 ms  /  Icon bay · 300 ms",
               ("Đạn trong khung", "Đạn đi tiếp", "Icon bắt đầu bay", "Icon đang bay", "Ô +30% viền vàng")))
    for row, (phase, title, labels) in enumerate(phases):
        top = 175 + row * 267
        sheet.text((36, top), title, 22, WHITE, True)
        for i, (ms, label) in enumerate(zip(MOMENTS[phase], labels)):
            x = 36 + i * 240
            sheet.box((x, top+40, x+225, top+248))
            image = frame("ben-may-960", phase, ms)
            if phase == "pickup":
                # Crop actual positions from the much wider foreground-to-HUD panel.
                areas = ((0, 108, 90, 192), (0, 108, 90, 192), (0, 130, 90, 214),
                         (194, 28, 284, 112), (426, 165, 511, 248))
                image = image.crop(areas[i])
            sheet.pic(resize(image, 1.8), x+30, top+67)
            sheet.text((x+12, top+47), f"{ms} ms", 14, GOLD, True)
            sheet.text((x+12, top+224), label, 14, WHITE, True)
    sheet.text((36, 985), "Chỉ hàng giữa hiện khung kiểm 30×30. Ảnh nhận thưởng toàn khung nằm trong thư mục render.", 14, MUTED)
    sheet.image.convert("RGB").save(HERE/"B2-nhip-hoat-anh.png", optimize=True)


if __name__ == "__main__":
    storyboard()
