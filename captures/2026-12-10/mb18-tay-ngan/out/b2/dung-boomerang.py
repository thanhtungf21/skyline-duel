"""Dựng hai Boomerang cho MB-18 vòng 2b, từ khung ném P2 và ảnh A1."""
import json
import runpy
import shutil
from itertools import product
from math import cos, radians, sin
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFont, ImageOps

BASE = Path(__file__).resolve().parent
OUT = BASE / "boomerang"
B2 = runpy.run_path(str(BASE / "dung-nhap.py"))
P2, A = B2["P2"], B2["A"]
MEASURE = runpy.run_path(str(BASE / "do-ingame.py"))
LAUNCH = (31, -17)
# Dịch vật ném trong lòng bàn tay. Tâm nắm P2 của thân vẫn giữ nguyên.
FIT_IN_PALM = {"boomerang": (-2.5, 1.5), "boomerang-pow": (-1.5, 4.5)}


def place(image, canvas_size, grip, point, scale, angle, nearest=False):
    filtering = Image.Resampling.NEAREST if nearest else Image.Resampling.BILINEAR
    return A.affine(image, canvas_size, grip, point, scale, -radians(angle), resample=filtering)


def read(frame):
    with Image.open(OUT / frame["file"]) as image:
        return image.convert("RGBA")


def round_hand(body, costume):
    original = read(body)
    old_palm_file = body["palm"]["file"]
    with Image.open(BASE / old_palm_file) as mask:
        old_hand = mask.getchannel("A")
    original.putalpha(ImageChops.subtract(original.getchannel("A"), old_hand))
    original.save(OUT / body["file"])

    hand = Image.new("RGBA", original.size)
    x, y = body["fist_in_texture"]
    outline, fill = ("#575757", "#a6a6a6") if costume == "mannequin" else ("#162b40", "#f6b697")
    ImageDraw.Draw(hand).ellipse((x-81, y-77, x+81, y+77), fill=fill, outline=outline, width=13)
    file = f"sprite/{costume}-throw-hand.png"
    hand.save(OUT / file)

    frame = {"file": file, "rect": body["rect"]}
    body["hand"] = frame
    body["palm"] = frame
    del body["fingers"]
    left, top, right, bottom = hand.getbbox()
    body["palm_rect_in_texture"] = [left, top, right-left, bottom-top]


def make_data():
    (OUT / "sprite").mkdir(parents=True, exist_ok=True)
    data = json.loads((BASE / "than-cam.json").read_text())
    data["preview"] = "boomerang"
    data.pop("prone_zone")
    data["bodies"] = {name: {"throw": poses["throw"]} for name, poses in data["bodies"].items()}
    layers = [data["head_zone"]]
    for poses in data["bodies"].values():
        body = poses["throw"]
        if "head" in body:
            layers.append(body["head"])
        layers.append(body)
    for frame in layers:
        shutil.copyfile(BASE / frame["file"], OUT / frame["file"])
    for costume, poses in data["bodies"].items():
        round_hand(poses["throw"], costume)

    fist = data["bodies"]["pilot"]["throw"]["fist_from_feet"]
    assert all(body["throw"]["fist_from_feet"] == fist for body in data["bodies"].values())
    data["weapons"] = {}
    for variant, key in (("boom", "boomerang"), ("boom_pow", "boomerang-pow")):
        image, grip, scale, _ = P2["sprite"](variant)
        angle = P2["POSE"][variant]
        file = f"sprite/weapon-{key}.png"
        image.save(OUT / file)
        turn = -radians(angle)
        dx, dy = FIT_IN_PALM[key]
        grip = (grip[0] - (dx*cos(turn)+dy*sin(turn))/scale,
                grip[1] - (-dx*sin(turn)+dy*cos(turn))/scale)
        corners = []
        for x, y in product((0, image.width), (0, image.height)):
            dx, dy = (x-grip[0])*scale, (y-grip[1])*scale
            corners.append((fist[0]+dx*cos(turn)-dy*sin(turn), fist[1]+dx*sin(turn)+dy*cos(turn)))
        x, y = map(min, zip(*corners))
        right, bottom = map(max, zip(*corners))
        data["weapons"][key] = {
            "name": P2["LABEL"][variant], "file": file, "gun": False, "angle": angle,
            "grip": grip, "scale": scale, "fist": fist, "muzzle": LAUNCH,
            "bounds": (x, y, right-x, bottom-y), "fit_in_palm": FIT_IN_PALM[key],
        }
    (OUT / "than-cam.json").write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n")
    return data


