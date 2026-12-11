from courier import *
from concept import solid, back_open, side_var, front_layer
from PIL import ImageDraw, ImageFont
FONT=ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",22)
SM=ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",15)
side=side_var(25,0.72,1.18,0.03); S=solid(side).load(); H=solid(P.B).load(); w,h=P.B.size
bb=side.getbbox()
def low(x):
    ys=[y for y in range(h) if S[x,y]]; return ys[-1] if ys else None
def head_top(x):
    for y in range(h):
        if H[x,y]: return y
tx=min(range(w),key=lambda x: head_top(x) if head_top(x) is not None else 9999); skull_top=(tx,head_top(tx))
cross=back_open(side)
pb=P.B.load()
ear_top=min(y for y in range(700,900) for x in range(560,650) if pb[x,y][3]>200 and sum(pb[x,y][:3])<200)
open_px=sum(1 for x in range(330,1000) if low(x) for y in range(300,low(x)) if H[x,y] and not S[x,y])
side_canvas=Image.new("RGBA",P.B.size,(0,0,0,0)); side_canvas.alpha_composite(side); side_canvas.save("hat_courier_side_canvas.png")
side.crop(bb).save("hat_courier_side.png")
print("== NGANG", {"origin":bb[:2],"size":(bb[2]-bb[0],bb[3]-bb[1]),"skull_top":skull_top,"hat_top_y":bb[1],
 "visor_root":(905,573),"back_cross":cross,"ear_top_y":ear_top,"skull_open_px":open_px,"overhang_back":366-bb[0],
 "visor_bottom":[(x,low(x)) for x in range(860,1000,20)]})
lay,pos=front_layer(2.8,2.2,690); FRL=Image.new("RGBA",FR.F.size,(0,0,0,0)); FRL.alpha_composite(lay,pos)
fb=FRL.getbbox(); L=solid(FRL).load(); HF=solid(FR.F).load(); fw,fh=FR.F.size
FRL.save("hat_courier_front_canvas.png"); FRL.crop(fb).save("hat_courier_front.png")
ftop=min(y for y in range(fh) for x in range(700,1000,10) if HF[x,y])
fopen=sum(1 for x in range(fw) for y in range(0,670) if HF[x,y] and not L[x,y])
def frow(y,M):
    xs=[x for x in range(fw) if M[x,y]]; return (xs[0],xs[-1]) if xs else None
print("== CHÍNH DIỆN",{"origin":fb[:2],"size":(fb[2]-fb[0],fb[3]-fb[1]),"head_top_y":ftop,"hat_top_y":fb[1],"visor_bottom_y":fb[3]-1,
 "skull_open_above_670":fopen,"hat_w_650":frow(650,L),"head_w_650":frow(650,HF)})
def annotate(base,layer,pts,lines,crop):
    cv=Image.new("RGBA",base.size,(200,210,220,255)); cv.alpha_composite(base); cv.alpha_composite(layer)
    d=ImageDraw.Draw(cv)
    for y,c in lines: d.line((0,y,cv.width,y),fill=c,width=3)
    for (x,y),c,t in pts:
        d.ellipse((x-14,y-14,x+14,y+14),outline=c,width=6); d.text((x+18,y-12),t,fill=c,font=FONT)
    return cv.crop(crop)
sa=annotate(P.B,side,[((905,573),"red","gốc lưỡi trai (905,573)"),(skull_top,"blue",f"đỉnh sọ y{skull_top[1]}"),(cross,"orange",f"mép mũ gặp gáy {cross}"),((700,1060),"green","cổ (700,1060)")],[(bb[1],(255,0,0,150)),(366,(0,0,255,150)),(ear_top,(0,150,0,150))],(150,100,1400,1150))
fa=annotate(FR.F,FRL,[((852,fb[3]-1),"red",f"đáy lưỡi trai y{fb[3]-1}"),((852,ftop),"blue",f"đỉnh sọ y{ftop}"),((852,fb[1]),"purple",f"đỉnh mũ y{fb[1]}")],[(678,(0,150,0,150)),(745,(0,150,0,150))],(300,120,1450,1170))
W=Image.new("RGBA",(1290,640),"white"); W.paste(sa.resize((625,525)),(10,40)); W.paste(fa.resize((640,582)),(645,40))
ImageDraw.Draw(W).text((10,10),"Bước 2 · mốc mũ Bưu tá phương án B (px khung đầu B). Đỏ: đỉnh mũ/đáy lưỡi trai; xanh dương: đỉnh sọ; xanh lá: đỉnh tai (ngang), chân mày (chính diện)",fill="black",font=SM)
W.save("buoc2-moc-B.png")
