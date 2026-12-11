from PIL import Image,ImageFilter,ImageDraw
from pathlib import Path
p=Path(__file__).parent
old=Image.open(p.parent/'concept/source.png').convert('RGB'); edit=Image.open(p/'team-edit.png').convert('RGB').resize(old.size)
m=Image.new('L',old.size);ImageDraw.Draw(m).rectangle((895,635,1185,785),fill=255);m=m.filter(ImageFilter.GaussianBlur(7));old.paste(edit,(0,0),m)
a=old.resize((1651,929),Image.Resampling.LANCZOS); w,h=a.size
mask=Image.new('L',(w,h),0)
md=ImageDraw.Draw(mask)
for i in range(90): md.rectangle((i,i,w-1-i,h-1-i),outline=round(i/90*255))
md.rectangle((90,90,w-91,h-91),fill=255)
# Preserve all foreground structures and island while merging only surrounding sky.
d=ImageDraw.Draw(mask);d.polygon([(20,350),(210,250),(320,190),(450,120),(490,5),(570,5),(600,100),(900,80),(1030,5),(1290,15),(1410,160),(1640,190),(1640,780),(1450,870),(350,915),(30,800)],fill=255)
mask=mask.filter(ImageFilter.GaussianBlur(10));bg=Image.open(p/'sky.png').convert('RGB').resize((1920,1080),Image.Resampling.LANCZOS);bg.paste(a,(130,80),mask);bg.save(p/'sanh-1920.png')
