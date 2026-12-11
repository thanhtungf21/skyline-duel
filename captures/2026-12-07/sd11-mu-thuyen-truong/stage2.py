from PIL import Image, ImageDraw, ImageFont, ImageChops
import place as P, front_place as FP
from concept_v2 import front_layer
FONT=ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",22)
SM=ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",15)
def solid(im): return im.split()[3].point(lambda v:255 if v>=128 else 0)
# ---------- side
side=Image.open("warp_F.png"); S=solid(side).load(); H=solid(P.B).load(); w,h=P.B.size
bb=side.getbbox()
def low(x): 
    ys=[y for y in range(h) if S[x,y]]; return ys[-1] if ys else None
def head_top(x):
    for y in range(h):
        if H[x,y]: return y
# skull top
top_x=min(range(w),key=lambda x: head_top(x) if head_top(x) is not None else 9999); skull_top=(top_x,head_top(top_x))
# brow: dark pixels of the B brow (x 840-1000, y 595-650)
pb=P.B.load(); brow=[(x,y) for y in range(590,660) for x in range(840,1000) if pb[x,y][3]>200 and sum(pb[x,y][:3])<200 and not (x>1000)]
brow_top=min(p[1] for p in brow)
# hat bottom edge over the brow
gap=[(x,low(x)) for x in range(850,990,20)]
# back: hat bottom where it crosses the head back outline, ear top
row_back=[]
for y in range(600,900):
    xs=[x for x in range(w) if H[x,y]]
    if xs: row_back.append((y,xs[0]))
cross=None
for y,x in row_back:
    if not S[x,y]: cross=(x,y); break
ear_top=min(y for y in range(700,900) for x in range(560,650) if pb[x,y][3]>200 and sum(pb[x,y][:3])<200)
# coverage of skull above the hat edge
open_px=sum(1 for x in range(330,1000) if low(x) for y in range(300,low(x)) if H[x,y] and not S[x,y])
side_report={"bbox":bb,"origin":bb[:2],"size":(bb[2]-bb[0],bb[3]-bb[1]),"skull_top":skull_top,"hat_top_y":bb[1],
 "brow_top":brow_top,"hat_bottom_over_brow":gap,"back_cross":cross,"ear_top_y":ear_top,"skull_open_px":open_px,"overhang_back":366-bb[0]}
side.crop(bb).save("F_hat_captain_side.png")
# ---------- front
lay,pos=front_layer(2.9,2.3); FR=Image.new("RGBA",FP.F.size,(0,0,0,0)); FR.alpha_composite(lay,pos)
fb=FR.getbbox(); L=solid(FR).load(); HF=solid(FP.F).load(); fw,fh=FP.F.size
ftop=min(y for y in range(fh) for x in range(700,1000,10) if HF[x,y])
fopen=sum(1 for x in range(fw) for y in range(0,670) if HF[x,y] and not L[x,y])
def frow(y,M):
    xs=[x for x in range(fw) if M[x,y]]; return (xs[0],xs[-1]) if xs else None
front_report={"bbox":fb,"origin":pos,"size":lay.size,"head_top_y":ftop,"hat_top_y":fb[1],"visor_bottom_y":fb[3]-1,
 "brow_rows":(678,745),"skull_open_above_670":fopen,"hat_width_at_650":frow(650,L),"head_width_at_650":frow(650,HF)}
lay.save("F_hat_captain_front.png")
for n,r in (("NGANG",side_report),("CHÍNH DIỆN",front_report)):
    print("==",n); [print(" ",k,v) for k,v in r.items()]
# ---------- annotated sheet
def annotate(canvas_img,layer,pts,lines,crop):
    cv=Image.new("RGBA",canvas_img.size,(200,210,220,255)); cv.alpha_composite(canvas_img); cv.alpha_composite(layer)
    d=ImageDraw.Draw(cv)
    for (y,c) in lines: d.line((0,y,cv.width,y),fill=c,width=3)
    for (x,y),c,t in pts:
        d.ellipse((x-14,y-14,x+14,y+14),outline=c,width=6); d.text((x+18,y-12),t,fill=c,font=FONT)
    return cv.crop(crop)
sa=annotate(P.B,side,[((905,598),"red","vành trước (905,598)"),(skull_top,"blue",f"đỉnh sọ y{skull_top[1]}"),((bb[0]+5,low(bb[0]+5) or 700),"purple",f"vành sau x{bb[0]}"),(cross,"orange",f"mép mũ cắt gáy {cross}"),((700,1060),"green","cổ (700,1060)")],[(bb[1],(255,0,0,150)),(366,(0,0,255,150))],(150,150,1400,1150))
fa=annotate(FP.F,FR,[((852,fb[3]-1),"red",f"đáy lưỡi trai y{fb[3]-1}"),((852,ftop),"blue",f"đỉnh sọ y{ftop}"),((852,fb[1]),"purple",f"đỉnh mũ y{fb[1]}")],[(678,(0,150,0,150)),(745,(0,150,0,150))],(300,120,1450,1170))
W=Image.new("RGBA",(1290,640),"white"); W.paste(sa.resize((625,500)),(10,40)); W.paste(fa.resize((640,582)),(645,40))
d=ImageDraw.Draw(W); d.text((10,10),"Bước 2 · mốc phương án F (khung đầu B, px canvas). Đỏ: đỉnh mũ / đáy lưỡi trai; xanh dương: đỉnh sọ; xanh lá: chân mày",fill="black",font=SM)
W.save("buoc2-moc-F.png")
