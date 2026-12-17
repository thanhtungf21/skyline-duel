"""Lưới tọa độ nguồn cho bước đọc mốc thủ công NV0b."""
from pathlib import Path
from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parent


def make(pattern, file, sw, sh, columns=4, spacing=100):
    paths = sorted((OUT / 'nguon').glob(pattern))
    can = Image.new('RGB', (sw*columns, sh*((len(paths)+columns-1)//columns)), '#d7e1ec')
    for i, path in enumerate(paths):
        art = Image.open(path).convert('RGBA')
        s = min((sw-36)/art.width, (sh-43)/art.height)
        thumb = art.resize((round(art.width*s),round(art.height*s)))
        x, y = i%columns*sw+30, i//columns*sh+36
        can.paste(thumb,(x,y),thumb)
        d = ImageDraw.Draw(can)
        d.text((x-19,y-32),path.stem,fill='black')
        for n in range(0,art.height,spacing):
            v=y+round(n*s)
            d.line((x,v,x+thumb.width,v),fill='#758c9b')
            d.text((x-28,v-5),str(n),fill='black')
        for n in range(spacing,art.width,spacing):
            v=x+round(n*s)
            d.line((v,y,v,y+thumb.height),fill='#758c9b')
            if spacing*s>24:
                d.text((v-9,y-14),str(n),fill='black')
    can.save(OUT / file)


make('chinh-dien-*.png','kiem-moc-chinh-dien.png',340,535)
make('dau-ngang-*.png','kiem-moc-dau-ngang.png',390,405)
make('*-nu.png','kiem-moc-nu.png',390,410)
make('*-nam.png','kiem-moc-nam.png',390,410)
make('dang-tran-*.png','kiem-moc-tran.png',1150,408,1)
