import numpy as np, sys
sys.path.insert(0,'/tmp/claude-1000/s/399223835441/scratchpad/nb')
from key import key
from PIL import Image
OUT='captures/2026-12-09/nhan-gia-gio/cong-b/'
B='art/equipment/body/chuan/'
src=Image.fromarray(key('captures/2026-12-09/nhan-gia-gio/nguon/concept-goc.png'))
def premul(a):
    a=a.astype(float); a[...,:3]*=a[...,3:4]/255; return a
def unpremul(a):
    al=a[...,3:4]; rgb=np.where(al>0,a[...,:3]*255/np.maximum(al,1e-6),0)
    return np.dstack([rgb,al]).clip(0,255).astype(np.uint8)
def taper(img, stub_x, availL):
    """Compress columns left of stub_x so the left extent fits availL, scale 1 at the neck tapering down."""
    a=premul(np.asarray(img)); H,W,_=a.shape
    L0=stub_x
    if L0<=availL: return img, stub_x
    k=2*(1-availL/L0)
    # dest distance u from stub; source d solving u=d-k d^2/(2 L0)
    u=np.arange(0,int(np.floor(availL))+1,dtype=float)
    d=(1-np.sqrt(np.maximum(1-2*k*u/L0,0)))*L0/k
    xs=stub_x-d
    newW=int(np.ceil(W-stub_x+availL))+1
    out=np.zeros((H,newW,4))
    off=newW-(W-stub_x)  # dest x of stub
    # right part copied
    for dx in range(newW):
        dist=off-dx
        sx=stub_x-dist if dist<=0 else stub_x-np.interp(dist,u,d)
        if sx<0 or sx>W-1: continue
        i=int(np.floor(sx)); f=sx-i; j=min(i+1,W-1)
        out[:,dx]=a[:,i]*(1-f)+a[:,j]*f
    return Image.fromarray(unpremul(out)), off
def place(canvas, box, stub, ref_stub, ref_bottom, frame, label):
    x0,y0,x1,y1=box
    s=(ref_bottom-ref_stub[1])/(y1-stub[1])
    crop=src.crop((x0,y0,x1+1,y1+1)); w=round((x1+1-x0)*s); h=round((y1+1-y0)*s)
    crop=crop.resize((w,h),Image.LANCZOS)
    sx=(stub[0]-x0)*s
    availR=frame[1]-ref_stub[0]-2
    if crop.width-sx>availR:
        fl,o=taper(crop.transpose(Image.FLIP_LEFT_RIGHT),crop.width-sx,availR)
        crop=fl.transpose(Image.FLIP_LEFT_RIGHT); sx=crop.width-o
    img,sx2=taper(crop,sx,ref_stub[0]-frame[0]-2)
    px=round(ref_stub[0]-sx2); py=round(ref_stub[1]-(stub[1]-y0)*s)
    canvas.alpha_composite(img,(px,py))
    print(label,'s %.3f left %.0f->%.0f'%(s,sx,sx2),(px,py,px+img.width,py+img.height))
def stubc(xr,top): return ((xr[0]+xr[1])/2,top)
ref=Image.open(B+'body_ground.png'); g=Image.new('RGBA',ref.size,(0,0,0,0))
place(g,(159,303,562,449),stubc((416,460),310),stubc((178,236),11),135,(0,330),'idle')
place(g,(867,296,1274,449),stubc((1105,1153),302),stubc((530,586),10),134,(347,682),'crawlA')
place(g,(1571,296,2015,449),stubc((1863,1909),303),stubc((885,937),11),133,(700,1045),'crawlB')
g.save(OUT+'body_ground.png')
ref=Image.open(B+'body_hold.png'); h=Image.new('RGBA',ref.size,(0,0,0,0))
place(h,(192,529,527,671),stubc((460,511),536),stubc((233,306),13),174,(0,331),'torso')
def fitbox(canvas,box,rbox,label):
    x0,y0,x1,y1=box; rx0,ry0,rx1,ry1=rbox
    s=(rx1-rx0)/(x1+1-x0)
    crop=src.crop((x0,y0,x1+1,y1+1)); w=round((x1+1-x0)*s); hh=round((y1+1-y0)*s)
    crop=crop.resize((w,hh),Image.LANCZOS)
    py=round((ry0+ry1)/2-hh/2); canvas.alpha_composite(crop,(rx0,py)); print(label,'s %.3f'%s)
fitbox(h,(875,553,1040,657),(484,56,649,159),'upper')
fitbox(h,(1108,577,1287,657),(758,80,936,156),'fore')
h.save(OUT+'body_hold.png')
ref=Image.open(B+'body_front.png'); f=Image.new('RGBA',ref.size,(0,0,0,0))
x0,y0,x1,y1=1689,21,1916,260; rx0,ry0,rx1,ry1=5,4,302,347
s=(ry1-ry0)/(y1+1-y0); w=min(round((x1+1-x0)*s),ref.size[0]-8); hh=round((y1+1-y0)*s)
crop=src.crop((x0,y0,x1+1,y1+1)).resize((w,hh),Image.LANCZOS); f.alpha_composite(crop,(round((rx0+rx1)/2-w/2),ry0))
print('front s %.3f fx %.3f'%(s,w/((x1+1-x0)*s)))
f.save(OUT+'body_front.png')
# onion previews: mannequin magenta-tinted under ninja at 60%
for n in ['body_ground','body_hold','body_front']:
    r=Image.open(B+n+'.png'); m=Image.open(OUT+n+'.png')
    bg=Image.new('RGBA',r.size,(255,255,255,255)); rr=r.copy(); rr.putalpha(r.split()[3].point(lambda v:v*0.45)); bg.alpha_composite(rr)
    mm=m.copy(); mm.putalpha(m.split()[3].point(lambda v:v*0.7)); bg.alpha_composite(mm)
    bg.resize((r.width*2 if r.width<500 else r.width, r.height*2 if r.width<500 else r.height)).save('/tmp/claude-1000/s/399223835441/scratchpad/nb/onion_'+n+'.png')
