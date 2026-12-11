import sys, numpy as np
from PIL import Image
from scipy import ndimage as ndi
OUT = np.array([24, 39, 72.])  # navy viền đầu
for f in sys.argv[1:]:
    im = np.array(Image.open(f).convert('RGBA')).astype(float)
    rgb, a = im[..., :3], im[..., 3]; op = a >= 128
    dt = ndi.distance_transform_edt(op)
    edge = op & (dt <= 1.5)
    ec = rgb[edge]
    dark = ec.sum(-1) < 200
    oc = np.median(ec[dark], 0) if dark.any() else np.array([0, 0, 0.])
    dist = np.sqrt(((rgb - oc) ** 2).sum(-1))
    isout = op & (dist < 45)
    dskin = ndi.distance_transform_edt(~(op & ~isout))
    w = (dt + dskin)[edge & isout & (dskin > 1)]
    # màu phủ cạnh viền: pixel không viền cách mép 3-6 px sau viền
    print(f"{f:42s} mép có viền {dark.mean():.2f} màu viền {oc.round().astype(int)} rộng p25/50/75 {np.percentile(w,[25,50,75]).round(1) if len(w) else '-'}")
