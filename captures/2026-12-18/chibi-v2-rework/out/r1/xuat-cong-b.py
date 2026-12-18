"""Export the approved jacket and the local neck cleanup for Godot previews."""
import importlib.util
import json
import runpy
from io import BytesIO
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw

HERE = Path(__file__).resolve().parent
PROJECT = HERE.parents[4]
OUT = HERE / "shirt_pilot/ingame"
ART = runpy.run_path(str(HERE / "ve-ao.py"))
BOARD = runpy.run_path(str(HERE / "dung-to.py"))
SOURCE = PROJECT / "captures/2026-12-17/chibi-v2/out/nv1/cong-b/xuat-nv1.py"
spec = importlib.util.spec_from_file_location("nv1_export", SOURCE)
exporter = importlib.util.module_from_spec(spec)
spec.loader.exec_module(exporter)
exporter.DEST = OUT
EXTEND, DOWN = exporter.EXTEND, exporter.DOWN
SIZE = ART["SIZE"]
LEGACY_TAB = ART["path"]("M 553 716 H 647 V 774 H 553 Z", "#d9a381")


def draw_jacket(sex, extension=0):
    costume = ART["costume"](sex)
    # Keep the fresh neck pixels inside the jaw and lapels. The top alone
    # extends upward, while the base and the approved fur do not move.
    tab = ART["path"](
        f"M 569 {726-extension} Q 600 {706-extension} 631 {726-extension} "
        "L 636 743 Q 600 758 564 743 Z", "#d9a381"
    )
    assert costume.count(LEGACY_TAB) == 1
    svg = f'<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="1800">{costume.replace(LEGACY_TAB, tab)}</svg>'
    loader = ART["GdkPixbuf"].PixbufLoader.new_with_type("svg")
    loader.write(svg.encode())
    loader.close()
    success, data = loader.get_pixbuf().save_to_bufferv("png", [], [])
    assert success
    return Image.open(BytesIO(data)).convert("RGBA")


def game_head(frame):
    canvas = Image.new("RGBA", SIZE)
    source = PROJECT / "art/equipment/nv1"
    origins = json.loads((source / "layers.json").read_text())
    key = frame + "_head"
    canvas.alpha_composite(Image.open(source / f"{key}.png").convert("RGBA"), tuple(origins[key]))
    return canvas


def icon(shirt, name):
    tile = Image.new("RGBA", (192, 192))
    art = shirt.crop((420, 716, 780, 1132))
    art.thumbnail((176, 176), Image.Resampling.LANCZOS)
    tile.alpha_composite(art, ((192 - art.width) // 2, (192 - art.height) // 2))
    tile.save(OUT / f"icon-{name}.png")


def neck_sheet(rows):
    swatches = ("Ghép cổng A", "Lớp đã duyệt", "Lớp xuất hướng A", "Ghép với đầu game")
    board = BOARD["sheet"](1535, 540, "Mép cổ Áo Phi công", "Crop x510–690, y700–780 · vạch y717, y728 và y735 · phóng 2×")
    for i, (sex, images) in enumerate(rows):
        y = 143 + 191 * i
        for j, art in enumerate(images):
            x = 38 + 375 * j
            BOARD["label"](board, (x, y - 29), f'{sex} · {swatches[j]}', 17, bold=True)
            tile = Image.new("RGBA", (360, 160), "#635049")
            crop = art.crop((510, 700, 690, 780)).resize(tile.size, Image.Resampling.NEAREST)
            tile.alpha_composite(crop)
            for row in (717, 728, 735):
                tick = (row - 700) * 2
                ImageDraw.Draw(tile).line((0, tick, 13, tick), fill="#f1b971", width=2)
            board.alpha_composite(tile, (x, y))
    board.save(OUT / "so-mep-co.png")


def main():
    rows = []
    for sex, frame in (("nam", "male"), ("nu", "female")):
        old_path = HERE / f"shirt_pilot/concept/mat-na-nguon-{sex}.png"
        old = Image.open(old_path).convert("RGBA") if old_path.exists() else ART["render"](sex)
        shirt = draw_jacket(sex, EXTEND)
        head = game_head(frame)
        joined = BOARD["stack"](shirt, head)
        assert ImageChops.difference(old, shirt).crop((0, 756, 1200, 1800)).getbbox(alpha_only=False) is None
        assert joined.getpixel((600, 728))[3] == 255
        assert all(shirt.getpixel((x, 717))[3] == 0 for x in (554, 646))
        for y in range(728, 736):
            for x in (*range(547, 554), *range(647, 654)):
                r, g, b, a = shirt.getpixel((x, y))
                assert not (a and r >= 190 and g < 0.83 * r and b < 0.80 * r), (sex, x, y)
        origin = shirt.getchannel("A").getbbox()
        solid = BOARD["alpha"](shirt)
        print(sex, "alpha box", origin, "solid", solid.getbbox())
        exporter.export(f"ao-{sex}", shirt)
        shirt.save(OUT / f"kiem-khung-{sex}.png")
        before = BOARD["wear"](sex, old)
        rows.append((BOARD["SEX"][sex][0], (before, old, shirt, joined)))
    for destination in ("tui", "cua-hang"):
        icon(draw_jacket("nam", EXTEND), destination)
    neck_sheet(rows)
    (OUT / "layers.json").write_text(json.dumps(exporter.layers, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
