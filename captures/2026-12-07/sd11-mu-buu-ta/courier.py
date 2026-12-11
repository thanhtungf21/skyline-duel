import sys, math
sys.path.insert(0,"../sd11-mu-thuyen-truong")
from PIL import Image, ImageDraw, ImageFont, ImageOps
import place as P, front as FR, warp as WP
R="/home/f1/Documents/dev/skyline-duel/"
acc=Image.open(R+"art/equipment/profile/atlas-phu-kien.png").convert("RGBA")
# courier = ProfileArt.HATS[1] / FRONT_HATS[1]
reg=(550,102,440,297); anchor=(735,125); s2=(0.31,0.29); off=(-4,-8)
P.hat=acc.crop((reg[0],reg[1],reg[0]+reg[2],reg[1]+reg[3]))
P.k=(s2[0]/P.HS, s2[1]/P.HS)
P.c0=(P.SKULL[0]+off[0]/P.HS+(reg[0]-anchor[0])*P.k[0], P.SKULL[1]+off[1]/P.HS+(reg[1]-anchor[1])*P.k[1])
freg=(1185,426,310,178)
fhat=FR.fat.crop((freg[0],freg[1],freg[0]+freg[2],freg[1]+freg[3])); fhat.save("front_hat_atlas.png")
P.hat.save("side_hat_atlas.png")
def side_base(s=2.1,deg=-10): return P.render(s,deg)[0]
def side_warp(q,sb,t,s=2.1,deg=-10): return WP.warp(q,sb,t,side_base(s,deg))
def front_layer(sx,sy,bottom=700,cx=852.5):
    w,h=round(freg[2]*sx),round(freg[3]*sy); lay=fhat.resize((w,h),Image.LANCZOS)
    return lay,(round(cx-freg[2]/2*sx),round(bottom-(freg[3]-9)*sy))
# current in-game placement (side): anchor at B canvas (721,684), atlas px x(2.228,2.084)
def side_current():
    sc=(ProfK:=0.29*(448-115)/(1060-366)*1.35)
    kx,ky=0.31*1.35/sc,0.29*1.35/sc
    ax,ay=700+42+off[0]/sc,1060-333+off[1]/sc
    lay=P.hat.resize((round(reg[2]*kx),round(reg[3]*ky)),Image.LANCZOS)
    L=Image.new("RGBA",P.B.size,(0,0,0,0)); L.alpha_composite(lay,(round(ax+(reg[0]-anchor[0])*kx),round(ay+(reg[1]-anchor[1])*ky))); return L
