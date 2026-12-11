from PIL import Image, ImageDraw, ImageFont
from pathlib import Path
import math
p=Path(__file__).parent
im=Image.open(p/'source.png').convert('RGB').resize((1920,1080),Image.Resampling.LANCZOS)
im.save(p/'sanh-1920.png')
# Locations are measured on the generated picture, normalized to its 1672 x 941 source.
sx,sy=1920/1672,1080/941
items=[
 ('Sân Đấu',False,(645,125,1020,425),(830,110)),
 ('Phòng Tập',False,(225,235,580,467),(382,215)),
 ('Xưởng Rèn',False,(142,424,460,713),(298,445)),
 ('Chợ Mây',False,(475,524,795,803),(631,545)),
 ('Bến Khí Cầu',True,(1105,230,1590,490),(1387,212)),
 ('Tháp Vinh Danh',True,(480,30,620,288),(550,15)),
 ('Học Viện Gió',True,(1045,42,1300,300),(1173,16)),
 ('Đấu Trường Đội',True,(895,592,1195,800),(1045,572)),
 ('Hang Gió',True,(1220,450,1550,710),(1385,480)),
]
font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',25)
small=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',20)
d=ImageDraw.Draw(im)
def dashed(rect):
 x1,y1,x2,y2=rect
 for a,b,c,e in [(x1,y1,x2,y1),(x2,y1,x2,y2),(x2,y2,x1,y2),(x1,y2,x1,y1)]:
  length=math.hypot(c-a,e-b)
  for i in range(0,int(length),22):
   t=i/length; u=min(i+12,length)/length
   d.line((a+(c-a)*t,b+(e-b)*t,a+(c-a)*u,b+(e-b)*u),fill='#ffe18c',width=3)
for name,locked,rect,anchor in items:
 dashed(tuple(round(v*(sx if i%2==0 else sy)) for i,v in enumerate(rect)))
 x,y=anchor[0]*sx,anchor[1]*sy
 w=max(d.textlength(name,font=font)+30, 150 if locked else 0); h=66 if locked else 39
 x=max(4,min(1920-w-4,x-w/2)); y=max(3,min(1080-h-3,y))
 d.rounded_rectangle((x,y,x+w,y+h),radius=8,fill='#122a43',outline='#dca85c',width=3)
 d.text((x+w/2,y+7),name,font=font,fill='white',anchor='mt')
 if locked:
  # lock drawn as geometry, independent of font glyph support
  lx=x+w/2-43; ly=y+43
  d.arc((lx,ly-7,lx+12,ly+7),180,360,fill='#f7d88a',width=3)
  d.rounded_rectangle((lx,ly,lx+12,ly+10),radius=2,fill='#f7d88a')
  d.text((lx+20,ly-3),'Sắp có',font=small,fill='white')
im.save(p/'sanh-ghi-chu.png')
im.resize((960,540),Image.Resampling.LANCZOS).save(p/'sanh-960.png')
im.resize((640,360),Image.Resampling.LANCZOS).save(p/'sanh-640.png')
base=Image.open(p/'sanh-1920.png').convert('RGBA')
overlay=Image.new('RGBA',base.size)
d=ImageDraw.Draw(overlay)
for x1,y1,x2,y2 in [(0,0,.30,.17),(.35,0,.85,.08),(.90,.15,1,.80),(0,.88,1,1)]:
 d.rectangle((int(x1*1920),int(y1*1080),int(x2*1920),int(y2*1080)),fill=(235,30,35,105),outline=(255,55,55,220),width=4)
Image.alpha_composite(base,overlay).convert('RGB').save(p/'sanh-vung-ui.png')
