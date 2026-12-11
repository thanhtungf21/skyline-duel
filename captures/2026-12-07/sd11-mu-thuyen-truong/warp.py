from PIL import Image, ImageDraw, ImageFont
import place as P
FONT=ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",15)
BASE,_=P.render(2.1,-10)
F=(905,598)
def warp(q, sb, t, src=BASE):
    """q: crown squash above the brow line; sb: stretch behind the visor root; t: drop per px behind it"""
    sp=src.load(); w,h=src.size
    out=Image.new("RGBA",src.size,(0,0,0,0)); op=out.load()
    bb=src.getbbox()
    x0=int(F[0]+(bb[0]-F[0])*sb)-5; y1=int(F[1]+(bb[3]-F[1])+ (F[0]-x0)*t)+5; y0=int(F[1]+(bb[1]-F[1])*q)-5
    for Y in range(max(y0,0),min(y1,h)):
        for X in range(max(x0,0),min(bb[2]+5,w)):
            dx2=X-F[0]; dy2=Y-F[1]
            dx=dx2/sb if dx2<0 else dx2
            dy1=dy2-max(-dx2,0)*t
            dy=dy1/q if dy1<0 else dy1
            x=F[0]+dx; y=F[1]+dy
            ix,iy=int(x),int(y)
            if 0<=ix<w-1 and 0<=iy<h-1:
                fx,fy=x-ix,y-iy
                c=[0,0,0,0]
                for (ox,oy,wt) in ((0,0,(1-fx)*(1-fy)),(1,0,fx*(1-fy)),(0,1,(1-fx)*fy),(1,1,fx*fy)):
                    p=sp[ix+ox,iy+oy]
                    for i in range(4): c[i]+=p[i]*wt
                if c[3]>1: op[X,Y]=tuple(int(round(v)) for v in c)
    return out
if __name__=="__main__":
    VAR=[("D",0.62,1.18,0.10),("E",0.55,1.22,0.14),("F",0.68,1.15,0.08)]
    T=380; W=Image.new("RGBA",(20+T*3,60+T),"white"); d=ImageDraw.Draw(W)
    for i,(n,q,sb,t) in enumerate(VAR):
        lay=warp(q,sb,t); lay.save(f"warp_{n}.png"); hb=lay.getbbox()
        cv=P.compose(lay); ImageDraw.Draw(cv).line((0,366,P.B.width,366),fill=(255,0,0,160),width=3)
        W.paste(cv.crop((150,100,1350,1300)).resize((T-10,T-10)),(10+i*T,50))
        d.text((10+i*T,28),f"{n}: đỉnh +{366-hb[1]} trên sọ, vành sau x={hb[0]}",fill="black",font=FONT)
    W.save("warp-side.png")
