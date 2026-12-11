from courier import *
FONT=ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",15)
T=330
V=[("Hiện tại",side_current()),("Đặt thô",side_base()),("F q.68",side_warp(0.68,1.15,0.08)),("q.80",side_warp(0.80,1.15,0.08)),("q.90 sb1.2",side_warp(0.90,1.2,0.10))]
W=Image.new("RGBA",(10+T*len(V),T+50),"white"); d=ImageDraw.Draw(W)
for i,(n,lay) in enumerate(V):
    cv=P.compose(lay); dd=ImageDraw.Draw(cv); dd.line((0,366,P.B.width,366),fill=(255,0,0,160),width=3)
    hb=lay.getbbox(); W.paste(cv.crop((150,100,1350,1300)).resize((T-10,T-10)),(10+i*T,40))
    d.text((10+i*T,8),f"{n}: đỉnh y{hb[1]}, sau x{hb[0]}, đáy y{hb[3]}",fill="black",font=FONT)
    lay.save(f"var_{i}.png")
W.save("explore-side.png")
