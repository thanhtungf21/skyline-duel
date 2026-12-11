import math
from PIL import Image, ImageDraw
R="/home/f1/Documents/dev/skyline-duel/"
acc=Image.open(R+"art/equipment/profile/atlas-phu-kien.png").convert("RGBA")
B=Image.open(R+"art/equipment/body/chuan/fit/head_side.png").convert("RGBA")
hu=Image.open(R+"art/equipment/body/chuan/hair_side_under_hat.png").convert("RGBA"); hu=hu.resize((hu.width*2,hu.height*2))
HU_AT=(217,242)
reg=(1052,91,439,311); anchor=(1242,135); s2=(0.31,0.30); off=(-4,-9); SKULL=(272,115); HS=0.29
hat=acc.crop((reg[0],reg[1],reg[0]+reg[2],reg[1]+reg[3]))
k=(s2[0]/HS, s2[1]/HS)
c0=(SKULL[0]+off[0]/HS+(reg[0]-anchor[0])*k[0], SKULL[1]+off[1]/HS+(reg[1]-anchor[1])*k[1])
OLD_FRONT=(330,285)   # band bottom at visor root, just above the old brow (atlas-dau px)
B_FRONT=(905,598)     # same point above the B brow (head_side canvas px)
def matrix(s,deg):
    t=math.radians(deg); ca,sa=math.cos(t),math.sin(t)
    a,b=s*ca*k[0],-s*sa*k[1]; c,d=s*sa*k[0],s*ca*k[1]
    dx,dy=c0[0]-OLD_FRONT[0],c0[1]-OLD_FRONT[1]
    return (a,b,B_FRONT[0]+s*(ca*dx-sa*dy),c,d,B_FRONT[1]+s*(sa*dx+ca*dy))
def render(s,deg,size=None):
    a,b,e,c,d,f=matrix(s,deg); det=a*d-b*c
    inv=(d/det,-b/det,(b*f-d*e)/det,-c/det,a/det,(c*e-a*f)/det)
    return hat.transform(size or B.size,Image.AFFINE,inv,resample=Image.BICUBIC),(a,b,e,c,d,f)
def compose(layer):
    cv=Image.new("RGBA",B.size,(200,210,220,255)); cv.alpha_composite(B); cv.alpha_composite(hu,HU_AT); cv.alpha_composite(layer); return cv
