"""Ghép GIF Phi Tiêu từ khung của gif.gd. Chạy: python3 -I preview/ghep-gif.py (trong out/b)."""
import json
import os
import sys

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GIF = os.path.join(HERE, "gif")
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"


def label(frame: Image.Image, text: str) -> Image.Image:
    frame = frame.convert("RGB")
    size = 13 if frame.width < 600 else 18
    font = ImageFont.truetype(FONT, size)
    draw = ImageDraw.Draw(frame, "RGBA")
    box = draw.textbbox((0, 0), text, font=font)
    draw.rectangle((0, 0, box[2] + 16, box[3] + 10), fill=(16, 26, 38, 190))
    draw.text((8, 4), text, font=font, fill=(255, 244, 218))
    return frame


def main() -> None:
    clips = json.load(open(os.path.join(GIF, "clip.json")))
    only = sys.argv[1:]
    for name, clip in clips.items():
        if only and name not in only:
            continue
        frames = [label(Image.open(os.path.join(GIF, "khung", "%s-%03d.png" % (name, i))), clip["tieu_de"])
                  for i in range(clip["khung"])]
        frames = [f.quantize(192, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE) for f in frames]
        durations = [clip["ms"]] * len(frames)
        durations[-1] = 700
        path = os.path.join(GIF, "phi-tieu-%s.gif" % name)
        frames[0].save(path, save_all=True, append_images=frames[1:], duration=durations, loop=0, optimize=True)
        print("%-22s %3d khung  %4.1f MB" % (name, len(frames), os.path.getsize(path) / 1e6))


main()
