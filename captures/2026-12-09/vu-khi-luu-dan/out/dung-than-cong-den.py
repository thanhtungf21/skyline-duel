from pathlib import Path
from runpy import run_path

HERE = Path(__file__).resolve().parent
globals().update({k: v for k,v in run_path(str(HERE/"dung-a1-than-cong.py")).items() if not k.startswith("__")})
OUTPUT = HERE/"a1-than-cong-den"
EDGE, SHADE, IRON, STEEL, LIGHT = "#12141a", "#24262d", "#3e424a", "#81868e", "#c4c8cb"


def curve(start, *segments):
    points = [start]
    for a,b,c in segments:
        x,y = points[-1]
        for j in range(1,17):
            t = j/16
            u = 1-t
            points.append((u**3*x+3*u*u*t*a[0]+3*u*t*t*b[0]+t**3*c[0],
                           u**3*y+3*u*u*t*a[1]+3*u*t*t*b[1]+t**3*c[1]))
    return points


def cannon_iron():
    im = Image.new("RGBA",(580,334))
    d = ImageDraw.Draw(im)
    # A short, round cast-iron body with an oversized lip. Compact grips replace the carriage.
    d.rounded_rectangle((77,112,127,202),17,fill=SHADE,outline=EDGE,width=11)
    d.rounded_rectangle((93,220,221,276),17,fill=IRON,outline=EDGE,width=11)
    d.rounded_rectangle((249,207,304,321),15,fill=IRON,outline=EDGE,width=11)
    d.rounded_rectangle((260,259,273,303),6,fill=STEEL)
    body=curve((138,87),((215,86),(313,65),(461,38)),((490,33),(506,58),(517,84)),
               ((544,135),(537,181),(511,228)),((505,248),(479,263),(454,260)),
               ((360,252),(247,242),(145,229)),((104,224),(80,200),(78,164)),
               ((77,127),(101,95),(138,87)))
    d.polygon(body,fill=IRON)
    shadow=curve((86,164),((160,184),(218,188),(274,189)),((372,190),(459,177),(520,158)),
                 ((531,181),(523,216),(509,231)),((483,274),(451,257),(413,255)),
                 ((319,246),(226,242),(142,229)),((109,226),(86,194),(86,164)))
    d.polygon(shadow,fill=SHADE)
    d.line(body+[body[0]],fill=EDGE,width=15,joint="curve")
    gleam=curve((131,109),((201,94),(296,93),(386,69)))
    d.line(gleam,fill=STEEL,width=12,joint="curve")
    d.ellipse((125,103,137,115),fill=STEEL)
    d.rounded_rectangle((143,135,200,162),12,fill=SHADE,outline=EDGE,width=5)
    for point in [(151,144),(184,144)]:
        x,y=point
        d.ellipse((x,y,x+9,y+9),fill=STEEL)
    d.ellipse((430,14,575,273),fill=EDGE)
    d.ellipse((440,26,566,261),fill=STEEL)
    d.ellipse((452,39,557,247),fill=LIGHT)
    d.ellipse((459,52,553,234),fill="#282c36")
    d.ellipse((469,59,551,230),fill=EDGE)
    d.arc((470,65,541,220),26,150,fill=STEEL,width=8)
    d.arc((442,27,562,259),197,285,fill="#d6d9db",width=8)
    return im


def as_iron(im):
    from PIL import ImageOps
    alpha=im.getchannel("A")
    grey=ImageOps.grayscale(im.convert("RGB"))
    tinted=ImageOps.colorize(grey,"#14161c","#b0b4ba",mid="#555b65").convert("RGBA")
    tinted.putalpha(alpha)
    return tinted


def slot(im,sprite,x,y,size):
    d=ImageDraw.Draw(im)
    r=max(3,round(size*.07))
    d.rounded_rectangle((x,y,x+size-1,y+size-1),r,fill="#eee2c9",outline="#9b7552",
                        width=max(1,round(size*.017)))
    width=round(size*.83*min(1,sprite.width/sprite.height))
    put(im,sprite,(x+(size-1)/2,y+(size-1)/2),width,centered=True)


