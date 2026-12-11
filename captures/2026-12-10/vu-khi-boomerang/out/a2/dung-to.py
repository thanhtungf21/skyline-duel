"""Dựng bốn tờ concept SD-11 A2 bằng Pillow. Chạy python3 dung-to.py."""
import runpy
from math import cos, radians, sin
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw

OUT = Path(__file__).resolve().parent
A1 = runpy.run_path(str(OUT.parent / "a1/dung-to.py"))
P2_ROOT = OUT.parents[2] / "mb18-tay-ngan/out"
P2 = runpy.run_path(str(P2_ROOT / "a-p2/dung-p2.py"))
RIG = P2["a"]
FIST = P2["fist"]("boom")
BG, CARD, INK, MUTED, GOLD = (A1[key] for key in ("BG", "CARD", "INK", "MUTED", "GOLD"))
LABEL, BOX, PASTE = (A1[key] for key in ("label", "box", "paste"))
H = A1["H"]
SIZE = {"boom": .74 * H, "boom_pow": .79 * H}
ART = {key: P2["sprite"](key)[0] for key in SIZE}
LAUNCH = (31, -17)
CRATER, BLAST = 24, 82
VFX = OUT / "nguon-no-a2.png"


def page(width, height, title, subtitle):
    sheet = Image.new("RGBA", (width, height), BG)
    LABEL(sheet, (24, 17), title, 29, bold=True)
    LABEL(sheet, (25, 58), subtitle, 15, MUTED)
    return sheet


def save(sheet, name):
    sheet.convert("RGB").save(OUT / f"boomerang-{name}.png", optimize=True)


def centered(sheet, point, text, size=15, color=INK, bold=False):
    LABEL(sheet, point, text, size, color, bold, anchor="ma")


def scaled(size, scale):
    return tuple(round(value * scale) for value in size)


def arrow(draw, start, finish, color=GOLD, width=2):
    draw.line((start, finish), fill=color, width=width)
    dx, dy = (a - b for a, b in zip(finish, start))
    length = (dx*dx + dy*dy) ** .5
    dx, dy = dx/length, dy/length
    draw.polygon([finish, (finish[0]-8*dx+4*dy, finish[1]-8*dy-4*dx),
                  (finish[0]-8*dx-4*dy, finish[1]-8*dy+4*dx)], fill=color)


