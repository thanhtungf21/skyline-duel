"""Cut the D1 body layer: D1 aligned on the B2 canvas minus the head (drawn on top), cropped at
FRONT_ORIGIN (395, 301) and halved like the other art/equipment/body/chuan layers."""
from PIL import Image, ImageChops, ImageFilter
body = Image.open('d1/D1-can.png').convert('RGBA')
head = Image.open('../chuan/head_front.png').convert('RGBA')
hm = Image.new('L', body.size, 0); hm.paste(head.getchannel('A').point(lambda v: 255 if v > 8 else 0), (0, 0))
keep = ImageChops.invert(hm.filter(ImageFilter.MinFilter(9)))
cut = Image.new('L', body.size, 255); cut.paste(0, (0, 0, body.width, 1100))
b = body.copy(); b.putalpha(ImageChops.multiply(ImageChops.multiply(body.getchannel('A'), keep), cut))
bb = b.getchannel('A').point(lambda v: 255 if v >= 128 else 0).getbbox()
print('body bbox', bb, 'sole', bb[3])
full = b.crop((395, 301, body.width, body.height))
full.resize((full.width // 2, full.height // 2), Image.LANCZOS).save('d1/body_front.png')
