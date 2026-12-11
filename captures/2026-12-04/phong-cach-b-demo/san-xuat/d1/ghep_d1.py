"""Gate A board for D1: D1 body aligned to B2, approved head/hair/hat/glasses layers, vs in-game."""
from PIL import Image, ImageDraw, ImageFont
from pathlib import Path
import sys
NAME = sys.argv[1] if len(sys.argv) > 1 else 'D1'
R = Path(__file__).resolve().parents[2]  # phong-cach-b-demo
ROOT = R.parents[2]
CH = R / 'chuan'
body = Image.open(R / f'san-xuat/d1/{NAME}-can.png').convert('RGBA')          # 1705x2150, B2 canvas
atlas = Image.open(ROOT / 'art/equipment/profile/atlas-chinh-dien.png').convert('RGBA')
W, H = body.size

def layer(name):
    im = Image.open(CH / name).convert('RGBA'); c = Image.new('RGBA', (W, H)); c.paste(im, (0, 0)); return c

def glasses():
    src = atlas.crop((832, 134, 832 + 257, 134 + 107)); s = 0.079 * 893 / 24.8
    g = src.resize((round(src.width * s), round(src.height * s)), Image.LANCZOS)
    c = Image.new('RGBA', (W, H)); c.paste(g, (round(852 - (960 - 832) * s), round(895 - (188 - 134) * s)), g); return c

def build(hat, gl):
    out = body.copy(); out.alpha_composite(layer('head_front.png'))
    if hat:
        out.alpha_composite(layer('hair_front-under-hat.png'))
        if gl: out.alpha_composite(glasses())
        out.alpha_composite(layer('hat_front.png'))
    else:
        out.alpha_composite(layer('hair_front.png'))
        if gl: out.alpha_composite(glasses())
    return out

variants = [('Mũ', True, False), ('Không mũ', False, False), ('Kính tròn', True, True), ('Không mũ · kính', False, True)]
SKY = (158, 208, 238, 255)
cap = Image.open(R / 'godot/sd11-phi-cong-b-960.png').convert('RGBA')
game = [cap.crop((560, 435, 640, 530)), cap.crop((690, 435, 770, 530)), cap.crop((820, 435, 900, 530))]
try:
    font = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 18)
except OSError:
    font = ImageFont.load_default()

board = Image.new('RGBA', (1500, 1040), SKY); d = ImageDraw.Draw(board)
# Row 1: large, with the approved frame
ref = Image.open(R / 'san-xuat/ref-khung-than-chinh-dien.png').convert('RGBA')
frame = ref.copy(); b0 = build(False, False); frame.alpha_composite(Image.blend(Image.new('RGBA', (W, H)), b0, 0.75))
fr = ImageDraw.Draw(frame); fr.rectangle((537, 1105, 1167, 1826), outline=(220, 40, 40, 255), width=6)
fr.line((453, 1829, 1251, 1829), fill=(40, 40, 40, 255), width=6)
t = frame.crop((300, 300, 1405, 1950)); t = t.resize((330, round(330 * t.height / t.width)), Image.LANCZOS)
board.alpha_composite(t, (20, 40)); d.text((20, 10), 'D1 trên khung đỏ đã duyệt', font=font, fill=(20, 30, 60))
x = 380
for name, hat, gl in variants[:3]:
    im = build(hat, gl).crop((300, 250, 1405, 1960)); im = im.resize((330, round(330 * im.height / im.width)), Image.LANCZOS)
    board.alpha_composite(im, (x, 40)); d.text((x, 10), 'D1 · ' + name, font=font, fill=(20, 30, 60)); x += 370
# Row 2: portrait size vs game, nearest x3 for inspection
d.text((20, 560), 'Cỡ chân dung (cao như trong game, phóng ×3): trái = đang chạy, phải = D1', font=font, fill=(20, 30, 60))
gh = game[0].getchannel('A').getbbox()
x = 20
for i, (name, hat, gl) in enumerate(variants[:3]):
    g = game[i]; sb = g.getbbox()
    gb = Image.new('RGBA', g.size, SKY); gb.alpha_composite(g)
    board.alpha_composite(gb.resize((g.width * 3, g.height * 3), Image.NEAREST), (x, 600))
    im = build(hat, gl); bb = im.getchannel('A').point(lambda v: 255 if v > 128 else 0).getbbox(); im = im.crop(bb)
    target_h = 80  # in-game front portrait height at 960x540
    sm = im.resize((round(im.width * target_h / im.height), target_h), Image.LANCZOS)
    pad = Image.new('RGBA', g.size, SKY); pad.alpha_composite(sm, ((g.width - sm.width) // 2, g.height - sm.height - 8))
    board.alpha_composite(pad.resize((g.width * 3, g.height * 3), Image.NEAREST), (x + 250, 600))
    d.text((x, 900), name, font=font, fill=(20, 30, 60)); x += 500
board.convert('RGB').save(R / f'san-xuat/d1/bang-duyet-{NAME}.png')
print('ok')
