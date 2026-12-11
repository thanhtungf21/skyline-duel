from courier import *
FONT=ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",15)
def solid(im): return im.split()[3].point(lambda v:255 if v>=128 else 0)
H=solid(P.B).load(); w,h=P.B.size
def side_var(lift,q,sb,t,s=2.1):
    P.B_FRONT=(905,598-lift); WP.F=(905,598-lift)
    return side_warp(q,sb,t,s)
def back_open(lay):
    S=solid(lay).load()
    for y in range(500,1000):
        xs=[x for x in range(w) if H[x,y]]
        if xs and not S[xs[0],y]: return (xs[0],y)
def brow_cover(lay):
    S=solid(lay).load(); pb=P.B.load()
    br=[(x,y) for y in range(570,660) for x in range(840,1000) if pb[x,y][3]>200 and sum(pb[x,y][:3])<200]
    return sum(1 for p in br if S[p])*100//max(1,len(br))
SV=[("A",0,0.68,1.15,0.08),("B",25,0.72,1.18,0.03),("C",40,0.75,1.20,0.0)]
FV=[("A",2.9,2.3,705),("B",2.8,2.2,690),("C",2.7,2.1,680)]
R2=R+"art/equipment/body/chuan/"
def hair(n):
    im=Image.open(R2+n).convert("RGBA"); return im.resize((im.width*2,im.height*2))
def side_tile(lay,hn="hair_side_under_hat.png"):
    cv=Image.new("RGBA",P.B.size,(200,210,220,255)); cv.alpha_composite(P.B); cv.alpha_composite(hair(hn),(217,242)); cv.alpha_composite(lay); return cv.crop((150,100,1350,1300))
def front_tile(sx,sy,b,hn="hair_front_under_hat.png"):
    lay,pos=front_layer(sx,sy,b); cv=Image.new("RGBA",FR.F.size,(200,210,220,255)); cv.alpha_composite(FR.F); cv.alpha_composite(hair(hn),(395,301)); cv.alpha_composite(lay,pos); return cv.crop((300,150,1400,1250)),(lay,pos)
if __name__=="__main__":
    T=300; W=Image.new("RGBA",(20+T*4,110+(T+40)*3+90),"white"); d=ImageDraw.Draw(W)
    d.text((10,8),"Mũ Bưu tá · concept trên ma-nơ-canh B · chờ duyệt (bước 1)",fill="black",font=ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",18))
    d.text((10,34),"Hiện tại: mũ tụt, đỉnh mũ y636 trong khi đỉnh sọ y366 (ảnh nhỏ góc phải). Mũ gốc atlas, chỉ đặt lại, uốn và co giãn, không vẽ mới.",fill="black",font=FONT)
    d.text((10,54),"Cột: ngang tóc ngắn · ngang Nâu cúp · ngang quay trái · chính diện.",fill="black",font=FONT)
    small=side_tile(side_current()).resize((70,70)); W.paste(small,(W.width-80,8))
    out={}
    for r,((n,lift,q,sb,t),(_,sx,sy,b)) in enumerate(zip(SV,FV)):
        lay=side_var(lift,q,sb,t); hb=lay.getbbox(); y=84+r*(T+40)
        ft,fl=front_tile(sx,sy,b); out[n]=(lay,fl)
        lay.save(f"side_{n}.png"); fl[0].save(f"front_{n}.png")
        d.text((10,y),f"{n}: ngang đỉnh +{366-hb[1]} trên sọ, vạt sau đáy y{hb[3]}, che chân mày {brow_cover(lay)}%, gáy hở từ {back_open(lay)} · chính diện rộng ×{sx}, cao ×{sy}, đáy y{b}",fill="black",font=FONT)
        tiles=[side_tile(lay),side_tile(lay,"hair_bob_side_under_hat.png"),ImageOps.mirror(side_tile(lay)),ft]
        for i,tl in enumerate(tiles): W.paste(tl.resize((T-10,T-10),Image.LANCZOS),(10+i*T,y+22))
    y=84+3*(T+40)+6; d.text((10,y),"Cỡ chơi ước lượng (40 px / 27 px):",fill="black",font=FONT); x=10
    for (n,*_),(_,sx,sy,b) in zip(SV,FV):
        for s in (40,27):
            for tl in (side_tile(out[n][0]),front_tile(sx,sy,b)[0]):
                W.paste(tl.resize((s,s),Image.LANCZOS),(x,y+24)); x+=s+6
        d.text((x+4,y+34),n,fill="black",font=FONT); x+=40
    W.save("concept-mu-buu-ta.png"); print(W.size)
