"""Xuất đúng bốn lớp của concept đã duyệt. Chạy từ bất cứ thư mục nào."""
from pathlib import Path
import ast
import json
import types

from PIL import Image, ImageChops, ImageFilter

OUT = Path(__file__).resolve().parent
APPROVED = OUT.parent.parent / "v3-ba-moc/dung.py"
NAMES = ("nimbus_lam", "nimbus_la", "nimbus_do_vanh", "nimbus_do_an")


def source():
    """Chỉ gọi các hàm dựng lớp. Khối tạo tờ concept vẫn giữ nguyên ở tệp nguồn."""
    tree = ast.parse(APPROVED.read_text(), filename=str(APPROVED))
    for index, node in enumerate(tree.body):
        if isinstance(node, ast.Assign) and any(
                isinstance(name, ast.Name) and name.id == "reach" for name in node.targets):
            tree.body = tree.body[:index]
            break
    else:
        raise RuntimeError("Thiếu điểm bắt đầu của khối dựng tờ concept")
    module = types.ModuleType("nimbus_approved")
    module.__file__ = str(APPROVED)
    exec(compile(tree, str(APPROVED), "exec"), module.__dict__)
    return module


def texture(approved, side, row, key):
    tier = 1 + (row > 0) + (row > 2)
    color = approved.PA[row][1]
    light = approved.LIGHT.get(approved.STYLE[row])
    if light:
        color, shade, strength, gain = light
    else:
        gain = 1.35
    im, exposure = approved.layer_img(key, color, side, tier)
    if exposure != 1:
        im = im.point(lambda v: min(255, round(v * exposure)))
    rgba = approved.to_rgba(im, gain)
    square = Image.new("RGBA", (side, side))
    if light:
        # Concept uses a 3-pixel MaxFilter around the target-size layer, approximately
        # 200 px on screen. Scale that radius so mipmapping preserves the same dark rim.
        radius = max(1, round(im.width / 200))
        a = rgba.getchannel("A").filter(ImageFilter.MaxFilter(radius * 2 + 1))
        a = a.filter(ImageFilter.GaussianBlur(max(im.width * .004, im.width * .0025)))
        a = a.point(lambda v: min(255, round(v * strength * 1.6)))
        shadow = Image.new("RGBA", im.size, shade)
        shadow.putalpha(a)
        rgba = Image.alpha_composite(shadow, rgba)
    square.alpha_composite(rgba, ((side-im.width)//2, (side-im.height)//2))
    return square


def bounds(im):
    a = im.getchannel("A")
    return a.point(lambda v: 255 if v > 25 else 0).getbbox()


def main():
    approved = source()
    rows_and_keys = ((0, (0, 0)), (1, (1, 0)), (3, (2, 0)), (3, (2, 1)))
    dest = OUT / "texture"
    dest.mkdir(exist_ok=True)
    data = {}
    for side in (512, 256):
        images = [texture(approved, side, row, key) for row, key in rows_and_keys]
        layer_info = []
        for name, image in zip(NAMES, images):
            suffix = "" if side == 512 else "_256"
            image.save(dest / f"{name}{suffix}.png", optimize=True)
            x0, y0, x1, y1 = bounds(image)
            layer_info.append({
                "name": name, "bounds_alpha25": [x0,y0,x1,y1],
                "width_ratio": (x1-x0)/side, "height_ratio": (y1-y0)/side,
            })
        whole = [images[0], images[1], Image.alpha_composite(images[2], images[3])]
        data[str(side)] = {"layers": layer_info,
                           "tier_visible_ratio": [(bounds(im)[3]-bounds(im)[1])/side for im in whole]}
    (dest/"ti-le.json").write_text(json.dumps(data, indent=2))
    print(json.dumps(data, indent=2))


if __name__ == "__main__":
    main()
