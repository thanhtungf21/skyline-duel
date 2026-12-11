import place as P, front_place as FP
from PIL import Image, ImageDraw
R=P.R
S_SIDE=(2.1,-10); S_FRONT=(2.9,700)
# --- side
cur_side=Image.open("current_side_full.png") if False else None
def current_side():
    reg,anchor,s2,off=P.reg,P.anchor,P.s2,P.off
    SKULL=(272,115); NECK=(230,448); HS=0.29; HK=1.35; SN=(700,1060)
    scale=(NECK[1]-SKULL[1])*HS/(SN[1]-366)*HK; kx,ky=s2[0]*HK/scale,s2[1]*HK/scale
    x0=SN[0]+SKULL[0]-NECK[0]+off[0]/scale+(reg[0]-anchor[0])*kx; y0=SN[1]+SKULL[1]-NECK[1]+off[1]/scale+(reg[1]-anchor[1])*ky
    L=Image.new("RGBA",P.B.size,(0,0,0,0)); L.alpha_composite(P.hat.resize((round(reg[2]*kx),round(reg[3]*ky)),Image.LANCZOS),(round(x0),round(y0))); return L
side_new,M=P.render(*S_SIDE)
def marks(cv,pts):
    d=ImageDraw.Draw(cv)
    for (x,y),c in pts: d.ellipse((x-12,y-12,x+12,y+12),outline=c,width=5)
    return cv
side_pts=[((905,598),"red"),((922,790),"green"),((605,862),"orange"),((700,1060),"blue")]
old=Image.open(R+"art/equipment/profile/atlas-dau.png").convert("RGBA").crop((0,0,560,560))
# rebuild old composite
k=P.k; c0=P.c0
oh=P.hat.resize((round(439*k[0]),round(311*k[1])),Image.LANCZOS); oc=Image.new("RGBA",old.size,(200,210,220,255)); oc.alpha_composite(old); oc.alpha_composite(oh,(round(c0[0]),round(c0[1])))
marks(oc,[((330,285),"red"),((356,338),"green"),((188,369),"orange"),((230,448),"blue")])
crop=(150,0,1400,1250)
t_old=oc.resize((420,420))
t_cur=P.compose(current_side()).crop(crop).resize((420,420))
t_new=marks(P.compose(side_new),side_pts).crop(crop).resize((420,420))
# --- front
fh=FP
t_fcur=fh.comp(*fh.place_front(2.525,630)).crop((300,100,1400,1200)).resize((420,420))
lay,pos=fh.place_front(*S_FRONT); fn=fh.comp(lay,pos); ImageDraw.Draw(fn).line((300,700,1400,700),fill=(255,0,0,255),width=3)
t_fnew=fn.crop((300,100,1400,1200)).resize((420,420))
fa=Image.open(R+"art/equipment/profile/atlas-chinh-dien.png").convert("RGBA").crop((1181,745,1497,934))
t_fold=Image.new("RGBA",(420,420),(200,210,220,255)); t_fold.alpha_composite(fa.resize((380,227)),(20,96))
from PIL import ImageFont
FONT=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',15)
W=Image.new("RGBA",(1290,1000),"white"); d=ImageDraw.Draw(W)
cols=["Chuẩn cũ (atlas đã duyệt)","Hiện tại trên đầu B (lỗi)","Đề xuất"]
for i,(a,b) in enumerate([(t_old,t_fold),(t_cur,t_fcur),(t_new,t_fnew)]):
    x=10+i*430; d.text((x,8),cols[i],fill="black",font=FONT); W.paste(a,(x,30)); W.paste(b,(x,500))
d.text((10,460),"Nhìn ngang — đề xuất: s=2.1, nghiêng -10°, vành trước (905,598) ngay trên mày. Mốc: đỏ vành trước, xanh lá mắt, cam tai, xanh dương cổ.",fill="black",font=FONT)
d.text((10,930),"Chính diện — đề xuất: s=2.9, đáy lưỡi trai y=700 (mày 678-745), tâm x=852.5. Cột trái: sprite atlas chính diện gốc.",fill="black",font=FONT)
W.save("so-sanh-mu-thuyen-truong.png")
# small size proxy
sm=Image.new("RGBA",(300,110),(120,160,200,255))
for i,h in enumerate([80,44,30]):
    im=P.compose(side_new).crop(crop); im=im.resize((h,h),Image.LANCZOS); sm.paste(im,(10+i*95,10))
sm.save("co-nho-uoc-luong.png")
# --- draft sprites, full canvas resolution cropped to bbox (like hat_ny_*)
bb=side_new.getbbox(); side_new.crop(bb).save("hat_captain_side.png"); print("side origin",bb[:2],"size",(bb[2]-bb[0],bb[3]-bb[1]))
print("front origin",pos,"size",lay.size); lay.save("hat_captain_front.png")
