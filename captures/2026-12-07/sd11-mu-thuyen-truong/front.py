from PIL import Image, ImageDraw
R="/home/f1/Documents/dev/skyline-duel/"
F=Image.open(R+"art/equipment/body/chuan/fit/head_front.png").convert("RGBA")
fat=Image.open(R+"art/equipment/profile/atlas-chinh-dien.png").convert("RGBA")
hf=Image.open(R+"art/equipment/body/chuan/hair_front_under_hat.png").convert("RGBA"); hf=hf.resize((hf.width*2,hf.height*2))
HF_AT=(395,301)
FB=(406,406,893,813); FF=(-12.4,-51.8,24.8,22.6); SHIFT=(0,-3.6)
k=FF[2]/FB[2]
sole=(FF[0]+(FB[0]+FB[2]/2-FB[0])*k+SHIFT[0], FF[1]+(1787-FB[1])*k+SHIFT[1])
HKF=1.35*(1404/(1787-310))
def actor_to_canvas(a):
    L=(a[0]/HKF+sole[0]-SHIFT[0], a[1]/HKF+sole[1]-SHIFT[1])
    return (FB[0]+(L[0]-FF[0])/k, FB[1]+(L[1]-FF[1])/k)
reg=(1181,745,316,189); anchor=(1341,774); sc=(0.090,0.082); at=(0,-53.6)
p0=actor_to_canvas((at[0]+(reg[0]-anchor[0])*sc[0], at[1]+(reg[1]-anchor[1])*sc[1]))
p1=actor_to_canvas((at[0]+(reg[0]+reg[2]-anchor[0])*sc[0], at[1]+(reg[1]+reg[3]-anchor[1])*sc[1]))
print("current front hat box on canvas",p0,p1)
hat=fat.crop((reg[0],reg[1],reg[0]+reg[2],reg[1]+reg[3]))
hat.save("front_hat_atlas.png")
def comp(layer,pos):
    cv=Image.new("RGBA",F.size,(200,210,220,255)); cv.alpha_composite(F); cv.alpha_composite(hf,HF_AT); cv.alpha_composite(layer,pos); return cv
cur=hat.resize((round(p1[0]-p0[0]),round(p1[1]-p0[1])),Image.LANCZOS)
comp(cur,(round(p0[0]),round(p0[1]))).resize((F.width//2,F.height//2)).save("front_current.png")
a=F.split()[3]
for y in range(380,700,40):
    xs=[x for x in range(F.width) if a.getpixel((x,y))>=128]; print(y,(xs[0],xs[-1]) if xs else None)
