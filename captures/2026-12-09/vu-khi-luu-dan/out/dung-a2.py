from pathlib import Path
from runpy import run_path

PATH = Path(__file__).resolve().parent
globals().update({k:v for k,v in run_path(str(PATH/"dung-than-cong-den.py")).items() if not k.startswith("__")})
A2 = PATH/"a2-than-cong-den"
WEAPON = cannon_iron()
BOMB, TORPEDO = [as_iron(sprite) for sprite in projectile_art()]
SILVER, AMBER = "#c4cbd3", "#ffae56"


def output(im, name):
    im.convert("RGB").save(A2/f"grenade-{name}.png",optimize=True)


def carry(im, feet, scale):
    mount = local(feet,(-13,-13),scale)
    line(im,[local(feet,(-13,-16),scale),local(feet,(5,-7),scale)],"#906e49",max(2,round(3*scale)))
    put(im,WEAPON,mount,35*scale,12,True)
    mannequin(im,feet,scale,"watch")
    return mount


def muzzle(angle, feet=(0,0), scale=1):
    return weapon_point(feet,MOUTH,scale,angle)


def marked_pose(im, feet, angle, scale):
    hands=pose_preview(im,feet,scale,"hold",WEAPON,angle,show_far_arm=False)
    return muzzle(angle,feet,scale), local(feet,LAUNCH,scale), hands


def weapon_sheet():
    im=page("Thần công · tay và điểm phóng", "Cùng thân gang A1 khi đeo, giữ lực và nhả. Mốc tọa độ lấy từ chân nhân vật.",1110)
    box(im,(32,158,591,615))
    label(im,(54,177),"Dáng ngang và đeo lưng",25,bold=True)
    label(im,(54,216),"Khi nghỉ, tay rời súng. Dây đeo giữ súng.",17,MUTED)
    put(im,WEAPON,(55,250),274)
    ruler(im,55,433,274,"1,73H")
    ref=(451,443)
    mount=carry(im,ref,3.25)
    point_label(im,mount,(356,492),"Neo lưng")
    tile(im,grenade,55,527,48)
    label(im,(119,536),"Ô hiện tại",17,MUTED)
    slot(im,rotated_icon(WEAPON),271,527,48)
    label(im,(333,536),"Icon đã duyệt · 45°",17,MUTED)
    box(im,(612,158,1408,615))
    label(im,(635,177),"Tay nắm và hai mốc phóng",25,bold=True)
    for i,angle in enumerate([45,78]):
        x=636+i*386
        feet=(x+125,490)
        mouth,sim,hands=marked_pose(im,feet,angle,4.2)
        label(im,(x+7,229),f"Góc {angle}°",19,bold=True)
        point_label(im,mouth,(x+215,246),"Miệng nòng")
        point_label(im,hands["near"],(x+223,383),"Tay nắm",GOLD)
        point_label(im,sim,(x+223,452),"Điểm phóng luật",GOLD)
        mx,my=muzzle(angle)
        label(im,(x+7,547),f"Miệng ({mx:.1f}; {my:.1f})   •   Phát (31; −17)".replace(".",","),16,MUTED)
    label(im,(32,645),"120 ms đầu • minh họa 45°, lực 50%, gió 0",25,bold=True)
    label(im,(32,684),"Đạn nhìn thấy ra từ nòng, rồi nhập vào quỹ đạo tính từ điểm phóng của luật.",18,MUTED)
    for x in [32,756]:
        box(im,(x,730,x+652,1055))
    base=(107,982)
    p=LAUNCH
    v=(707,-707)
    series=[p]
    for _ in range(3):
        v=(v[0]+(-.2*v[0])*.04, v[1]+(700-.2*v[1])*.04)
        p=(p[0]+v[0]*.04,p[1]+v[1]*.04)
        series.append(p)
    delta=tuple(a-b for a,b in zip(muzzle(45),LAUNCH))
    draws=[tuple(k+d*(1-i/3) for k,d in zip(point,delta)) for i,point in enumerate(series)]
    for pts,k in [(series,GOLD),(draws,MINT)]:
        line(im,[local(base,p,2.2) for p in pts],k,3)
        for point in pts:
            circle(im,local(base,point,2.2),4,k,DARK)
    for n,dt in enumerate(["0","40","80","120 ms"]):
        xx,yy=local(base,draws[n],2.2)
        label(im,(xx+9,yy-18),dt,15,MINT,stroke=2)
    label(im,(437,798),"Đạn nhìn thấy",18,MINT,bold=True)
    label(im,(437,832),"Quỹ đạo luật",18,GOLD,bold=True)
    label(im,(61,1007),"Vị trí minh họa · không có vật chắn",16,MUTED)
    label(im,(781,756),"Nếu va chạm xảy ra sớm",21,bold=True)
    label(im,(781,807),"Kết thúc đoạn nối khi luật báo chạm.",19)
    label(im,(781,848),"Chớp và hố xuất hiện tại điểm va chạm thật.",19)
    label(im,(781,904),"Ở lực thấp, khi đạn có thể trông như bay lùi,",18,MUTED)
    label(im,(781,935),"chỉ dùng chớp nòng và hiển thị đạn theo luật.",18,MUTED)
    label(im,(781,996),"Giảm chuyển động · chớp mềm, đạn theo luật.",17,MUTED)
    output(im,"vu-khi")


