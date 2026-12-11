from place import *
from PIL import ImageChops
headA=B.split()[3].point(lambda v:255 if v>=128 else 0)
def stats(s,deg):
    layer,M=render(s,deg)
    hA=layer.split()[3].point(lambda v:255 if v>=128 else 0); hb=hA.getbbox()
    skull=headA.crop((0,0,B.width,600)); cov=ImageChops.multiply(skull,hA.crop((0,0,B.width,600)))
    n=sum(1 for v in skull.getdata() if v); c=sum(1 for v in cov.getdata() if v)
    px=hA.load(); pts=[(x,y) for x in range(hb[0],hb[0]+120) for y in range(hb[1],hb[3]) if px[x,y]]
    back=max(pts,key=lambda p:p[1]); row=[x for x in range(B.width) if headA.getpixel((x,back[1]))]
    ear=sum(1 for x in range(540,670) for y in range(780,950) if px[x,y])
    print(f"s={s} rot={deg}: sọ trên mày che {c/n:.1%} | đỉnh mũ y={hb[1]} (+{366-hb[1]} trên sọ) | góc vành sau {back}, viền đầu x={row[0] if row else '-'} | mũ đè vùng tai {ear}px | bbox {hb}")
for o in [(2.0,-8),(2.0,-14),(2.1,-10),(2.1,-12),(2.2,-15)]: stats(*o)
