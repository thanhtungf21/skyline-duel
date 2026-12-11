from math import hypot
from pathlib import Path
from runpy import run_path

from PIL import ImageChops, ImageOps

BASE = Path(__file__).resolve().parent
globals().update({k: v for k, v in run_path(str(BASE/"dung-concept.py")).items() if not k.startswith("__")})
A1 = BASE/"a1"
SHOULDER = (3.49, -5.75)
FAR_SHOULDER = (8.49, -6.75)
SEGMENTS = [
    ((1100, 280, 1440, 500), (1190, 390), (1390, 415)),
    ((1645, 330, 2015, 495), (1690, 400), (1950, 415)),
]


def fit_limb(dest, source, anchor, end, start, target, width, scale, far=False):
    sprite = body.crop(tuple(round((p-((137, 177)[i%2]))/2) for i,p in enumerate(source)))
    if far:
        sprite = ImageChops.multiply(sprite, Image.new("RGBA", sprite.size, (217, 217, 217, 255)))
    ax, ay = [(v-source[i])/2 for i,v in enumerate(anchor)]
    dx, dy = [(v-anchor[i])/2 for i,v in enumerate(end)]
    rest = atan2(dy, dx)
    reach = (target[0]-start[0], target[1]-start[1])
    direction = atan2(reach[1], reach[0])
    long = max(hypot(*reach), .8*scale)/hypot(dx, dy)
    wide = width*scale*2
    c, s = cos(rest), sin(rest)
    u, v = cos(direction), sin(direction)
    a, b = c*u/long+s*v/wide, c*v/long-s*u/wide
    d, e = s*u/long-c*v/wide, s*v/long+c*u/wide
    layer = sprite.transform(dest.size, Image.Transform.AFFINE,
        (a,b,ax-a*start[0]-b*start[1],d,e,ay-d*start[0]-e*start[1]), Image.Resampling.BICUBIC)
    dest.alpha_composite(layer)


def fitted_arm(dest, feet, scale, palm, far=False):
    sh = FAR_SHOULDER if far else SHOULDER
    dx, dy = palm[0]-sh[0], palm[1]-sh[1]
    length = max(hypot(dx, dy), .01)
    bx, by = -dy/length, dx/length
    if by < 0:
        bx, by = -bx, -by
    bend = 1.5 if far else 2.8
    elbow = (sh[0]+.48*dx+bend*bx, sh[1]+.48*dy+bend*by)
    points = [local(feet, p, scale) for p in (sh, elbow, palm)]
    for i,(source, a,b) in enumerate(SEGMENTS):
        fit_limb(dest, source, a, b, points[i], points[i+1], 14.58/317*(.92 if far else 1), scale, far)


def round_launcher():
    im = Image.new("RGBA", launcher.size)
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((10,109,230,243),35, fill="#055f61",outline=DARK,width=15)
    d.rounded_rectangle((73,208,218,270),20, fill="#a96131",outline=DARK,width=12)
    d.rounded_rectangle((264,214,317,319),13, fill="#c7843c",outline=DARK,width=12)
    d.rounded_rectangle((144,35,476,268),100, fill="#00867e",outline=DARK,width=16)
    d.polygon([(164,171),(218,203),(384,210),(456,172),(453,220),(410,253),(233,258),(187,231)],fill="#005b61")
    d.rounded_rectangle((217,60,372,87),13,fill="#5dccb8")
    d.rounded_rectangle((171,111,202,181),12, fill="#dfa33a",outline=DARK,width=7)
    d.rounded_rectangle((199,110,436,192),31, fill="#087471",outline=DARK,width=10)
    d.ellipse((401,57,573,229),fill=DARK)
    d.ellipse((417,72,559,216),fill="#edb447")
    d.ellipse((432,87,545,201),fill="#ffe397")
    d.ellipse((443,101,537,187),fill="#17323e",outline=DARK,width=10)
    d.arc((451,109,529,177),35,146,fill="#0a8d7d",width=9)
    return im


