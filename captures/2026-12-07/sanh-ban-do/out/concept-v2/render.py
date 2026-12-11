from PIL import Image,ImageDraw,ImageFont,ImageOps,ImageFilter
from pathlib import Path
import math
p=Path(__file__).parent
im=Image.open(p/'sanh-1920.png').convert('RGB')
# Approximate building silhouettes traced on original 1672×941 image; preview only.
items=[
 ('Sân Đấu',False,[(645,147),(995,147),(1020,420),(645,420)],(965,185)),
 ('Phòng Tập',False,[(228,244),(422,244),(570,344),(570,463),(228,463)],(520,540)),
 ('Xưởng Rèn',False,[(150,485),(397,485),(452,620),(452,708),(145,708)],(420,770)),
 ('Chợ Mây',False,[(500,535),(610,530),(800,650),(800,800),(475,800)],(750,875)),
 ('Bến Khí Cầu',True,[(1108,343),(1308,302),(1312,245),(1578,235),(1585,445),(1450,450),(1375,490),(1108,490)],(1555,265)),
 ('Tháp Vinh Danh',True,[(535,30),(568,30),(600,95),(614,275),(480,285),(480,170),(510,140)],(475,220)),
 ('Học Viện Gió',True,[(1060,43),(1260,43),(1304,290),(1050,290)],(1510,195)),
 ('Đấu Trường Đội',True,[(925,600),(1130,600),(1192,675),(1192,798),(895,798),(895,675)],(1165,885)),
 ('Hang Gió',True,[(1265,485),(1460,465),(1545,600),(1545,710),(1220,710),(1220,590)],(1500,790)),
]
def point(q):return (round(130+q[0]*1651/1672),round(80+q[1]*929/941))
mask=Image.new('L',im.size); md=ImageDraw.Draw(mask)
for name,locked,poly,anchor in items:
 if locked: md.polygon([point(q) for q in poly],fill=185)
gray=ImageOps.grayscale(im).convert('RGB'); im=Image.composite(gray,im,mask)
d=ImageDraw.Draw(im);font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',32)
def dash(points):
 points=points+[points[0]]
 for a,b in zip(points,points[1:]):
  length=math.dist(a,b)
  for i in range(0,int(length),24):
   t=i/length; u=min(i+14,length)/length
   d.line((a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t,a[0]+(b[0]-a[0])*u,a[1]+(b[1]-a[1])*u),fill='#ffe18c',width=3)
def label(name,locked,x,y):
 w=int(d.textlength(name,font=font))+30+(25 if locked else 0); h=48
 x=max(2,min(1920-w-2,x-w//2));y=max(2,min(1080-h-2,y))
 d.rounded_rectangle((x,y,x+w,y+h),radius=8,fill='#122a43',outline='#dca85c',width=3)
 tx=x+15
 if locked:
  d.arc((tx+1,y+11,tx+16,y+28),180,360,fill='#ffdf93',width=3);d.rounded_rectangle((tx,y+23,tx+17,y+37),radius=2,fill='#ffdf93');tx+=25
 d.text((tx,y+6),name,font=font,fill='white')
for name,locked,poly,anchor in items:
 dash([point(q) for q in poly]);label(name,locked,*anchor)
im.save(p/'sanh-ghi-chu.png')
for w,h in [(960,540),(640,360)]: im.resize((w,h),Image.Resampling.LANCZOS).save(p/f'sanh-{w}.png')
hover=im.copy();d=ImageDraw.Draw(hover);font2=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',28);d.rounded_rectangle((1445,590,1745,644),radius=8,fill='#122a43',outline='#dca85c',width=3);d.text((1461,600),'Sắp có · Đấu mạng',font=font2,fill='white');hover.save(p/'sanh-hover.png')
base=Image.open(p/'sanh-1920.png').convert('RGBA');overlay=Image.new('RGBA',base.size);d=ImageDraw.Draw(overlay)
for box in [(0,0,1,.09),(0,.09,.30,.17),(.90,.15,1,.80),(0,.88,1,1)]:
 d.rectangle(tuple(round(x*(1920 if i%2==0 else 1080)) for i,x in enumerate(box)),fill=(235,30,35,100),outline=(255,55,55,220),width=3)
Image.alpha_composite(base,overlay).convert('RGB').save(p/'sanh-vung-ui.png')
a=Image.open(p.parent/'concept/sanh-1920.png').resize((960,540),Image.Resampling.LANCZOS);b=Image.open(p/'sanh-1920.png').resize((960,540),Image.Resampling.LANCZOS);both=Image.new('RGB',(1920,540));both.paste(a,(0,0));both.paste(b,(960,0));both.save(p/'so-sanh-luot-1-2.png')