def vfx_frames():
    raw = Image.open(VFX).convert("RGBA")
    raw.putalpha(Image.frombytes("L", raw.size, bytes(
        0 if g > 1.17 * max(r, b) + 14 else a for r, g, b, a in raw.getdata()
    )))
    frames = []
    for row in range(2):
        for col in range(4):
            cell = raw.crop((col * raw.width // 4, row * raw.height // 2,
                             (col + 1) * raw.width // 4, (row + 1) * raw.height // 2))
            if cell.getbbox() is None:
                raise ValueError(f"Thiếu hiệu ứng hàng {row + 1}, cột {col + 1}")
            frames.append(cell.crop(cell.getbbox()))
    return frames


def projectile(key, scale, phase):
    return A1["fit"](ART[key], SIZE[key] * scale).rotate(
        -phase, expand=True, resample=Image.Resampling.BICUBIC)


def shot(scene, center, scale, phase, key="boom", buff=False):
    sprite = projectile(key, scale, phase)
    if buff or key == "boom_pow":
        draw = ImageDraw.Draw(scene)
        radius = SIZE[key] * scale * .67
        x, y = center
        ring = (x-radius, y-radius, x+radius, y+radius)
        draw.ellipse(ring, outline="#ffd86e" if buff else "#f894d7", width=max(1, round(scale)))
        if key == "boom_pow":
            draw.arc((x-radius-3*scale, y-radius-3*scale, x+radius+3*scale, y+radius+3*scale),
                     200, 290, fill="#fff1bf", width=max(1, round(scale)))
        else:
            draw.ellipse((x-2*scale, y-radius-2*scale, x+2*scale, y-radius+2*scale), fill="#fff1bf")
    PASTE(scene, sprite, center)
    return sprite


def bounds(sprite):
    x0, y0, x1, y1 = sprite.getchannel("A").point(lambda a: 255 if a >= 128 else 0).getbbox()
    return x1-x0, y1-y0


def arc(draw, start, end, rise, color, width=2):
    x0, y0 = start
    x1, y1 = end
    points = [(x0 + (x1-x0)*t, y0 + (y1-y0)*t - 4*rise*t*(1-t))
              for t in (i / 32 for i in range(33))]
    draw.line(points, fill=color, width=width)


def bullets():
    sheet = page(1000, 775, "Boomerang · Đạn và xoay",
                 "Quay phải ↻  •  quay trái ↺  •  Thường ≈ 2 vòng/s  •  Pow ≈ 4 vòng/s")
    titles = ("Thường", "+ST", "+1", "+2", "×3", "Pow")
    notes = ("1 viên", "Vòng vàng đứng yên", "2 phát cách 1 s", "3 phát cách 1 s",
             "3 nhánh cùng lúc", "Quầng đứng yên")
    for i, title in enumerate(titles):
        cx = 102 + 159*i
        BOX(sheet, (cx-75, 94), (150, 246))
        centered(sheet, (cx, 105), title, 20, GOLD if i == 5 else INK, True)
        draw = ImageDraw.Draw(sheet)
        if i == 4:
            for y, phase in zip((154, 207, 260), (22, 54, 84)):
                arc(draw, (cx-65, 252), (cx+32, y), 14, "#e19695")
                shot(sheet, (cx+35, y), 1.25, phase)
        elif i in (2, 3):
            # Repeated views indicate time, with the same projectile in each view.
            for j in range(i):
                x = cx + (j-(i-1)/2)*43
                arc(draw, (x-17, 226), (x, 204), 5, "#e19695", 1)
                shot(sheet, (x, 204), 1.15, 12)
                centered(sheet, (x, 237), f"{j} s", 12, MUTED)
            arrow(draw, (cx-47, 267), (cx+47, 267))
        else:
            arc(draw, (cx-59, 244), (cx+18, 204), 20, "#e19695", 3)
            shot(sheet, (cx+18, 204), 2.25, 22, "boom_pow" if i == 5 else "boom", i == 1)
            draw.arc((cx-25, 161, cx+61, 247), 197, 302, fill=GOLD, width=2)
            arrow(draw, (cx+35, 164), (cx+46, 171), width=2)
        centered(sheet, (cx, 307), notes[i], 12, MUTED)

    sky = P2["skyport"](False).resize((640, 360), Image.Resampling.LANCZOS)
    LABEL(sky, (15, 13), "640 × 360 · đầu đạn ở cỡ thật", 18, bold=True, stroke=2)
    measured = {}
    for key in SIZE:
        measured[key] = [bounds(projectile(key, 2/3, phase)) for phase in range(360)]
    mins = {key: min(min(pair) for pair in values) for key, values in measured.items()}
    LABEL(sky, (15, 40), f"Cạnh ngắn nhất qua 360 góc · Thường {mins['boom']} px  •  Pow {mins['boom_pow']} px",
          12, stroke=2)
    draw = ImageDraw.Draw(sky)
    for cx, index in zip((59, 183, 312, 440, 568), (0, 1, 2, 3, 5)):
        centered(sky, (cx, 67), titles[index], 15, GOLD, True)
        rounds = index if index in (2, 3) else 1
        for j in range(rounds):
            x = round(cx + (j-(rounds-1)/2)*28)
            arc(draw, (x-13, 129), (x, 108), 7, "#e8a3ac", 1)
            shot(sky, (x, 108), 2/3, 22, "boom_pow" if index == 5 else "boom", index == 1)
            if rounds > 1:
                centered(sky, (x, 133), f"{j} s", 11)
    LABEL(sky, (15, 167), "×3 · cùng điểm phóng, tách ba nhánh", 16, bold=True, stroke=2)
    layers = Image.new("RGBA", sky.size)
    endpoints = ((483, 190), (501, 219), (520, 249))
    last_bottom = 0
    for index, end in enumerate(endpoints):
        arc(draw, (176, 260), end, 65-index*12, ("#ffd19b", "#f2a6bc", "#e89a8a")[index])
        sprite = shot(layers, end, 2/3, 24 + 18*index)
        y = round(end[1] - sprite.height/2)
        _, top, _, bottom = sprite.getbbox()
        assert y + top > last_bottom
        last_bottom = y + bottom
    sky.alpha_composite(layers)
    for end, title in zip(endpoints, ("+6°", "Giữa", "−6°")):
        LABEL(sky, (end[0]+20, end[1]-9), title, 12, stroke=2)
    LABEL(sky, (15, 303), "Đạn xoay quanh tâm. Vệt chỉ hướng bay trên cung.", 14)
    LABEL(sky, (15, 325), "+1 và +2 minh họa theo mốc phóng từng phát.", 12, MUTED)
    PASTE(sheet, sky, (24, 364), (0, 0))
    BOX(sheet, (685, 364), (291, 360))
    LABEL(sheet, (703, 382), "Hình bóng ở cỡ trận", 17, bold=True)
    for index, (key, title) in enumerate(zip(SIZE, ("Thường · chữ Y", "Pow v1 · bốn thùy"))):
        y = 429 + 127*index
        LABEL(sheet, (703, y), title, 15, GOLD)
        for col, phase in enumerate((0, 30, 60)):
            small = projectile(key, 2/3, phase)
            crop = small.crop(small.getbbox())
            big = crop.resize(scaled(crop.size, 3), Image.Resampling.NEAREST)
            PASTE(sheet, big, (734+84*col, y+53))
        LABEL(sheet, (703, y+95), "Ô chi tiết ×3 · 0°, 30°, 60°", 12, MUTED)
    LABEL(sheet, (24, 742), "Cạnh đo trên thân đạn ở alpha ≥ 128. Chiều xoay được đề xuất theo hướng nhìn.", 14, MUTED)
    assert min(mins.values()) >= 8, mins
    print("640 × 360, cạnh ngắn nhất qua 360 góc:", mins)
    save(sheet, "dan")


def character(scene, feet, zoom, key=None, assemble=False, back=False, facing=1):
    if back:
        image, grip, scale, _ = P2["sprite"]("boom")
        target = (feet[0] - 13*zoom, feet[1] - 16*zoom)
        scene.alpha_composite(RIG.on_canvas(image, scene.size, grip, target, scale*zoom, radians(12)))
    if not assemble:
        actor = P2["render_actor"](key or "boom", zoom, facing=facing, armed=key is not None)
        origin_x, origin_y = RIG.point((0, 0), zoom)
        if facing == -1:
            origin_x = actor.width - origin_x
        PASTE(scene, actor, (feet[0]-origin_x, feet[1]-origin_y), (0, 0))
        return

    # Reuse the same elbow, wrist, grip and layer order as the P2 concept.
    arm = P2["T1"]
    torso, upper_sprite, fore_sprite = RIG.pilot_hold()
    upper, fore = RIG.arm_layers(arm, RIG.joints(arm, RIG.MANNEQUIN_SHOULDER, FIST),
                                zoom, upper_sprite, fore_sprite)
    origin = RIG.point((0, 0), zoom)
    actor = RIG.on_canvas(torso, RIG.layer_size(zoom), RIG.HOLD_FEET, origin, RIG.CANVAS_K*zoom)
    actor.alpha_composite(upper)
    pow_art, grip, scale, _ = P2["sprite"]("boom_pow")
    hand = RIG.point(FIST, zoom)
    turn = -radians(P2["POSE"]["boom_pow"])
    midx, midy = (d / 2 for d in pow_art.size)
    radius = min(pow_art.size) * .15
    hub = Image.new("L", pow_art.size)
    ImageDraw.Draw(hub).ellipse((midx-radius, midy-radius, midx+radius, midy+radius), fill=255)

    def place_piece(mask, target):
        piece = pow_art.copy()
        piece.putalpha(ImageChops.multiply(piece.getchannel("A"), mask))
        actor.alpha_composite(RIG.on_canvas(piece, actor.size, grip, target, scale*zoom, turn))

    place_piece(hub, hand)
    for side_x, side_y in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
        mask = Image.new("L", pow_art.size)
        ImageDraw.Draw(mask).rectangle((0 if side_x < 0 else midx,
                                        0 if side_y < 0 else midy,
                                        midx-1 if side_x < 0 else pow_art.width-1,
                                        midy-1 if side_y < 0 else pow_art.height-1), fill=255)
        mask = ImageChops.subtract(mask, hub)
        gap = 0 if (side_x, side_y) == (-1, 1) else 2.5 * zoom
        dx = gap * (side_x*cos(turn) - side_y*sin(turn))
        dy = gap * (side_x*sin(turn) + side_y*cos(turn))
        place_piece(mask, (hand[0]+dx, hand[1]+dy))
    actor.alpha_composite(fore)
    anchor, scale, images = P2["pilot_head"]()
    target = RIG.point(anchor, zoom)
    for sprite in images:
        actor.alpha_composite(RIG.on_canvas(sprite, actor.size, (0, 0), target, scale*zoom))
    PASTE(scene, actor, (feet[0]-origin[0], feet[1]-origin[1]), (0, 0))


def impact(scene, center, scale, rim=False):
    draw = ImageDraw.Draw(scene)
    x, y = center
    r = CRATER * scale
    draw.pieslice((x-r, y-r, x+r, y+r), 0, 180, fill="#111f2b")
    if rim:
        draw.arc((x-r, y-r, x+r, y+r), 0, 180, fill="#ffca83", width=2)


def fx(scene, center, frames, group, phase, scale):
    length = ((40, 49, 42, 34), (53, 77, 66, 54))[group][phase]
    sprite = A1["fit"](frames[group*4+phase], length * scale)
    PASTE(scene, sprite, center)


def explosions(frames):
    sheet = page(1040, 655, "Boomerang · Nổ và hố",
                 "Hai nhịp pháo hoa trên sàn Bến Mây. Chung bán kính hố và bán kính sát thương.")
    names = ("Chớp", "Mảnh văng", "Bụi", "Khói tan")
    for row, group in enumerate(("Thường", "Pow")):
        y = 95+152*row
        BOX(sheet, (23, y), (994, 144))
        LABEL(sheet, (39, y+15), group, 19, GOLD if row else INK, True)
        if row:
            LABEL(sheet, (39, y+49), "Lõi sáng", 13, MUTED)
            LABEL(sheet, (39, y+69), "0,10–0,25 s", 13, GOLD)
        for column, name in enumerate(names):
            cx = 265+203*column
            fx(sheet, (cx, y+68), frames, row, column, 1.12)
            centered(sheet, (cx, y+118), name, 14, MUTED)
    stage = P2["skyport"](True).crop((0, 234, 960, 518))
    PASTE(sheet, stage, (40, 408), (0, 0))
    floor = 408+132
    point = (209, floor)
    impact(sheet, point, 1, rim=True)
    character(sheet, (266, floor), 1)
    draw = ImageDraw.Draw(sheet)
    arrow(draw, (point[0]+1, floor-17), (point[0]+1, floor+17), "#ffcf77")
    for r, color in ((CRATER, "#ffd375"), (BLAST, "#f8a6d4")):
        draw.arc((point[0]-r, point[1]-r, point[0]+r, point[1]+r), 180, 360, fill=color, width=2)
    draw.line((point[0], floor, point[0]+CRATER, floor), fill=GOLD, width=2)
    LABEL(sheet, (311, floor-73), "82 px · bán kính sát thương", 15, "#f8a6d4", stroke=2)
    LABEL(sheet, (311, floor-47), "24 px · bán kính hố", 15, GOLD, stroke=2)
    LABEL(sheet, (311, floor-22), "Nhân vật rơi nếu phần sàn dưới chân bị khoét.", 14, stroke=2)
    LABEL(sheet, (311, floor+63), "Thước ở tỉ lệ 960 × 540. Tâm va chạm nằm trên mặt sàn.", 14, stroke=2)
    save(sheet, "no-ho")


def timeline(frames):
    sheet = page(1080, 508, "Boomerang · Từ rút đến hố",
                 "Pow ghép trên khung ném P2 trước ngực. Hai dạng cùng tâm phóng cố định.")
    names = ("Rút", "Bung cánh ghép", "Nhả", "Bay xoay", "Chạm", "Hố")
    details = (("Thường · 0,74 H", "Cầm 80°"),
               ("0,20–0,30 s", "Pow cầm · 0,632 H", "−27° khi ghép xong"),
               ("Trên: Pow v1 · 0,79 H", "Dưới: Thường · 0,74 H"),
               ("Pow ≈ 4 vòng/s", "Bay cung cầu vồng"),
               ("Lõi trắng-vàng", "0,10–0,25 s"),
               ("Bán kính 24 px", "Chung Thường và Pow"))
    for i, title in enumerate(names):
        cx = 100+176*i
        BOX(sheet, (cx-81, 98), (162, 327))
        centered(sheet, (cx, 114), title, 17, GOLD, True)
        for j, note in enumerate(details[i]):
            centered(sheet, (cx, 335+21*j), note, 12, MUTED)
    draw = ImageDraw.Draw(sheet)
    character(sheet, (70, 309), 2.65, "boom")
    character(sheet, (245, 309), 2.65, "boom_pow", assemble=True)
    # Both projectile previews are at one scale and use the approved airborne sizes.
    for index, key in enumerate(("boom_pow", "boom")):
        character(sheet, (414, 219 + 99*index), 1.65)
        origin = (round(414+LAUNCH[0]*1.65), round(219+99*index+LAUNCH[1]*1.65))
        arrow(draw, origin, (origin[0]+60, origin[1]-12))
        shot(sheet, (origin[0]+34, origin[1]-7), 1.65, 0, key)
        draw.ellipse((origin[0]-2, origin[1]-2, origin[0]+2, origin[1]+2), fill="#c8fff7")
    arc(draw, (555, 284), (696, 270), 75, "#ec96c9", 3)
    shot(sheet, (631, 204), 1.9, 68, "boom_pow")
    for cx in (804, 980):
        draw.rectangle((cx-66, 267, cx+66, 311), fill="#315768")
        draw.line((cx-66, 267, cx+66, 267), fill="#ffca83", width=3)
    fx(sheet, (804, 260), frames, 1, 0, 1.35)
    impact(sheet, (980, 267), 1.2, rim=True)
    LABEL(sheet, (25, 450), "Chấm xanh là điểm phóng (31, −17) từ chân. Đầu đạn đã rời tay một đoạn để thấy rõ hai dạng.", 15, MUTED)
    LABEL(sheet, (25, 475), "Hình bung minh họa các cánh đang ghép quanh nắm tay. Khung thân giữ cố định theo P2.", 15, MUTED)
    save(sheet, "pow")


def weapon_sheet():
    sheet = page(938, 546, "Boomerang · Dáng và điểm đặt P2",
                 "Hai dáng nguồn giữ hướng thẳng trong ô trang bị. Chấm vàng là điểm nắm.")
    for cx, title in zip((172, 469, 766), ("Dáng nguồn", "Tay T1 · hai hướng", "Đeo sau lưng · đề xuất")):
        BOX(sheet, (cx-142, 92), (284, 336))
        centered(sheet, (cx, 109), title, 17, GOLD, True)
    for index, key in enumerate(SIZE):
        shot_art = projectile(key, 3.6, 0)
        PASTE(sheet, shot_art, (172, 191+145*index))
        centered(sheet, (172, 238+145*index), ("B Thường · 0,74 H", "B Pow v1 · 0,79 H")[index], 14)
        zoom = 1.9
        for x0, facing in ((388, 1), (550, -1)):
            feet = (x0, 232+145*index)
            character(sheet, feet, zoom, key, facing=facing)
            draw = ImageDraw.Draw(sheet)
            for (dx, dy), color in ((FIST, GOLD), (LAUNCH, "#87efdb")):
                x, y = x0+facing*dx*zoom, feet[1]+dy*zoom
                draw.ellipse((x-3, y-3, x+3, y+3), outline=color, width=1)
        centered(sheet, (469, 249+145*index), ("Thường · 80°", "Pow · −27°")[index], 14, MUTED)
    character(sheet, (746, 300), 2.8, back=True)
    draw = ImageDraw.Draw(sheet)
    x, y = 746-13*2.8, 300-16*2.8
    draw.ellipse((x-4, y-4, x+4, y+4), fill="#eaa3d4", outline=BG)
    centered(sheet, (766, 335), "Chấm hồng · điểm đeo nháp", 14, MUTED)
    centered(sheet, (766, 361), "Neo đeo minh họa (−13, −16)", 14, MUTED)
    LABEL(sheet, (26, 447), "Chấm xanh · điểm phóng (31, −17)  •  Thường cầm 80°  •  Pow cầm −27°, 0,632 H", 15, MUTED)
    LABEL(sheet, (26, 475), "Theo tờ MB-18 P2 · vai → tâm nắm 0,45 H · cẳng tay gập về ngực · nắm đầu một cánh.", 15, MUTED)
    save(sheet, "vu-khi")


if __name__ == "__main__":
    import sys

    weapon_sheet()
    frames = vfx_frames()
    timeline(frames)
    if "--tay" not in sys.argv[1:]:
        bullets()
        explosions(frames)