def draft_checks(data):
    overlap_rows, path_rows = [], []
    for zoom in (2/3, 1, 4):
        grid = round(960 * zoom)
        size = (round(120 * zoom), round(84 * zoom))
        center = (60 * zoom, 72 * zoom)

        def frame_alpha(frame, nearest=False):
            image = read(frame).getchannel("A")
            x, y, w, h = frame["rect"]
            scale = w / image.width * zoom
            assert abs(h / image.height * zoom - scale) < .0001
            return place(image, size, (0, 0), A.move(center, (x, y), zoom), scale, 0, nearest)

        head = frame_alpha(data["head_zone"], nearest=True)
        for key, weapon in data["weapons"].items():
            held = place(read(weapon).getchannel("A"), size, weapon["grip"],
                         A.move(center, weapon["fist"], zoom), weapon["scale"]*zoom, weapon["angle"])
            for facing in (1, -1):
                mirror = ImageOps.mirror if facing == -1 else lambda image: image
                for costume, poses in data["bodies"].items():
                    palm = frame_alpha(poses["throw"]["palm"])
                    info = {"weapon": key, "costume": costume, "facing": facing, "grid": grid}
                    overlap_rows.append(info | {
                        "head_overlap_px": MEASURE["intersection"](
                                B2["mask_image"](mirror(head)), B2["mask_image"](mirror(held))),
                        "palm_overlap_px": MEASURE["intersection"](
                            B2["mask_image"](mirror(palm)), B2["mask_image"](mirror(held))),
                    })
                for angle, power in B2["POWERS"].items():
                    points = [(center[0]+x*facing*zoom, center[1]+y*zoom)
                              for x, y in B2["flight"](LAUNCH, angle, power)]
                    contacts, _, ground, _ = MEASURE["path_contacts"](
                        points, B2["mask_image"](mirror(held)), center[1])
                    path_rows.append({"weapon": key, "facing": facing, "grid": grid, "angle": angle,
                                      "power": power, "weapon_px": contacts, "ground_steps": ground})
    MEASURE["save_csv"](OUT, "chong-alpha-nhap.csv", overlap_rows)
    MEASURE["save_csv"](OUT, "duong-bay-nhap.csv", path_rows)
    failed = [r for r in overlap_rows if r["head_overlap_px"] or not r["palm_overlap_px"]]
    failed += [r for r in path_rows if r["weapon_px"] or r["ground_steps"]]
    print(f"{len(overlap_rows)} ca alpha, {len(path_rows)} ca đường bay, {len(failed)} ca cần xem")
    for row in failed:
        print(row)
    return int(bool(failed))


def contact_sheet(data):
    font_path = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
    font = ImageFont.truetype(font_path, 16)
    sheet = Image.new("RGB", (748, 634), "#172935")
    draw = ImageDraw.Draw(sheet)
    draw.text((16, 13), "MB-18 P2 · Tiếp xúc tay và đầu cánh · Chi tiết ×4", font=font, fill="#ffeac3")
    columns = [18, 196, 374, 552]
    for index, name in enumerate(("Thường →", "Thường ←", "Pow v1 →", "Pow v1 ←")):
        draw.text((columns[index]+8, 48), name, font=font, fill="#ffeac3")
    zoom = 4
    canvas_size = (480, 336)
    feet = (240, 288)
    for y, text in ((518, "Cỡ trận 960 × 540"), (574, "Cỡ trận 640 × 360")):
        draw.text((20, y), text, font=font, fill="#ffeac3")
    for row, (costume, poses) in enumerate(data["bodies"].items()):
        y = 79 + 143*row
        names = {"mannequin": "Ma-nơ-canh", "pilot": "Phi công", "ninja": "Nhẫn Giả Gió"}
        draw.text((20, y), names[costume], font=font, fill="#fff4da")
        body = poses["throw"]

        def lay(frame):
            x, y, w, _ = frame["rect"]
            source = read(frame)
            return place(source, canvas_size, (0, 0), A.move(feet, (x, y), zoom),
                         w/source.width*zoom, 0)

        for col, (weapon, facing) in enumerate(product(data["weapons"].values(), (1, -1))):
            layer = lay(body)
            layer.alpha_composite(place(read(weapon), canvas_size, weapon["grip"],
                                        A.move(feet, weapon["fist"], zoom),
                                        weapon["scale"]*zoom, weapon["angle"]))
            layer.alpha_composite(lay(body["hand"]))
            x0 = int(feet[0]+5*zoom)
            y0 = int(feet[1]-26*zoom)
            crop = layer.crop((x0, y0, x0+168, y0+110))
            if facing < 0:
                crop = ImageOps.mirror(crop)
            tile = Image.new("RGBA", crop.size, "#294351")
            tile.alpha_composite(crop)
            sheet.paste(tile.convert("RGB"), (columns[col], y+23))
            for panel_y, scale in ((542, 1.0), (598, 2/3)):
                small_size = tuple(round(value * scale / zoom) for value in tile.size)
                small = tile.resize(small_size, Image.Resampling.LANCZOS)
                sheet.paste(small.convert("RGB"), (columns[col]+8+48*row, panel_y))
    sheet.save(OUT / "doi-chieu-tay-boomerang.png", optimize=True)


if __name__ == "__main__":
    data = make_data()
    contact_sheet(data)
    raise SystemExit(draft_checks(data))
