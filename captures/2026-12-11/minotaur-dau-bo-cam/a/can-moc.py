"""Chuẩn hóa vùng alpha concept và chuyển mốc nắm sang tọa độ ảnh dùng chụp."""
import json
from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
# Mốc đo trên ảnh ImageGen nguyên khổ, từ góc trên trái. Cạnh dài tính theo đơn vị trận.
VARIANTS = [(1, (620, 1011), 24), (2, (621, 891), 22), (3, (625, 999), 24)]


def main():
    specs = []
    for index, anchor, length in VARIANTS:
        source_name = "nguon-p3-gon.png" if index == 3 else f"nguon-p{index}.png"
        source = Image.open(HERE / source_name).convert("RGBA")
        alpha = source.getchannel("A")
        left, top, right, bottom = alpha.point(lambda value: 255 if value >= 16 else 0).getbbox()
        sprite = source.crop((left, top, right, bottom))
        grip = [anchor[0] - left, anchor[1] - top]
        assert sprite.getpixel(tuple(grip))[3] >= 245, (index, grip)
        file = f"p{index}.png"
        sprite.save(HERE / file)
        specs.append({"file": file, "size": list(sprite.size), "grip": grip,
                      "length": length, "scale": length / max(sprite.size)})
    (HERE / "moc.json").write_text(json.dumps(specs, indent=2) + "\n")


if __name__ == "__main__":
    main()
