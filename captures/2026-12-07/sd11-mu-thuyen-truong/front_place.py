from front import *
def place_front(s, bottom_y, cx=852.5):
    w,h=round(316*s),round(189*s)
    lay=hat.resize((w,h),Image.LANCZOS)
    pos=(round(cx-158*s), round(bottom_y-180*s))
    return lay,pos
if __name__=="__main__":
    opts=[(2.525,630,"hiện tại"),(2.6,695,""),(2.75,700,""),(2.9,705,"")]
    tiles=[]
    for s,y,n in opts:
        lay,pos=place_front(s,y); cv=comp(lay,pos); d=ImageDraw.Draw(cv)
        d.line((0,678,F.width,678),fill=(0,140,0,255),width=3)
        d.text((60,40),f"s={s} day luoi trai y={y} {n}",fill="black")
        tiles.append(cv.crop((300,100,1400,1200)).resize((420,420)))
    sh=Image.new("RGBA",(840,840),"white")
    for i,t in enumerate(tiles): sh.paste(t,((i%2)*420,(i//2)*420))
    sh.save("front_options.png")
