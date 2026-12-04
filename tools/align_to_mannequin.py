#!/usr/bin/env python3
"""Put an AI-edited image back onto its mannequin canvas, and clean generated sprites.

Image generators often resize the canvas or move the subject when asked to edit an image in place.
`align` finds the scale and offset that lay the edited image back over the mannequin (the base),
measured on the parts that should not have changed, and refuses when the fit is poor:

  tools/align_to_mannequin.py align EDITED.png --base B1.png --out OUT.png \
      --ignore 740,560,1060,1000 [--patch] [--preview CHECK.png]

--ignore   boxes on the base canvas where the edit is expected (the face, the hair); they are left
           out of the fit. Repeat for several boxes.
--patch    write the base with only the ignore boxes taken from the aligned edit, so the skull, ear
           and outline stay the base's own pixels and every face frame lines up exactly.
--max-error mean RGB difference allowed outside the ignore boxes (default 6); above it exit 1.

`clean` removes the faint glow generators leave around a sprite and pads the canvas:

  tools/align_to_mannequin.py clean IN.png --out OUT.png [--margin-ratio 0.5]

--margin-ratio pads with transparent pixels until every side has that share of the subject's
height (never crops, never scales).

`--self-test` checks both commands on synthetic images. PIL only.
"""
import argparse
import sys
import tempfile
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageStat

SOLID = 128
GREY = (128, 128, 128, 255)
MAX_ERROR = 6.0
HALO_RADIUS = 3


def solid_mask(image: Image.Image) -> Image.Image:
    return image.getchannel("A").point(lambda v: 255 if v >= SOLID else 0)


def clean_halo(image: Image.Image, radius: int = HALO_RADIUS) -> Image.Image:
    """Clear semi-transparent pixels farther than `radius` from the solid sprite."""
    image = image.convert("RGBA")
    near = solid_mask(image).filter(ImageFilter.MaxFilter(2 * radius + 1))
    out = image.copy()
    out.putalpha(ImageChops.multiply(image.getchannel("A"), near))
    return out


def pad_margin(image: Image.Image, ratio: float) -> Image.Image:
    """Pad with transparency so each side keeps `ratio` × subject height clear."""
    box = solid_mask(image).getbbox()
    if box is None:
        return image
    need = round((box[3] - box[1]) * ratio)
    left, top = max(0, need - box[0]), max(0, need - box[1])
    right = max(0, need - (image.width - box[2]))
    bottom = max(0, need - (image.height - box[3]))
    if not (left or top or right or bottom):
        return image
    out = Image.new("RGBA", (image.width + left + right, image.height + top + bottom))
    out.paste(image, (left, top))
    return out


def _on_grey(image: Image.Image) -> Image.Image:
    base = Image.new("RGBA", image.size, GREY)
    base.alpha_composite(image)
    return base.convert("RGB")


def _place(edit: Image.Image, size: tuple, scale: float, offset: tuple) -> Image.Image:
    width, height = max(1, round(edit.width * scale)), max(1, round(edit.height * scale))
    canvas = Image.new("RGBA", size)
    canvas.paste(edit.resize((width, height), Image.LANCZOS), (round(offset[0]), round(offset[1])))
    return canvas


def _anchor(base: Image.Image, ignore: list) -> Image.Image:
    """Where the fit is measured: around the base's subject, outside the ignore boxes."""
    mask = solid_mask(base).filter(ImageFilter.MaxFilter(9))
    draw = ImageDraw.Draw(mask)
    for box in ignore:
        draw.rectangle(box, fill=0)
    return mask


def _error(base_grey: Image.Image, placed: Image.Image, anchor: Image.Image, area: int) -> float:
    diff = ImageChops.difference(base_grey, _on_grey(placed)).convert("L")
    return ImageStat.Stat(ImageChops.multiply(diff, anchor)).sum[0] / area


def _centre(image: Image.Image) -> tuple:
    box = solid_mask(image).getbbox()
    return ((box[0] + box[2]) / 2, (box[1] + box[3]) / 2)