def payload(im, pt, w, angle, pow_shot=False, reduced=False, enhanced=False):
    ux,uy=cos(radians(angle)),-sin(radians(angle))
    length=max(5,min(w*(.6 if reduced else 1.25),50))
    line(im,[(pt[0]-length*ux,pt[1]-length*uy),pt],SILVER if reduced else (AMBER if pow_shot else SILVER),max(1,round(w*.045)))
    if enhanced:
        circle(im,pt,w*.57,None,AMBER,max(1,round(w*.041)))
    put(im,TORPEDO if pow_shot else BOMB,pt,w,angle if pow_shot else (0 if reduced else -29),True)


def ammo_sheet():
    im=page("Bom thường và ngư lôi Pow","Bom xoay theo thời gian bay. Ngư lôi hướng mũi theo vận tốc, kể cả khi giảm chuyển động.",1265)
    variants=[
        ("Thường","Một quả bom",[(0,0,30)],False,False,11),
        ("+ST","Viền vàng ấm",[(0,0,30)],False,True,11),
        ("+1","Hai lần nhả · cách 1 s",[(-20,17,30),(16,-11,32)],False,False,10),
        ("+2","Ba lần nhả · cách 1 s",[(-25,23,29),(0,1,32),(26,-21,34)],False,False,8),
        ("×3","Ba hướng · −6° / 0° / +6°",[(0,31,24),(0,0,30),(0,-31,36)],False,False,8),
        ("Pow","Một ngư lôi",[(0,0,30)],True,False,16),
    ]
    for i,(title,desc,points,special,boost,width) in enumerate(variants):
        x=32+i*230
        for j in range(2):
            y=160 if j==0 else 959
            box(im,(x,y,x+218,y+257))
            label(im,(x+13,y+14),title,22,bold=True)
            label(im,(x+13,y+51),desc,14,MUTED)
            for dx,dy,angle in points:
                payload(im,(x+115+dx,y+151+dy),(82 if special else 57) if len(points)==1 else 34,angle,special,bool(j),boost)
            if not j:
                label(im,(x+13,y+219),"Bám hướng bay" if special else "Xoay tròn",16,MUTED)
                if special:
                    arrow(im,(x+112,y+208),(x+164,y+178),MINT)
                else:
                    arc(im,x+111,y+152,71,255,333,MINT)
                    arrow(im,(x+170,y+111),(x+177,y+126))
    for group in range(2):
        pane=map_art.resize((960,540),RESAMPLE).crop((0,84,640,444))
        if group==0:
            entries=variants[:5]
        else:
            entries=[variants[0],variants[-1]]
        for j,(title,_,points,mode,boost,w) in enumerate(entries):
            xx=69+j*123 if not group else 155+j*279
            for dx,dy,a in points:
                payload(pane,(xx+dx*.53,130+dy*.53),w,a,mode,False,boost)
            label(pane,(xx,175),f"{title} · {w} px",14,anchor="mt",stroke=2)
        label(pane,(13,13),"640 × 360 · " + ("Bom trong các biến thể" if group==0 else "So bom thường với ngư lôi Pow"),16,bold=True,stroke=2)
        put(im,pane,(32+736*group,462))
    label(im,(34,866),"Giảm chuyển động",28,bold=True)
    label(im,(34,909),"Bom giữ một góc. Ngư lôi bám hướng bay, cả hai dùng vệt tĩnh ngắn.",19,MUTED)
    output(im,"dan")


