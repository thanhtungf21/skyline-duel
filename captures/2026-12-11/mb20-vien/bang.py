import json, glob, sys
sys.path.insert(0, '/tmp/claude-1000/s/546661454161/scratchpad/vien')
from do_vien import measure, summary
from PIL import Image
d = json.load(open('captures/2026-12-11/mb20-texel-sau/texel.json'))
sizes = {}
for f in glob.glob('art/equipment/**/*.png', recursive=True) + glob.glob('art/items/illustrated/*.png'):
    w, h = Image.open(f).size; sizes.setdefault(f"{w}x{h}", []).append(f)
rows = []
for k, v in d.items():
    for f in sizes.get(k, []):
        s = summary(measure(f))
        if not s: continue
        for scene, x in v.items():
            if scene == 'min_p10': continue
            rows.append((scene, f.replace('art/equipment/', ''), s['p50'], round(x['p50'], 2), round(s['p50'] / x['p50'], 2), s['outlined']))
# item icons: drawn at 19 canvas units = 38 px at 1080p
for f in sorted(glob.glob('art/items/illustrated/*.png')):
    w, h = Image.open(f).size; s = summary(measure(f))
    if s: rows.append(('icon-19', f.replace('art/items/illustrated/', 'items/'), s['p50'], round(max(w, h) / 38, 2), round(s['p50'] / (max(w, h) / 38), 2), s['outlined']))
rows.sort(key=lambda r: (r[0], r[4]))
for r in rows: print(f"{r[0]:13} {r[1]:48} src {r[2]:3} ratio {r[3]:6} screen {r[4]:5} outl {r[5]}")
json.dump(rows, open('/tmp/claude-1000/s/546661454161/scratchpad/vien/bang.json', 'w'), ensure_ascii=False)
