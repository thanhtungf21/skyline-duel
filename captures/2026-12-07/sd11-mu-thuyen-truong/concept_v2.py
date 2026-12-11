import math
def solve3(src,dst):
    # affine crop->B from 3 point pairs (Cramer)
    (x1,y1),(x2,y2),(x3,y3)=src
    D=x1*(y2-y3)-y1*(x2-x3)+(x2*y3-x3*y2)
    out=[]
    for i in range(2):
        u1,u2,u3=[p[i] for p in dst]
        a=(u1*(y2-y3)-y1*(u2-u3)+(u2*y3-u3*y2))/D
        b=(x1*(u2-u3)-u1*(x2-x3)+(x2*u3-x3*u2))/D
        c=(x1*(y2*u3-y3*u2)-y1*(x2*u3-x3*u2)+u1*(x2*y3-x3*y2))/D
        out.append((a,b,c))
    return out
from PIL import Image, ImageDraw, ImageFont
import place as P, front_place as FP
FONT=ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",15)
SRC=[(257,238),(75,302),(299,9)]
def side_layer(dst):
    (a,b,e),(c,d,f)=solve3(SRC,dst)
    det=a*d-b*c; inv=(d/det,-b/det,(b*f-d*e)/det,-c/det,a/det,(c*e-a*f)/det)
    sx=math.hypot(a,c); sy=math.hypot(b,d); rot=math.degrees(math.atan2(c,a)); shear=math.degrees(math.atan2(b,d))+rot
    return P.hat.transform(P.B.size,Image.AFFINE,inv,resample=Image.BICUBIC),(sx,sy,rot,shear)
VARS={"A":[(905,598),(360,790),(760,250)],"B":[(905,598),(350,770),(760,280)],"C":[(910,590),(345,800),(750,230)]}
def front_layer(sx,sy,bottom=700,cx=852.5):
    w,h=round(316*sx),round(189*sy); lay=FP.hat.resize((w,h),Image.LANCZOS); return lay,(round(cx-158*sx),round(bottom-180*sy))
if __name__=="__main__":
    T=380; W=Image.new("RGBA",(20+T*3,90+T*2),"white"); d=ImageDraw.Draw(W)
    d.text((10,8),"Concept v2 mũ Thuyền trưởng trên đầu B — hạ chóp, trùm gáy. Hàng trên: góc ngang. Hàng dưới: chính diện.",fill="black",font=FONT)
    for i,(n,dst) in enumerate(VARS.items()):
        lay,info=side_layer(dst); cv=P.compose(lay); hb=lay.getbbox()
        dd=ImageDraw.Draw(cv); dd.line((0,366,P.B.width,366),fill=(255,0,0,180),width=3)
        W.paste(cv.crop((150,100,1350,1300)).resize((T-10,T-10)),(10+i*T,60))
        d.text((10+i*T,40),f"{n}: đỉnh mũ y={hb[1]} (+{366-hb[1]} trên sọ), vành sau x={hb[0]}",fill="black",font=FONT)
    for i,(sx,sy) in enumerate([(2.9,2.3),(2.9,2.1),(3.0,2.2)]):
        lay,pos=front_layer(sx,sy); cv=FP.comp(lay,pos)
        W.paste(cv.crop((300,150,1400,1250)).resize((T-10,T-10)),(10+i*T,70+T))
        d.text((10+i*T,60+T-8),f"{'ABC'[i]}: rộng ×{sx}, cao ×{sy}, đỉnh y={pos[1]}",fill="black",font=FONT)
    W.save("concept-v2.png")
