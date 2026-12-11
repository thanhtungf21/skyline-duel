#!/usr/bin/env python3
"""Build the Gate B review sheets, GIFs and 4 px alpha-versus-collision evidence."""
import argparse
import json
from collections import defaultdict
from math import ceil
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFont

FIELD = (1440, 810)
COLUMN = 4
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"


def read(path):
    return json.loads(path.read_text())


def sheet(paths, target):
    images = [Image.open(path).convert("RGB") for path in paths]
    width, height = images[0].size
    page = Image.new("RGB", (width, 2 * height))
    for index, image in enumerate(images):
        page.paste(image, (0, height * index))
    page.save(target)


def gif(work, prefix, target, duration):
    sources = sorted(work.glob(f"{prefix}-*.png"))
    assert sources, prefix
    for width, colors, skip in [(640, 112, 1), (560, 96, 1), (480, 80, 2)]:
        frames = []
        for path in sources[::skip]:
            image = Image.open(path).convert("RGB").resize((width, width * 9 // 16), Image.Resampling.LANCZOS)
            frames.append(image.quantize(colors, dither=Image.Dither.NONE))
        durations = [duration * skip] * len(frames)
        durations[0] += 220
        durations[-1] += 500
        frames[0].save(target, save_all=True, append_images=frames[1:], loop=0, duration=durations, optimize=True)
        if target.stat().st_size <= 4_000_000:
            return {"frames": len(frames), "width": width, "bytes": target.stat().st_size}
    raise RuntimeError(f"GIF exceeds 4 MB: {target}")


def alpha_columns(image, hard=None):
    """Same ≥2 solid pixels for each 4 px bin as alpha_to_terrain.py."""
    rgba = Image.open(image).convert("RGBA")
    alpha = rgba.getchannel("A")
    if hard is not None:
        alpha = ImageChops.lighter(alpha, hard)
    pixels = alpha.tobytes()
    width, height = rgba.size
    return [
        bytearray(sum(a > 100 for a in pixels[y * width + x:y * width + x + COLUMN]) >= 2
                  for x in range(0, width, COLUMN))
        for y in range(height)
    ]


def law_columns(rects, layer="fore"):
    width, height = FIELD
    result = [bytearray(width // COLUMN) for _ in range(height)]
    for left, top, right, bottom in (rects[layer] if layer else rects["fore"] + rects["dead"]):
        for y in range(max(0, ceil(top - .5)), min(height, ceil(bottom - .5))):
            first = int(left) // COLUMN
            last = ceil(right / COLUMN)
            result[y][first:last] = b"\1" * (last - first)
    return result


def compare(image, model, prior=None):
    wrong = set()
    by_row = defaultdict(set)
    for y, (alpha, law) in enumerate(zip(image, model)):
        if alpha == law:
            continue
        for x, (a, b) in enumerate(zip(alpha, law)):
            if a != b and (prior is None or (x, y) not in prior):
                wrong.add((x, y))
                by_row[y].add(x)
    longest = 0
    for cols in by_row.values():
        previous = -2
        run = 0
        for x in sorted(cols):
            run = run + 1 if x == previous + 1 else 1
            longest = max(longest, run)
            previous = x
    return wrong, {
        "columns_with_any_error": len({x for x, _ in wrong}),
        "max_contiguous_columns_on_one_row": longest,
        "cells": len(wrong),
    }


def proof(work, report, path):
    alpha = alpha_columns(work / "mask-0.png")
    laws = read(work / "rects-0.json")
    hard_law = laws["dead"]
    baseline, baseline_stat = compare(alpha, law_columns(laws))
    hard_path = work.parent / "../a/lop/nen-cung.png"
    hard = Image.open(hard_path).convert("RGBA").getchannel("A")
    hard_alpha = alpha_columns(hard_path)
    combined_initial, initial_combined = compare(alpha_columns(work / "mask-0.png", hard), law_columns(laws, None))
    _, baseline_hard = compare(hard_alpha, law_columns(laws, "dead"))
    reviews = []
    for shot in [*report["shots"], *([report["supplement"]] if report["supplement"] else [])]:
        tag = shot["tag"]
        alpha = alpha_columns(work / f"mask-{tag}.png")
        laws = read(work / f"rects-{tag}.json")
        _, raw_fore = compare(alpha, law_columns(laws))
        combined = alpha_columns(work / f"mask-{tag}.png", hard)
        expected = law_columns(laws, None)
        wrong, measured = compare(combined, expected)
        _, added = compare(combined, expected, combined_initial)
        assert laws["dead"] == hard_law, f"Immutable collision changed in shot {tag}"
        shot["alpha_vs_law"] = {"combined": measured, "beyond_initial": added, "fore_alone": raw_fore}
        if tag != "phu":
            reviews.append((wrong, laws, measured))
    wrong, laws, measured = reviews[-1]
    img = Image.open(work / "terrain-render.png").convert("RGBA")
    overlay = Image.new("RGBA", img.size)
    draw = ImageDraw.Draw(overlay)
    for layer, color in [("dead", (123, 179, 255, 220)), ("fore", (78, 255, 222, 240))]:
        for left, top, right, bottom in laws[layer]:
            draw.line((int(left), round(top), int(right) - 1, round(top)), fill=color, width=1)
            draw.line((int(left), round(bottom) - 1, int(right) - 1, round(bottom) - 1), fill=(*color[:3], 130))
    for x, y in wrong:
        draw.line((x * COLUMN, y, x * COLUMN + COLUMN - 1, y), fill=(255, 44, 63, 255))
    font = ImageFont.truetype(FONT, 21)
    draw.rounded_rectangle((14, 14, 760, 78), radius=7, fill=(20, 32, 49, 245))
    draw.text((27, 20), "Va chạm sau 6 phát · xanh lục: đất · xanh lam: nền cứng", font=font, fill="#e8fbff")
    draw.text((27, 48), f"Đỏ: {measured['columns_with_any_error']} cột có lệch · dải liền lớn nhất {measured['max_contiguous_columns_on_one_row']} cột",
              font=font, fill="#ffd0d4")
    Image.alpha_composite(img, overlay).convert("RGB").save(path)
    return {"initial_combined": initial_combined, "initial_fore": baseline_stat, "initial_dead": baseline_hard}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("out", type=Path)
    args = parser.parse_args()
    out = args.out
    work = out / "work"
    for width in [960, 640]:
        sheet([work / f"01-{width}-p{i}.png" for i in [1, 2]], out / f"01-dau-tran-{width}.png")
    sheet([work / "roi-truoc.png", work / "roi-sau.png"], out / "03-roi.png")
    gifs = {name: gif(work, prefix, out / name, 80) for prefix, name in [
        ("p1", "05-ban-p1.gif"), ("p2", "05-ban-p2.gif"), ("lia", "06-parallax.gif")
    ]}
    report = read(out / "render.json")
    collision = proof(work, report, out / "04-khop-luat.png")
    bench = read(out / "physics.json")
    bench.update(report)
    uploads = [shot["patch_ms"] for shot in report["shots"] if shot.get("radius", 0) > 0]
    bench["terrain_cut_image_with_upload_submission"] = {
        "samples": len(uploads), "avg": sum(uploads) / len(uploads), "max": max(uploads)
    }
    bench.update({"collision_baseline": collision, "gifs": gifs})
    (out / "bench.json").write_text(json.dumps(bench, ensure_ascii=False, indent=2) + "\n")
    print(out, "alpha:", collision, [shot["alpha_vs_law"]["combined"] for shot in report["shots"]])


if __name__ == "__main__":
    main()
