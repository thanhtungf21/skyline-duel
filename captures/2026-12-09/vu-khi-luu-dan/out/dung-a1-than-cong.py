from pathlib import Path
from runpy import run_path

ROOT_OUT = Path(__file__).resolve().parent
prior = run_path(str(ROOT_OUT/"dung-a1.py"))
globals().update({k:v for k,v in prior.items() if not k.startswith("__")})
DEST = ROOT_OUT/"a1-than-cong"


def projectile_art():
    bomb = Image.new("RGBA", (160, 172))
    d = ImageDraw.Draw(bomb)
    d.rounded_rectangle((59,16,102,67),9,fill="#d6943e",outline=DARK,width=8)
    d.line((68,27,92,27),fill="#ffdf85",width=7)
    d.ellipse((8,40,152,165),fill="#00494e",outline=DARK,width=9)
    d.ellipse((19,47,141,147),fill="#008578")
    d.arc((35,57,103,109),190,285,fill="#7ce0cb",width=10)
    d.arc((13,46,147,165),52,130,fill="#0a655e",width=7)

    torpedo = Image.new("RGBA",(308,131))
    d = ImageDraw.Draw(torpedo)
    d.polygon([(19,8),(92,30),(129,69),(81,118),(19,123),(31,67)],fill=DARK)
    d.polygon([(31,20),(85,39),(112,70),(76,111),(32,112),(42,67)],fill="#e0aa52")
    d.rounded_rectangle((12,45,69,85),12,fill="#175b60",outline=DARK,width=8)
    d.rounded_rectangle((48,23,302,106),41,fill=DARK)
    d.rounded_rectangle((56,31,293,98),34,fill="#0d8177")
    d.rounded_rectangle((199,33,288,96),32,fill="#9edec8")
    d.polygon([(57,70),(290,70),(281,86),(265,96),(81,96),(66,88)],fill="#08645e")
    d.rectangle((191,32,206,96),fill=DARK)
    d.rectangle((195,33,202,95),fill="#e6a94d")
    d.rounded_rectangle((100,44,172,56),6,fill="#60cebb")
    return crop_alpha(bomb),crop_alpha(torpedo)


def rotated_icon(sprite):
    return crop_alpha(sprite.rotate(45,Image.Resampling.BICUBIC,expand=True))


def item_tile(im,sprite,x,y,size):
    sprite = resize(sprite,min(round(size*.82), round(size*.82*sprite.width/sprite.height)))
    box(im,(x,y,x+size-1,y+size-1),"#263e47")
    put(im,sprite,(x+(size-1)/2,y+(size-1)/2),centered=True)


def scene_shot(scene, feet, body_sprite, payload, special, size=1):
    pose_preview(scene,feet,size,"kick",body_sprite)
    stock = local(feet,(-2.6,.8),size)
    muzzle = weapon_point(stock,MOUTH,size,45)
    circle(scene,muzzle,max(2,round(2.6*size)),GOLD)
    along = (muzzle[0]+15*size,muzzle[1]-15*size)
    line(scene,[muzzle,along],MINT if special else GOLD,max(1,round(size)))
    put(scene,payload,along,(23 if special else 14)*size,45 if special else 0,True)


def main():
    DEST.mkdir(exist_ok=True)
    bomb,torpedo = projectile_art()
    styles = [("A · Nòng loe",launcher,"Miệng nòng lớn, thân thuôn."),
              ("B · Thân bầu",round_launcher(),"Thân bè, miệng nòng tròn gọn.")]
    sheet=page("Icon thần công trong Túi", "Nghiêng 45°, miệng nòng hướng lên góc phải. Mỗi mẫu dùng chung silhouette với thần công trong trận.",695)
    icon_options=[("Hiện tại",grenade,"Icon Lựu Đạn trong Túi.")]+[(name,rotated_icon(sprite),desc) for name,sprite,desc in styles]
    for i,(title,sprite,desc) in enumerate(icon_options):
        x=32+i*467
        box(sheet,(x,160,x+440,638))
        label(sheet,(x+20,177),title,26,bold=True)
        label(sheet,(x+21,218),desc,17,MUTED)
        item_tile(sheet,sprite,x+22,266,255)
        for z,y in [(48,278),(32,364),(19,440)]:
            item_tile(sheet,sprite,x+306,y,z)
            label(sheet,(x+363,y+z/2),f"{z} px",16,MUTED,anchor="lm")
        label(sheet,(x+22,544),"255 px",17,MUTED)
        if i:
            item_tile(sheet,rotated_icon(cannon),x+306,567,48)
            label(sheet,(x+22,584),"So với Pháo đỏ • 48 px",17,INK)
    sheet.convert("RGB").save(DEST/"grenade-icon-tui.png",optimize=True)

    im=page("Thần công bắn bom và ngư lôi", "Hai phát dùng cùng thân súng. Tay gần nắm báng, tay xa đỡ dưới nòng, hai tay đi cùng súng khi giật.",1184)
    for i,(name,sprite,desc) in enumerate(styles):
        x=32+i*736
        box(im,(x,161,x+640,726))
        label(im,(x+19,176),name,26,bold=True)
        label(im,(x+22,218),desc,17,MUTED)
        put(im,sprite,(x+19,261),205)
        ruler(im,x+19,394,205,"1,73H")
        pose_preview(im,(x+426,401),2.75,"hold",sprite)
        label(im,(x+436,421),"Hai tay khi giữ lực",16,MUTED)
        line(im,[(x+20,461),(x+620,461)],"#35505b")
        for j,(name2,payload,special,width) in enumerate([("Thường · Bom",bomb,False,47),("Pow · Ngư lôi",torpedo,True,86)]):
            xx=x+j*317
            label(im,(xx+16,481),name2,21,MINT if special else INK,True)
            put(im,payload,(xx+258,550),width,centered=True)
            label(im,(xx+258,579),"Mẫu đạn",15,MUTED,anchor="mt")
            scene_shot(im,(xx+82,685),sprite,payload,special,2.15)
            label(im,(xx+16,694),"Cùng động tác bắn",17,MUTED)
        scene=map_art.copy()
        for j,(payload,special) in enumerate([(bomb,False),(torpedo,True)]):
            scene_shot(scene,(140+143*j,549),sprite,payload,special)
        view=scene.crop((0,153,960,693)).resize((640,360),RESAMPLE)
        put(im,view,(x,755))
        label(im,(x+14,767),"640 × 360 • Thường bên trái, Pow bên phải",16,stroke=2)
    label(im,(34,1141),"Khung thu nhỏ dùng sân Bến Mây và ma-nơ-canh Phi công B.",18,MUTED)
    im.convert("RGB").save(DEST/"grenade-than-cong.png",optimize=True)


if __name__=="__main__":
    main()