def shot(im,feet,s,weapon,payload,pow_shot=False):
    pose_preview(im,feet,s,"kick",weapon,show_far_arm=False)
    muzzle=weapon_point(local(feet,(-2.6,.8),s),MOUTH,s,45)
    f=local(muzzle,(12,-12),s)
    line(im,[muzzle,f],"#ffad51",max(1,round(s)))
    circle(im,muzzle,max(2,round(2*s)),"#ffcc79")
    p=local(muzzle,(17,-17),s)
    put(im,payload,p,(24 if pow_shot else 15)*s,45 if pow_shot else 0,True)


def main():
    OUTPUT.mkdir(exist_ok=True)
    cannon_dark=cannon_iron()
    bomb,torpedo=(as_iron(p) for p in projectile_art())
    icon_dark=rotated_icon(cannon_dark)
    im=page("Thần công đen xám", "Concept A1 · Thân gang bo tròn, nòng ngắn và vành thép sáng.",1090)
    box(im,(32,159,638,611))
    label(im,(54,178),"Icon trang bị trong Túi",26,bold=True)
    label(im,(54,218),"Nghiêng 45° · miệng nòng lên góc phải",18,MUTED)
    slot(im,icon_dark,55,264,284)
    for size,y in [(48,274),(32,352),(19,416)]:
        slot(im,icon_dark,369,y,size)
        label(im,(438,y+size/2),f"{size} px",17,MUTED,anchor="lm")
    slot(im,grenade,369,494,48)
    label(im,(438,517),"Icon hiện tại • 48 px",16,MUTED,anchor="lm")
    slot(im,rotated_icon(cannon),369,551,48)
    label(im,(438,574),"Pháo đỏ • 48 px",16,MUTED,anchor="lm")
    label(im,(57,567),"284 px",16,MUTED)
    box(im,(660,159,1408,611))
    label(im,(685,178),"Cùng dáng súng trong trận",26,bold=True)
    label(im,(685,218),"Góc ngang · chỉ hiện tay gần nắm báng",18,MUTED)
    put(im,cannon_dark,(687,283),308)
    fg=(1162,449)
    coords=pose_preview(im,fg,3.5,"hold",cannon_dark,show_far_arm=False)
    point_label(im,coords["near"],(1226,463),"Nắm báng",GOLD)
    ruler(im,689,472,306,"1,73H")
    for i,(caption,col) in enumerate([("Đen than",EDGE),("Xám gang",IRON),("Xám thép",STEEL)]):
        x=687+i*164
        ImageDraw.Draw(im).rounded_rectangle((x,549,x+30,579),4,fill=col,outline="#a6a7a3")
        label(im,(x+42,552),caption,16,MUTED)
    for i,(title,ammo,mode) in enumerate([("Bắn thường · Bom tròn",bomb,False),("Pow · Ngư lôi",torpedo,True)]):
        x=32+i*736
        box(im,(x,637,x+640,1038))
        label(im,(x+20,656),title,25,bold=True)
        panel=map_art.crop((0,353,600,615))
        shot(panel,(175,196),2.0,cannon_dark,ammo,mode)
        put(im,panel,(x+20,712))
        card=(x+439,775,x+603,914)
        box(im,card,"#22323d")
        put(im,ammo,(x+520,844),119 if mode else 67,centered=True)
        label(im,(x+520,924),"Hình đạn",15,MUTED,anchor="mt",stroke=2)
    label(im,(34,1054),"Bến Mây · Ma-nơ-canh Phi công B · Concept chờ duyệt",17,MUTED)
    im.convert("RGB").save(OUTPUT/"grenade-than-cong-den.png",optimize=True)
    scene=map_art.copy()
    shot(scene,(119,549),1,cannon_dark,bomb)
    shot(scene,(284,549),1,cannon_dark,torpedo,True)
    small=scene.crop((0,153,960,693)).resize((640,360),RESAMPLE)
    label(small,(20,16),"640 × 360 · Bắn thường / Pow",17,stroke=2)
    label(small,(57,287),"Bom",12,bold=True,stroke=2)
    label(small,(168,287),"Ngư lôi",12,bold=True,stroke=2)
    small.convert("RGB").save(OUTPUT/"grenade-than-cong-den-640.png",optimize=True)


if __name__=="__main__":
    main()