def icon(kind):
    im = Image.new("RGBA", (256,256))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((93,40,172,111),15,fill="#f0b747",outline=DARK,width=10)
    if kind == "A":
        outer = [(46,106),(66,82),(103,74),(158,79),(189,100),(207,145),(198,188),(174,219),
                 (135,232),(88,228),(56,208),(37,174),(34,139)]
        inner = [(55,112),(73,92),(105,85),(154,91),(179,108),(195,147),(188,182),(166,210),
                 (133,221),(90,218),(65,200),(48,172),(45,140)]
        curves = [[(45,131),(95,139),(150,140),(195,132)],[(45,170),(92,183),(154,184),(188,175)],
                  [(100,87),(87,120),(85,170),(103,217)],[(152,94),(163,132),(159,184),(145,219)]]
    else:
        outer = [(51,96),(82,76),(169,76),(204,95),(224,135),(216,185),(188,218),(145,231),
                 (89,227),(49,206),(31,170),(34,127)]
        inner = [(60,104),(83,88),(168,88),(195,103),(212,137),(205,180),(182,208),(143,219),
                 (92,216),(58,197),(43,168),(45,130)]
        curves = [[(43,139),(91,153),(160,155),(210,139)],[(43,178),(86,191),(161,192),(206,178)],
                  [(89,90),(80,139),(82,186),(105,216)],[(164,90),(174,138),(175,184),(153,214)]]
    d.polygon(outer, fill=DARK)
    d.polygon(inner, fill="#008d80")
    d.polygon([(51,157),(87,166),(133,171),(171,162),(199,147),(188,199),(163,217),(107,219),
               (76,210),(54,190)], fill="#006263")
    for path in curves:
        d.line(path,fill=DARK,width=7,joint="curve")
    d.rounded_rectangle((58,109,86,122),7,fill="#71dbc3")
    d.line([(99,62),(146,46),(177,56),(193,87),(208,125)],fill=DARK,width=22,joint="curve")
    d.line([(100,60),(146,46),(177,56),(193,87),(208,125)],fill="#e27a33",width=10,joint="curve")
    d.ellipse((145,50,194,101),fill=DARK)
    d.ellipse((152,57,187,94),fill="#ffce63")
    d.ellipse((159,63,180,87),fill="#344251")
    return crop_alpha(im)


def pose_preview(dest, feet, s, pose, weapon=launcher, angle=45, *, show_far_arm=True):
    t = local(feet, (4,-14.58), s)
    h = local(t, (-.48,2.82), s)
    hs = H/732*s
    carry = pose == "back"
    if carry:
        mannequin(dest, feet, s, "back")
        return {}
    put(dest, torso, local(t, ((140-681)*14.58/317,(180-203)*14.58/317),s),660*14.58/317*s)
    if pose in {"hold","kick"}:
        adjusted = (-2.6, .8) if pose == "kick" else (0,0)
        get = lambda p: weapon_point(adjusted,p,1,angle)
        near, far = get(GRIP), get((BRACE[0], BRACE[1]+5))
        if show_far_arm:
            fitted_arm(dest, feet, s, far, True)
        middle = get((LAUNCHER_W/2,weapon.height*LAUNCHER_W/weapon.width/2))
        put(dest, weapon, local(feet,middle,s), LAUNCHER_W*s,angle,True)
    else:
        far = (20,-2.5)
        near = LAUNCH if pose == "aim" else (33.83,-19.83)
        fitted_arm(dest, feet, s, far, True)
        if pose == "aim":
            put(dest, grenade, local(feet, (30.9,-19.2), s), 12*s, 20, True)
        else:
            flight(dest, local(feet,(44,-29),s), 11*s, angle=45, reduced=True)
    fitted_arm(dest, feet, s, near)
    put(dest, head, (h[0]-700*hs,h[1]-1060*hs),1479*hs)
    return {"near":local(feet,near,s),"far":local(feet,far,s)}


