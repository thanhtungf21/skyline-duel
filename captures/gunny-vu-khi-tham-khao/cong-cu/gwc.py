import struct,io,sys
from PIL import Image
def load(path):
    d=open(path,'rb').read();assert d[:5]==b'GWC1\x08';o=5;secs=[]
    for s in range(8):
        n=struct.unpack_from('>H',d,o)[0];o+=2
        secs.append(struct.unpack_from('>%dh'%n,d,o));o+=2*n
    n=struct.unpack_from('>H',d,o)[0];o+=2
    reg=struct.unpack_from('>%dh'%(n*6),d,o);o+=n*12
    atlas=Image.open(io.BytesIO(d[o:])).convert('RGBA')
    return secs,reg,atlas
if __name__=='__main__':
    secs,reg,at=load(sys.argv[1])
    print(at.size,len(reg)//6,[len(s) for s in secs]);print(reg[:12])
    at.save(sys.argv[2])
