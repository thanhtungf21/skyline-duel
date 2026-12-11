import math
from PIL import Image, ImageDraw, ImageFont, ImageOps
R="/home/f1/Documents/dev/skyline-duel/art/equipment/body/chuan/"
FONT=ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",15)
SIDE_ORIGIN=(217,242); SIDE_NECK=(700,1060); CANVAS=(1479,1464)
def tex(n,origin=SIDE_ORIGIN,half=True):
    im=Image.open(R+n).convert("RGBA")
    if half: im=im.resize((im.width*2,im.height*2),Image.LANCZOS)
    c=Image.new("RGBA",CANVAS,(0,0,0,0)); c.alpha_composite(im,origin); return c
HEAD=tex("head_side.png")
HAT=tex("hat_captain_side.png",(339,72),half=False)
HAIRS=[("Tóc ngắn","hair_side_under_hat.png"),("Nâu cúp","hair_bob_side_under_hat.png"),
       ("Vuốt xanh","hair_swept_side_under_hat.png"),("Rối nâu","hair_tousled_side_under_hat.png")]
def head(hair, tilt=0.0, left=False):
    c=Image.new("RGBA",CANVAS,(0,0,0,0)); c.alpha_composite(HEAD); c.alpha_composite(tex(hair)); c.alpha_composite(HAT)
    if tilt: c=c.rotate(-math.degrees(tilt),resample=Image.BICUBIC,center=SIDE_NECK)
    if left: c=ImageOps.mirror(c)
    return c
def tile(img,size,bg=(200,210,220,255)):
    t=Image.new("RGBA",img.size,bg); t.alpha_composite(img)
    return t.crop((150,0,1350,1200)).resize((size,size),Image.LANCZOS)
cases=[("Đứng, nhìn phải",0.0,False),("Đứng, nhìn trái",0.0,True),("Bắn (−0,035)",-0.035,False),("Trúng đòn (−0,16)",-0.16,False),("Trúng đòn, trái",-0.16,True)]
T=230; W=Image.new("RGBA",(160+T*len(cases),60+T*len(HAIRS)+150),"white"); d=ImageDraw.Draw(W)
for j,(n,_,_) in enumerate(cases): d.text((160+j*T+6,30),n,fill="black",font=FONT)
for i,(hn,hf) in enumerate(HAIRS):
    d.text((8,60+i*T+T//2),hn,fill="black",font=FONT)
    for j,(_,tl,lf) in enumerate(cases): W.paste(tile(head(hf,tl,lf),T-6),(160+j*T,60+i*T))
y=60+T*len(HAIRS)+10
d.text((8,y),"Cỡ chơi ước lượng (đầu ~33 px và ~22 px, thu nhỏ bằng PIL, chưa phải Godot):",fill="black",font=FONT)
x=8
for hn,hf in HAIRS:
    for lf in (False,True):
        for s in (40,27):
            W.paste(tile(head(hf,0,lf),s,(120,160,200,255)),(x,y+30)); x+=s+6
    x+=20
d.text((8,8),"Mũ Thuyền trưởng · góc ngang trên đầu B — mô phỏng phép vẽ StyleB.draw_head (xoay quanh điểm cổ, lật gương khi quay trái)",fill="black",font=FONT)
W.save("preview-goc-ngang.png"); print(W.size)
