"""Ghép bảng duyệt demo phong cách B từ ảnh Codex trong out/.

Chạy từ gốc repo:  python3 captures/2026-12-04/phong-cach-b-demo/ghep_bang_duyet.py
Thêm --thu để chạy thử bằng ảnh cũ ở chỗ ảnh mới (kiểm bố cục trước khi có ảnh).
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).parent
REF, OUT, BOARD = HERE / "ref", HERE / "out", HERE / "bang"
HUD = Path("captures/2026-12-04/sd07-damage-hat-nhan-xuyen-giap-doi-gio")
ICONS = Path("art/items/illustrated")
NAVY = (22, 34, 58, 255)
TRY = "--thu" in sys.argv

# (ảnh mới, ảnh cũ để so cạnh)
PAIRS = [
    ("01-dung-chinh-dien", "cu-ao-chinh-dien"),
    ("02-quy-ngang", "cu-quy"),
    ("03-bo-a-ngang", "cu-bo-a"),
    ("04-nam-ban-ngang", "cu-nam-ban"),
    ("05-cannon", "cu-cannon"),
    ("06-mu-phi-cong", "cu-mu-phi-cong"),
    ("07-toc-nau", "cu-toc-nau"),
]
# Nằm bắn trong trận ở 960×540: rộng khoảng 64 px, đặt trên cầu vồng chỗ trống.
INGAME_W_960 = 64
INGAME_FOOT_960 = (560, 279)  # tâm dưới của sprite


def font(size):
    for p in ("/usr/share/fonts/truetype/noto/NotoSans-Bold.ttf",
              "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"):
        if Path(p).exists():
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()


def load(name, old=False):
    path = (REF if old else OUT) / f"{name}.png"
    if not old and TRY:
        path = REF / f"{dict(PAIRS).get(name, 'cu-nam-ban')}.png"
    if not path.exists():
        return None
    im = Image.open(path).convert("RGBA")
    box = im.getchannel("A").point(lambda a: 255 if a > 16 else 0).getbbox()
    return im.crop(box) if box else im


def fit_h(im, h):
    return im.resize((max(1, round(im.width * h / im.height)), h), Image.LANCZOS)


def fit_w(im, w):
    return im.resize((w, max(1, round(im.height * w / im.width))), Image.LANCZOS)


def label(canvas, xy, text, size=22):
    ImageDraw.Draw(canvas).text(xy, text, font=font(size), fill=(240, 240, 240, 255))


def board_compare():
    """Bảng 1: cũ (trên) và mới (dưới), cùng chiều cao từng cặp."""
    H, PAD = 260, 30
    cols = []
    for new, old in PAIRS:
        a, b = load(old, old=True), load(new)
        if a is None or b is None:
            continue
        a, b = fit_h(a, H), fit_h(b, H)
        cols.append((new, a, b, max(a.width, b.width)))
    if not cols:
        return print("Bảng so sánh: chưa có ảnh nào trong out/")
    W = sum(c[3] for c in cols) + PAD * (len(cols) + 1)
    c = Image.new("RGBA", (W, H * 2 + PAD * 4 + 40), NAVY)
    label(c, (PAD, 8), "Trên: hiện tại   ·   Dưới: phong cách B")
    x = PAD
    for name, a, b, w in cols:
        c.alpha_composite(a, (x + (w - a.width) // 2, 50))
        c.alpha_composite(b, (x + (w - b.width) // 2, 50 + H + PAD))
        label(c, (x, H * 2 + PAD * 2 + 50), name[:2], 18)
        x += w + PAD
    c.save(BOARD / "1-cu-va-moi.png")


def board_ingame():
    """Bảng 2: nằm bắn mới đặt lên render trận 960 và 640, kèm ảnh phóng 3x."""
    sprite = load("04-nam-ban-ngang")
    if sprite is None:
        return print("Bảng trong trận: thiếu 04-nam-ban-ngang.png")
    for w in (960, 640):
        bg = Image.open(HUD / f"game-hud-{w}.png").convert("RGBA")
        k = w / 960
        s = fit_w(sprite, round(INGAME_W_960 * k))
        fx, fy = INGAME_FOOT_960
        bg.alpha_composite(s, (round(fx * k) - s.width // 2, round(fy * k) - s.height))
        bg.save(BOARD / f"2-trong-tran-{w}.png")
        # Ảnh phóng vùng có cả nhân vật cũ và mới, phóng nearest để thấy đúng điểm ảnh.
        zone = bg.crop((round(520 * k), round(200 * k), round(800 * k), round(330 * k)))
        zone.resize((zone.width * 3, zone.height * 3), Image.NEAREST).save(
            BOARD / f"2-trong-tran-{w}-phong-to.png")


def board_icons():
    """Bảng 3: đứng chính diện mới cạnh icon SD-07 để xem có cùng một bộ."""
    hero = load("01-dung-chinh-dien")
    if hero is None:
        return print("Bảng icon: thiếu 01-dung-chinh-dien.png")
    hero = fit_h(hero, 300)
    icons = [fit_h(Image.open(ICONS / f"{n}.png").convert("RGBA"), 150)
             for n in ("freeze", "stealth", "teleport", "heal", "rage", "triple")]
    PAD = 30
    W = hero.width + PAD * 3 + 3 * (150 + PAD)
    c = Image.new("RGBA", (W, 300 + PAD * 2), NAVY)
    c.alpha_composite(hero, (PAD, PAD))
    for i, ic in enumerate(icons):
        c.alpha_composite(ic, (hero.width + PAD * 2 + (i % 3) * (150 + PAD), PAD + (i // 3) * 150))
    c.save(BOARD / "3-canh-icon-sd07.png")


if __name__ == "__main__":
    BOARD.mkdir(exist_ok=True)
    board_compare()
    board_ingame()
    board_icons()
    print("Xong:", sorted(p.name for p in BOARD.glob("*.png")))
