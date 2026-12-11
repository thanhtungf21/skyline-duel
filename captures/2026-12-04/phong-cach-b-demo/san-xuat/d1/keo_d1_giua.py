"""Temporary D1.3: D1.2 aligned with the trousers stretched (crotch → boot cuffs) so the soles reach
y 1793 (chin→sole 0.70 H). Fists and boots keep their shape; only the trouser band is resized."""
import sys
from PIL import Image
L, R = int(sys.argv[1]), int(sys.argv[2])
src = Image.open('d1/D1-lan-2-can.png').convert('RGBA'); W, H = src.size
A, B, ADD, FIST_END = 1500, 1550, 79, 1550
out = Image.new('RGBA', (W, H))
out.alpha_composite(src.crop((0, 0, W, A)), (0, 0))
out.alpha_composite(src.crop((0, A, L, FIST_END)), (0, A))
out.alpha_composite(src.crop((R, A, W, FIST_END)), (R, A))
out.alpha_composite(src.crop((L, A, R, B)).resize((R - L, B - A + ADD), Image.LANCZOS), (L, A))
out.alpha_composite(src.crop((L, B, R, H - ADD)), (L, B + ADD))
out.alpha_composite(src.crop((0, FIST_END, L, H - ADD)), (0, FIST_END + ADD))
out.alpha_composite(src.crop((R, FIST_END, W, H - ADD)), (R, FIST_END + ADD))
out.save('d1/D1-giua-tam-can.png'); out.save('nhap/D1-giua-tam.png')
