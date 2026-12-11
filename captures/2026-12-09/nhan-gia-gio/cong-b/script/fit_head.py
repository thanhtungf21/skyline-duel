import numpy as np, sys, json
sys.path.insert(0,'/tmp/claude-1000/s/399223835441/scratchpad/nb')
from key import key
from PIL import Image
from scipy import ndimage as nd
OUT='captures/2026-12-09/nhan-gia-gio/cong-b/'
B='art/equipment/body/chuan/'
N=key('captures/2026-12-09/nhan-gia-gio/nguon/dau-model-b.png')
r,g,b=[N[...,i].astype(int) for i in range(3)]
skin=(r>200)&(g>130)&(g<225)&(b>100)&(b<200)&(r-b>35)&(N[...,3]>200)
def build(name, box, eyes, ref_eye, ref_origin, ref_tex, S_, anchor):
    x0,y0,x1,y1=box
    sub=N[y0:y1,x0:x1].copy(); sk=skin[y0:y1,x0:x1]
    lab,n=nd.label(sk)
    keep=np.zeros_like(sk)
    for ex,ey in eyes:
        # components within 60px of the eye
        ys,xs=np.ogrid[:sk.shape[0],:sk.shape[1]]
        near=(xs-(ex-x0))**2+(ys-(ey-y0))**2<70**2
        for l in np.unique(lab[near&sk]): 
            if l: keep|=lab==l
    win=nd.binary_fill_holes(nd.binary_closing(keep,iterations=6))
    win=nd.binary_dilation(win,iterations=2)&~nd.binary_erosion(sub[...,3]<128,iterations=0)
    sub[...,3]=np.where(win,0,sub[...,3])
    img=Image.fromarray(sub)
    w=round(img.width*S_); h=round(img.height*S_)
    img=img.resize((w,h),Image.LANCZOS)
    ex,ey=anchor
    # position of image top-left in mannequin texture px
    px=ref_eye[0]-(ex-x0)*S_; py=ref_eye[1]-(ey-y0)*S_
    ox,oy=int(np.floor(px)),int(np.floor(py))
    # resample shift subpixel: just round
    canvas_origin=(ref_origin[0]+2*round(px), ref_origin[1]+2*round(py))
    img.save(OUT+'hair_ninja_%s.png'%name)
    # preview over mannequin
    ref=Image.open(B+ref_tex)
    W=max(ref.width,round(px)+w)-min(0,round(px)); H=max(ref.height,round(py)+h)-min(0,round(py))
    pad=(-min(0,round(px)),-min(0,round(py)))
    for face in ([ref_tex] + (['face_side_blink.png','face_side_cry.png','face_side_sad.png'] if name=='side' else [])):
        cv=Image.new('RGBA',(W,H),(110,190,230,255))
        cv.alpha_composite(Image.open(B+face),pad); cv.alpha_composite(img,(pad[0]+round(px),pad[1]+round(py)))
        cv.save('/tmp/claude-1000/s/399223835441/scratchpad/nb/head_%s_%s.png'%(name,face.split('.')[0]))
    print(name,'size',img.size,'tex pos',(round(px),round(py)),'canvas origin',canvas_origin)
    return canvas_origin
fo=build('front',(200,110,775,775),[(422.8,594.3),(568.6,594.3)],(229.25,320.75),(395,301),'head_front.png',0.891,(494.75,594.3))
so=build('side',(930,125,1575,760),[(1461.9,577.7)],(279.35,305.7),(217,242),'head_side.png',0.839,(1360.75,589.5))
json.dump({'front_origin':fo,'side_origin':so},open(OUT+'hair_ninja_origin.json','w'))
