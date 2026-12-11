from PIL import Image, ImageDraw, ImageFont, ImageOps
import place as P, front_place as FP
from concept_v2 import front_layer
FONT=ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",16)
SM=ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",13)
R="/home/f1/Documents/dev/skyline-duel/art/equipment/body/chuan/"
def hair(n):
    im=Image.open(R+n).convert("RGBA"); return im.resize((im.width*2,im.height*2))
def side(lay,hn):
    cv=Image.new("RGBA",P.B.size,(200,210,220,255)); cv.alpha_composite(P.B); cv.alpha_composite(hair(hn),(217,242)); cv.alpha_composite(lay); return cv.crop((150,100,1350,1300))
def front(sx,sy,hn):
    lay,pos=front_layer(sx,sy); cv=Image.new("RGBA",FP.F.size,(200,210,220,255)); cv.alpha_composite(FP.F); cv.alpha_composite(hair(hn),(395,301)); cv.alpha_composite(lay,pos); return cv.crop((300,150,1400,1250))
V=[("D","warp_D.png",2.9,2.1,"Chóp thấp (+93 trên sọ)"),("F","warp_F.png",2.9,2.3,"Chóp vừa (+124 trên sọ)")]
T=330; W=Image.new("RGBA",(20+T*4,140+T*2+90),"white"); d=ImageDraw.Draw(W)
d.text((10,8),"Mũ Thuyền trưởng · concept v2 trên ma-nơ-canh B · chờ duyệt (bước 1)",fill="black",font=FONT)
d.text((10,32),"Sửa so với bản trước: hạ chóp (trước +285 px trên sọ), vành sau trùm qua gáy (trước hở từ x 464, viền đầu x 366).",fill="black",font=SM)
d.text((10,50),"Cột: ngang tóc ngắn · ngang Nâu cúp · ngang quay trái · chính diện. Ảnh mũ gốc atlas, chỉ uốn/co giãn, không vẽ mới.",fill="black",font=SM)
for r,(n,f,sx,sy,lab) in enumerate(V):
    lay=Image.open(f); y=80+r*(T+30)
    d.text((10,y),f"Phương án {n}: {lab}; chính diện rộng ×{sx}, cao ×{sy}",fill="black",font=FONT)
    tiles=[side(lay,"hair_side_under_hat.png"),side(lay,"hair_bob_side_under_hat.png"),ImageOps.mirror(side(lay,"hair_side_under_hat.png")),front(sx,sy,"hair_front_under_hat.png")]
    for i,t in enumerate(tiles): W.paste(t.resize((T-10,T-10),Image.LANCZOS),(10+i*T,y+24))
y=80+2*(T+30)+10
d.text((10,y),"Cỡ chơi ước lượng (đầu ~33 px / ~22 px, PIL):",fill="black",font=SM)
x=10
for n,f,sx,sy,_ in V:
    lay=Image.open(f)
    for s in (40,27):
        for t in (side(lay,"hair_side_under_hat.png"),front(sx,sy,"hair_front_under_hat.png")):
            W.paste(t.resize((s,s),Image.LANCZOS),(x,y+22)); x+=s+6
    d.text((x+4,y+30),n,fill="black",font=FONT); x+=40
W.save("concept-v2-duyet.png"); print(W.size)
