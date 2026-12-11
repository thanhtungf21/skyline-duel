import numpy as np
from PIL import Image
from scipy import ndimage as nd
def key(path):
    a=np.asarray(Image.open(path).convert('RGB')).astype(float)
    r,g,b=a[...,0],a[...,1],a[...,2]
    green=g-np.maximum(r,b)          # >0 for green
    alpha=np.clip(1-(green-40)/90,0,1)  # green>=130 -> 0, <=40 -> 1
    # despill
    m=np.maximum(r,b)
    g2=np.where(g>m,m+ (g-m)*0.0,g)
    out=np.dstack([r,g2,b,alpha*255]).clip(0,255).astype(np.uint8)
    return out
def comps(rgba,minarea=2000):
    m=rgba[...,3]>128
    m=nd.binary_closing(m,iterations=2)
    lab,n=nd.label(m)
    sl=nd.find_objects(lab)
    res=[]
    for i,s in enumerate(sl):
        area=(lab[s]==i+1).sum()
        if area>=minarea: res.append((s[1].start,s[0].start,s[1].stop,s[0].stop,area,i+1))
    return lab,res
if __name__=='__main__':
    import sys
    for p in sys.argv[1:]:
        k=key(p); lab,res=comps(k)
        print(p)
        for r in sorted(res,key=lambda r:(r[1]//200,r[0])): print('  ',r)