def align(edit: Image.Image, base: Image.Image, ignore: list) -> dict:
    """Search scale and offset coarse to fine; return the best fit and its error."""
    edit, base = edit.convert("RGBA"), base.convert("RGBA")
    edit_box, base_box = solid_mask(edit).getbbox(), solid_mask(base).getbbox()
    guess = (base_box[3] - base_box[1]) / (edit_box[3] - edit_box[1])
    best = None
    # The coarse pass works on about 100 px; then 4× finer; then full size.
    coarse = max(1, base.width // 100)
    fine = max(1, coarse // 4)
    # (downsample factor, scale span, scale step, offset span in reduced px)
    for factor, span, step, reach in ((coarse, 0.18, 0.015, 10), (fine, 0.02, 0.0025, 4),
                                      (1, 0.004, 0.0005, 2)):
        size = (base.width // factor, base.height // factor)
        small_base = base.resize(size, Image.LANCZOS)
        small_edit = edit.resize((edit.width // factor, edit.height // factor), Image.LANCZOS)
        anchor = _anchor(base, ignore).resize(size, Image.NEAREST)
        area = max(1, ImageStat.Stat(anchor).sum[0] / 255)
        # Measure only inside the anchor's bounds.
        bounds = anchor.getbbox()
        anchor = anchor.crop(bounds)
        base_grey = _on_grey(small_base).crop(bounds)
        steps = round(span / step)
        level = None
        for i in range(-steps, steps + 1):
            if best:
                # Keep the previous fit's centre in place while the scale changes.
                scale = best["scale"] * (1 + i * step)
                cx = best["offset"][0] + edit.width * best["scale"] / 2
                cy = best["offset"][1] + edit.height * best["scale"] / 2
                ox = (cx - edit.width * scale / 2) / factor
                oy = (cy - edit.height * scale / 2) / factor
            else:
                scale = guess * (1 + i * step)
                ec, bc = _centre(edit), _centre(base)
                ox, oy = (bc[0] - ec[0] * scale) / factor, (bc[1] - ec[1] * scale) / factor
            scaled = small_edit.resize((max(1, round(small_edit.width * scale)),
                                        max(1, round(small_edit.height * scale))), Image.LANCZOS)
            for dy in range(-reach, reach + 1):
                for dx in range(-reach, reach + 1):
                    offset = (round(ox) + dx, round(oy) + dy)
                    placed = Image.new("RGBA", anchor.size)
                    placed.paste(scaled, (offset[0] - bounds[0], offset[1] - bounds[1]))
                    err = _error(base_grey, placed, anchor, area)
                    if level is None or err < level["error"]:
                        level = {"scale": scale, "error": err,
                                 "offset": (offset[0] * factor, offset[1] * factor)}
        best = level
    return {"scale": best["scale"], "offset": best["offset"], "error": round(best["error"], 2)}


def patch(base: Image.Image, aligned: Image.Image, ignore: list, feather: int = 6) -> Image.Image:
    """Base pixels everywhere except the ignore boxes, which come from the aligned edit."""
    mask = Image.new("L", base.size, 0)
    draw = ImageDraw.Draw(mask)
    for box in ignore:
        draw.rectangle(box, fill=255)
    if feather:
        mask = mask.filter(ImageFilter.GaussianBlur(feather))
    return Image.composite(aligned, base.convert("RGBA"), mask)


def preview(base: Image.Image, result: Image.Image, out: Path) -> None:
    """Base, result and their difference side by side on grey."""
    diff = ImageChops.difference(_on_grey(base), _on_grey(result)).convert("L")
    diff = diff.point(lambda v: min(255, v * 4)).convert("RGB")
    sheet = Image.new("RGB", (base.width * 3, base.height), GREY[:3])
    for index, image in enumerate((_on_grey(base), _on_grey(result), diff)):
        sheet.paste(image, (index * base.width, 0))
    sheet.thumbnail((1800, 1800))
    sheet.save(out)


def parse_box(text: str) -> tuple:
    values = tuple(int(v) for v in text.split(","))
    if len(values) != 4:
        raise argparse.ArgumentTypeError("box is x0,y0,x1,y1")
    return values


def self_test() -> None:
    base = Image.new("RGBA", (400, 380))
    draw = ImageDraw.Draw(base)
    draw.ellipse((90, 80, 310, 300), fill=(250, 195, 160, 255), outline=(23, 40, 75, 255), width=8)
    draw.ellipse((120, 170, 170, 230), fill=(240, 170, 150, 255), outline=(23, 40, 75, 255), width=6)
    draw.arc((150, 100, 230, 150), 200, 320, fill=(255, 245, 235, 255), width=10)
    draw.ellipse((230, 170, 262, 215), fill=(90, 40, 20, 255))
    face = (215, 150, 285, 240)

    edited = base.copy()
    ImageDraw.Draw(edited).rectangle((228, 168, 266, 218), fill=(250, 195, 160, 255))
    ImageDraw.Draw(edited).arc((228, 180, 266, 210), 20, 160, fill=(23, 40, 75, 255), width=5)
    moved = Image.new("RGBA", (340, 330))
    moved.paste(edited.resize((340, 323), Image.LANCZOS), (0, 4))

    fit = align(moved, base, [face])
    assert abs(fit["scale"] - 400 / 340) < 0.01, fit
    assert fit["error"] < MAX_ERROR, fit
    aligned = _place(moved, base.size, fit["scale"], fit["offset"])
    result = patch(base, aligned, [face])
    assert result.getpixel((100, 190)) == base.getpixel((100, 190)), "outside face keeps base pixels"
    assert result.getpixel((246, 192))[:3] != base.getpixel((246, 192))[:3], "face comes from the edit"

    wrong = Image.new("RGBA", (340, 330))
    ImageDraw.Draw(wrong).rectangle((40, 40, 300, 200), fill=(30, 200, 60, 255))
    assert align(wrong, base, [face])["error"] > MAX_ERROR, "an unrelated image must not fit"

    glow = Image.new("RGBA", (100, 100))
    ImageDraw.Draw(glow).ellipse((5, 5, 95, 95), fill=(255, 255, 255, 20))
    ImageDraw.Draw(glow).ellipse((35, 35, 65, 65), fill=(200, 0, 0, 255))
    cleaned = clean_halo(glow)
    assert cleaned.getpixel((10, 50))[3] == 0 and cleaned.getpixel((50, 50))[3] == 255
    padded = pad_margin(cleaned, 0.5)
    box = solid_mask(padded).getbbox()
    need = (box[3] - box[1]) * 0.5
    assert box[0] >= need - 1 and box[1] >= need - 1, (padded.size, box)
    assert padded.width - box[2] >= need - 1 and padded.height - box[3] >= need - 1
    with tempfile.TemporaryDirectory() as tmp:
        preview(base, result, Path(tmp) / "p.png")
    print("align_to_mannequin self-test: PASS")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--self-test", action="store_true")
    sub = parser.add_subparsers(dest="command")
    p_align = sub.add_parser("align", help="lay an edited image back over its mannequin")
    p_align.add_argument("edit", type=Path)
    p_align.add_argument("--base", type=Path, required=True)
    p_align.add_argument("--out", type=Path, required=True)
    p_align.add_argument("--ignore", type=parse_box, action="append", default=[])
    p_align.add_argument("--patch", action="store_true")
    p_align.add_argument("--max-error", type=float, default=MAX_ERROR)
    p_align.add_argument("--preview", type=Path)
    p_clean = sub.add_parser("clean", help="remove the faint glow and pad the canvas")
    p_clean.add_argument("image", type=Path)
    p_clean.add_argument("--out", type=Path, required=True)
    p_clean.add_argument("--margin-ratio", type=float)
    args = parser.parse_args()

    if args.self_test:
        self_test()
        return 0
    if args.command == "clean":
        image = clean_halo(Image.open(args.image))
        if args.margin_ratio:
            image = pad_margin(image, args.margin_ratio)
        image.save(args.out)
        print(f"{args.out}: {image.width}×{image.height}")
        return 0
    if args.command != "align":
        parser.error("give align, clean or --self-test")

    base = Image.open(args.base).convert("RGBA")
    edit = clean_halo(Image.open(args.edit))
    fit = align(edit, base, args.ignore)
    aligned = clean_halo(_place(edit, base.size, fit["scale"], fit["offset"]))
    result = patch(base, aligned, args.ignore) if args.patch else aligned
    ok = fit["error"] <= args.max_error
    print(f"{args.edit}: {'OK' if ok else 'FAIL'} scale {fit['scale']:.4f} "
          f"offset {fit['offset']} error {fit['error']} (max {args.max_error})")
    if args.preview:
        preview(base, result, args.preview)
    if not ok:
        return 1
    result.save(args.out)
    return 0


if __name__ == "__main__":
    sys.exit(main())
