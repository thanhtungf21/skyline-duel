"""Dựng lại thư mục tham-chieu/ và tờ 00-to-tham-chieu.png của Set "Chiến sĩ bộ lạc".

Chạy từ gốc repo:  python3 -I captures/2026-12-11/set-chien-si-bo-lac/dung-tham-chieu.py
Ảnh nguồn đều nằm trong Git: art/equipment/body/chuan/ và concept áo
captures/2026-12-03/shirt-chieftain/nguon-imagegen.png.
"""
from pathlib import Path
import glob
import shutil

from PIL import Image, ImageDraw, ImageFont

D = Path(__file__).resolve().parent
R = D.parents[2]
C = R / "art/equipment/body/chuan"
T = D / "tham-chieu"

COPIES = {
    "01-ao-tu-truong-cuong-no-concept-2026-12-03.png": R / "captures/2026-12-03/shirt-chieftain/nguon-imagegen.png",
    "02-mao-tu-truong-front.png": C / "hat_chieftain_front.png",
    "03-mao-tu-truong-side.png": C / "hat_chieftain_side.png",
    # Ảnh chụp chân dung HUD, chỉ có trên máy đã chụp; thiếu thì bỏ qua.
    "04-mao-tu-truong-chan-dung.png": R / "captures/2026-12-10/sd11-mao-tu-truong/sd11-mao-chan-dung.png",
    "05-set-ninja-body-front-chuan.png": C / "body_ninja_front.png",
    "06-phi-cong-body-front-chuan.png": C / "body_front.png",
}
FIT = ["body_front", "body_hold", "body_hold-guide", "body_ground_0", "body_ground_0-guide",
       "body_ground_1", "body_ground_1-guide", "body_ground_2", "body_ground_2-guide",
       "head_front", "head_side"]


def font(size):
    for p in glob.glob("/usr/share/fonts/**/NotoSans-Bold.ttf", recursive=True) + \
            glob.glob("/usr/share/fonts/**/DejaVuSans-Bold.ttf", recursive=True):
        return ImageFont.truetype(p, size)
    return ImageFont.load_default()


def copy_refs():
    T.mkdir(exist_ok=True)
    for name, src in COPIES.items():
        if src.exists():
            shutil.copy(src, T / name)
        else:
            print("thiếu, bỏ qua:", src.relative_to(R))
    for f in FIT:
        shutil.copy(C / "fit" / f"{f}.png", T / f"fit-{f}.png")


def build_board():
    W, H = 2400, 1300
    bg = Image.new("RGB", (W, H), (236, 229, 214))
    d = ImageDraw.Draw(bg)
    d.text((40, 25), 'Set "Chiến sĩ bộ lạc" · tờ tham chiếu (cổng A chưa bắt đầu)', fill=(60, 40, 20), font=font(44))

    def put(name, box, label, crop=None, key_green=False):
        im = Image.open(T / name).convert("RGBA")
        if crop:
            im = im.crop(crop)
        if key_green:
            px = im.load()
            for y in range(im.height):
                for x in range(im.width):
                    r, g, b, a = px[x, y]
                    if g > 180 and r < 120 and b < 120:
                        px[x, y] = (0, 0, 0, 0)
        x0, y0, x1, y1 = box
        im.thumbnail((x1 - x0, y1 - y0 - 60))
        d.rectangle(box, outline=(150, 120, 80), width=3)
        bg.paste(im, (x0 + (x1 - x0 - im.width) // 2, y0 + 10), im)
        d.text((x0 + 10, y1 - 50), label, fill=(60, 40, 20), font=font(28))

    put("01-ao-tu-truong-cuong-no-concept-2026-12-03.png", (40, 100, 760, 1240),
        "1 · Áo Tù trưởng Cuồng Nộ (theo Sulan)", crop=(40, 100, 360, 600), key_green=True)
    put("02-mao-tu-truong-front.png", (790, 100, 1400, 700), "2 · Mào Tù Trưởng · chính diện")
    put("03-mao-tu-truong-side.png", (1430, 100, 2000, 700), "3 · Mào · nhìn ngang")
    put("05-set-ninja-body-front-chuan.png", (2030, 100, 2360, 700), "4 · Set Ninja")
    put("06-phi-cong-body-front-chuan.png", (790, 730, 1400, 1240), "5 · Set Phi công (chuẩn tỉ lệ B)")
    put("fit-body_hold-guide.png", (1430, 730, 2360, 1240), "6 · Ma-nơ-canh cầm + khung")
    bg.save(D / "00-to-tham-chieu.png")


if __name__ == "__main__":
    copy_refs()
    build_board()
    print("ok:", (D / "00-to-tham-chieu.png").relative_to(R))