def impact_sheet():
    im=page("Hai chuỗi tác động trên Bến Mây","Cùng mốc va chạm, cùng hố. Hai hàng phân biệt bằng hình chớp và hướng mảnh.",918)
    stages=["Chớp · 0,00 s","Mảnh · 0,06 s","Bụi · 0,16 s","Hố · 0,35 s"]
    for j,(title,ammo) in enumerate([("Bắn thường · Bom",BOMB),("Pow · Ngư lôi",TORPEDO)]):
        y=162+j*323
        label(im,(34,y),title,25,MINT if j else INK,True)
        for i,st in enumerate(stages):
            x=32+i*350
            panel=map_art.crop((0,442,326,640))
            impact=(146,107)
            cut_scene(panel,(146,549),0,442)
            mannequin(panel,(219,107),1,"watch")
            blast(panel,impact,i,bool(j))
            if i==0:
                put(panel,ammo,(132,89),24 if j else 13,-52 if j else 0,True)
                if j:
                    line(panel,[(127,83),(143,104)],"#ffcd7d",2)
            if j and i==1:
                for p,q in [((125,86),(118,75)),((152,80),(155,67)),((164,88),(172,81))]:
                    line(panel,[p,q],AMBER,2)
            if i==3:
                circle(panel,impact,47,None,GOLD,2)
                circle(panel,impact,82,None,MINT,2)
                line(panel,[impact,(64,107)],MINT)
                line(panel,[impact,(193,107)],GOLD)
                circle(panel,impact,2,INK)
                label(panel,(69,82),"82",15,MINT,bold=True,stroke=2)
                label(panel,(173,82),"47",15,GOLD,bold=True,stroke=2)
            put(im,panel,(x,y+43))
            label(im,(x,y+251),st,21,bold=True)
    label(im,(34,817),"Hố 47",21,GOLD,True)
    label(im,(182,817),"Sát thương 82",21,MINT,True)
    label(im,(34,859),"1 đơn vị trận = 1 px · hố cắt ngay khi va chạm · người cạnh hố đứng trên phần sàn còn lại.",18,MUTED)
    output(im,"no-ho")


def motion_sheet():
    im=page("Động tác bắn thường và Pow","Góc ngang chỉ hiện tay gần nắm báng. Pow dùng cùng tư thế với phát thường.",1190)
    stages=[
        ("Nghỉ","Dây đeo giữ súng · hai tay rời súng"),
        ("Nâng súng","0,00–0,23 s · tay gần rút súng"),
        ("Giữ lực","Theo thời gian người chơi giữ"),
        ("Nhả","Tức thời theo sự kiện nhả"),
        ("Giật vai","0,00–0,13 s sau nhả"),
        ("Hạ súng","0,13–0,33 s · tay gần đưa súng về lưng"),
    ]
    for mode,ammo in [(0,BOMB),(1,TORPEDO)]:
        top=160+mode*495
        label(im,(34,top),"Bắn thường · bom tròn" if mode==0 else "Pow · ngư lôi",25,MINT if mode else INK,True)
        for i,(title,time) in enumerate(stages):
            x=32+(i%3)*467
            y=top+42+(i//3)*217
            box(im,(x,y,x+440,y+207))
            board=map_art.crop((0,419,416,558))
            feet=(184,130)
            if i==0:
                carry(board,feet,2)
            elif i==1:
                pose_preview(board,feet,1.9,"hold",WEAPON,13,show_far_arm=False)
            elif i==2:
                pose_preview(board,feet,1.9,"hold",WEAPON,show_far_arm=False)
            elif i in (3,4):
                pose_preview(board,feet,1.9,"hold" if i==3 else "kick",WEAPON,show_far_arm=False)
                pos=muzzle(45,feet,1.9)
                pt=local(pos,(11,-11) if i==3 else (44,-41),1.9)
                if i==3:
                    circle(board,pos,5,AMBER)
                payload(board,pt,29 if mode else 18,45,bool(mode))
            else:
                pose_preview(board,feet,1.9,"hold",WEAPON,8,show_far_arm=False)
            put(im,board,(x+12,y+39))
            label(im,(x+13,y+9),title,19,bold=True)
            label(im,(x+12,y+181),time,15,MUTED)
    label(im,(34,1157),"Với +1/+2, giữ súng trong tay cho các lần nhả kế tiếp, rồi hạ sau viên cuối.",17,MUTED)
    output(im,"pow")


def side_sheet():
    from PIL import ImageOps

    im=page("Góc ngang · một tay hiện", "Tay gần nắm báng. Tay xa khuất sau thân và súng khi nâng, ngắm và bắn.",742)
    stages=[("Nâng","hold",13),("Ngắm 45°","hold",45),("Giật","kick",45),("Ngắm 78°","hold",78)]
    for row,direction in enumerate(["Quay phải","Quay trái"]):
        y=160+row*286
        label(im,(34,y),direction,22,INK,True)
        for i,(name,pose,angle) in enumerate(stages):
            x=32+i*350
            box(im,(x,y+39,x+326,y+265))
            label(im,(x+15,y+53),name,19,bold=True)
            pane=Image.new("RGBA",(302,166),PANEL)
            coords=pose_preview(pane,(124,153),2.49,pose,WEAPON,angle,show_far_arm=False)
            palm=coords["near"]
            if row:
                pane=ImageOps.mirror(pane)
                palm=(pane.width-1-palm[0],palm[1])
            put(im,pane,(x+12,y+88))
            point=local((x+12,y+88),palm,1)
            point_label(im,point,(x+(198 if not row else 22),y+220),"Tay nắm",GOLD)
    output(im,"tay-ngang")


if __name__=="__main__":
    A2.mkdir(exist_ok=True)
    weapon_sheet()
    ammo_sheet()
    impact_sheet()
    motion_sheet()
    side_sheet()
    print("Miệng nòng",[(angle,muzzle(angle)) for angle in (45,78)])