def icon_row():
    im=page("Icon Lựu Đạn", "So icon hiện tại với hai hình mới. Cả hai vẫn nhận diện bằng thân xanh, cần cam và khoen vàng.", 735)
    for i, (title, image, desc) in enumerate([("Hiện tại", grenade,"Thân chia nhiều ô nhỏ."),
            ("A · Quả bầu",icon("A"),"Viền tròn, mảng thân lớn, khoen rõ."),
            ("B · Thân hộp",icon("B"),"Vai rộng và cạnh vát cho dáng chắc.")]):
        x=32+i*467
        box(im,(x,160,x+440,663))
        label(im,(x+22,177),title,25,bold=True)
        label(im,(x+22,215),desc,18,MUTED)
        tile(im,image,x+24,276,230)
        for j, size in enumerate([48,32,19]):
            y=279+j*76
            tile(im,image,x+281,y,size)
            label(im,(x+339,y+size/2),f"{size} px",17,MUTED,anchor="lm")
        label(im,(x+24,524),"230 px",18,MUTED)
    im.convert("RGB").save(A1/"grenade-icon.png",optimize=True)


def poses():
    im=page("Dáng Pow và cách đặt tay", "A và B dùng thân Phi công B, cùng điểm tay nắm và tay đỡ. Thần công dài 1,73H.", 1045)
    for i,(title,weapon,desc) in enumerate([("A · Nòng loe",launcher,"Ống gọn, miệng loe rõ ở cỡ nhỏ."),
                                          ("B · Bầu tròn",round_launcher(),"Thân bầu bè, nòng nổi ở mặt trước.")]):
        x=32+i*736
        box(im,(x,161,x+640,624))
        label(im,(x+18,178),title,26,bold=True)
        label(im,(x+18,215),desc,18,MUTED)
        put(im,weapon,(x+26,267),207)
        put(im,rocket,(x+304,300),84,centered=True)
        label(im,(x+253,338),"Tên lửa đi cùng",17,MUTED)
        ruler(im,x+26,407,207,"1,73H")
        pose_preview(im,(x+475,482),3.5,"hold",weapon)
        put(im,grenade,(x+41,515),40)
        label(im,(x+98,530),"Lựu Đạn hiện tại",16,MUTED)
        pose_preview(im,(x+454,587),1.45,"aim")
        label(im,(x+520,552),"Phát thường",16,MUTED)
        tile(im,cannon,x+27,567,48,45)
        tile(im,weapon,x+86,567,48)
        label(im,(x+149,579),"Pháo / Pow · 48 px",16,MUTED)
        scene=map_art.copy()
        pose_preview(scene,(153,549),1,"hold",weapon)
        pose_preview(scene,(255,549),1,"aim")
        view=scene.crop((0,153,960,693)).resize((640,360),RESAMPLE)
        put(im,view,(x,651))
        label(im,(x+13,662),"640 × 360 · Pow cạnh phát thường",16,stroke=2)
    im.convert("RGB").save(A1/"grenade-dang.png",optimize=True)


def hands():
    im=page("Tay khi ngắm và nhả", "Tay gần ở lớp trước. Tay xa chống sàn khi ném và đỡ dưới nòng khi Pow.", 880)
    cols=[("Thường · giữ", "aim"),("Thường · nhả","release"),("Pow · giữ","hold"),("Pow · giật","kick")]
    for i,(title,pose) in enumerate(cols):
        x=32+i*350
        for j,direction in enumerate(["Quay phải","Quay trái"]):
            y=161+j*338
            box(im,(x,y,x+326,y+315))
            label(im,(x+15,y+14),title,22,bold=True)
            label(im,(x+15,y+46),direction,17,MUTED)
            panel=Image.new("RGBA",(304,240), PANEL)
            coords=pose_preview(panel,(114,180),3.1,pose)
            if j:
                panel=ImageOps.mirror(panel)
                coords={k:(303-p[0],p[1]) for k,p in coords.items()}
            put(im,panel,(x+11,y+70))
            for name, color in [("near",GOLD),("far",MINT)]:
                point=local((x+11,y+70),coords[name],1)
                goal=(x+(100 if name=="near" else 210),y+(271 if name=="near" else 246))
                point_label(im,point,goal,"Tay gần" if name=="near" else "Tay xa",color)
    label(im,(34,837),"Mốc bàn tay bám khớp vai–khuỷu–lòng bàn tay của rig Phi công B.",20,MUTED)
    im.convert("RGB").save(A1/"grenade-tay.png",optimize=True)


if __name__ == "__main__":
    A1.mkdir(exist_ok=True)
    icon_row()
    poses()
    hands()
