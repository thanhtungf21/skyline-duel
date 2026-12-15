"""Đọc tag SWF (CWS/FWS), liệt kê tag, trích ảnh nhúng. Dùng: swf_tags.py file.swf outdir"""
import sys, zlib, struct, io, os
from PIL import Image
NAMES={0:'End',1:'ShowFrame',2:'DefineShape',4:'PlaceObject',5:'RemoveObject',6:'DefineBits',8:'JPEGTables',9:'SetBackgroundColor',
 12:'DoAction',20:'DefineBitsLossless',21:'DefineBitsJPEG2',22:'DefineShape2',26:'PlaceObject2',28:'RemoveObject2',32:'DefineShape3',
 34:'DefineButton2',35:'DefineBitsJPEG3',36:'DefineBitsLossless2',37:'DefineEditText',39:'DefineSprite',43:'FrameLabel',69:'FileAttributes',70:'PlaceObject3',
 76:'SymbolClass',82:'DoABC',83:'DefineShape4',87:'DefineBinaryData',88:'DefineFontName'}
def rd(path):
    d=open(path,'rb').read()
    if d[:3]==b'CWS': d=d[:8]+zlib.decompress(d[8:])
    return d
def rect(d,o):
    n=d[o]>>3; bits=5+4*n; return o+(bits+7)//8
def tags(d,o,end=None):
    end=end or len(d)
    while o<end:
        h=struct.unpack_from('<H',d,o)[0]; o+=2; t=h>>6; l=h&63
        if l==63: l=struct.unpack_from('<I',d,o)[0]; o+=4
        yield t,o,l
        o+=l
        if t==0: break
def matrix(d,o):
    def sb(v,n): return 0 if n==0 else (v-(1<<n) if v&(1<<(n-1)) else v)
    bs=int.from_bytes(d[o:o+40],'big'); pos=0
    def take(n):
        nonlocal pos; v=(bs>>(320-pos-n))&((1<<n)-1); pos+=n; return v
    sx=sy=1.0; r0=r1=0.0
    if take(1):
        n=take(5); sx=sb(take(n),n)/65536; sy=sb(take(n),n)/65536
    if take(1):
        n=take(5); r0=sb(take(n),n)/65536; r1=sb(take(n),n)/65536
    n=take(5); tx=sb(take(n),n)/20; ty=sb(take(n),n)/20
    return sx,sy,r0,r1,tx,ty
if __name__=='__main__':
    p,out=sys.argv[1],sys.argv[2]; os.makedirs(out,exist_ok=True)
    d=rd(p); o=8; o=rect(d,o); fr,rate=struct.unpack_from('<HH',d,o+0)[0:2]; o+=4
    print(p,'frameRate(8.8)=',rate/256,'frames=',fr)
    from collections import Counter; c=Counter()
    for t,o2,l in tags(d,o):
        c[NAMES.get(t,t)]+=1
        if t in (20,36):
            cid,fmt,w,h=struct.unpack_from('<HBHH',d,o2); o3=o2+7
            if fmt==3: o3+=1
            raw=zlib.decompress(d[o3:o2+l])
            if fmt==5 and t==36: im=Image.frombytes('RGBA',(w,h),raw); b=im.split(); im=Image.merge('RGBA',(b[1],b[2],b[3],b[0]))
            elif fmt==5: im=Image.frombytes('RGB',(w,h),b''.join(raw[i+1:i+4] for i in range(0,len(raw),4)))
            elif fmt==3:
                n=d[o2+6]+1; step=4 if t==36 else 3; pal=raw[:n*step]; idx=raw[n*step:]; rw=(w+3)&~3
                im=Image.new('RGBA',(w,h))
                px=[]
                for y in range(h):
                    for x in range(w):
                        i=idx[y*rw+x]; e=pal[i*step:i*step+step]
                        px.append((e[0],e[1],e[2],e[3]) if t==36 else (e[0],e[1],e[2],255)) if step==4 else px.append((e[0],e[1],e[2],255))
                im.putdata(px)
            else: continue
            im.save(f'{out}/bmp{cid}.png'); print(' bitmap',cid,w,h)
        elif t in (21,35):
            cid=struct.unpack_from('<H',d,o2)[0]; blob=d[o2+2:o2+l]
            if t==35:
                alen=struct.unpack_from('<I',blob,0)[0]; jpg=blob[4:4+alen]; alpha=zlib.decompress(blob[4+alen:])
            else: jpg=blob; alpha=None
            jpg=jpg.replace(b'\xff\xd9\xff\xd8',b'')
            im=Image.open(io.BytesIO(jpg)).convert('RGBA')
            if alpha: im.putalpha(Image.frombytes('L',im.size,alpha))
            im.save(f'{out}/jpg{cid}.png'); print(' jpeg',cid,im.size)
    print(dict(c))
