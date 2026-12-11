#!/usr/bin/env python3
"""SD-09 map gốc: ảnh đất PNG có alpha -> cột Rect2 4 px cho MatchRules (brief mục 3, D2).

Ảnh đất là nguồn duy nhất cho hình và va chạm. Pixel alpha > 100 là đất (cùng ngưỡng cơ chế
với các game cùng thể loại). Công cụ chỉ đọc ảnh của Skyline Duel.

  python3 alpha_to_terrain.py dat.png [--hard nen-cung.png] --out terrain.json
         [--preview kiem.png] [--block chan.json] [--spawn 200,1240]

terrain.json: {"size": [w, h], "fore": [[x, y, w, h], ...], "dead": [...], "report": {...}}
"fore" là đất khoét được, "dead" là đất bất hoại (cùng khóa mà tools/captures/sd09_ddtank_bench.gd đọc).
chan.json (tùy chọn): {"walls": [[x0, x1], ...]} là các khoảng x có ý chặn đi bộ, không báo lỗi bậc.
Kết quả tất định: cùng ảnh cho cùng terrain.json.
"""
import argparse
import json
import sys
from collections import deque

from PIL import Image, ImageDraw

ALPHA_SOLID = 100
COLUMN = 4
MAX_CLIMB = 7
MIN_GAP = 20
MIN_BLOB = 16  # px: đảo đất hoặc lỗ hổng nhỏ hơn 4 x 4 px coi là mép lem


def load_mask(path, size=None):
    im = Image.open(path).convert("RGBA")
    if size and im.size != tuple(size):
        sys.exit(f"{path}: cỡ {im.size} khác {tuple(size)}")
    w, h = im.size
    alpha = im.getchannel("A").tobytes()
    return w, h, bytearray(1 if a > ALPHA_SOLID else 0 for a in alpha)


def clean(mask, w, h):
    """Bỏ đảo đất và lấp lỗ nhỏ hơn MIN_BLOB pixel (4-liên thông). Trả về số đảo, số lỗ đã sửa."""
    fixed = [0, 0]
    for value, slot in ((1, 0), (0, 1)):
        seen = bytearray(w * h)
        for start in range(w * h):
            if seen[start] or mask[start] != value:
                continue
            comp = [start]
            seen[start] = 1
            queue = deque([start])
            touches_edge = False
            while queue:
                i = queue.popleft()
                x, y = i % w, i // w
                if x == 0 or y == 0 or x == w - 1 or y == h - 1:
                    touches_edge = True
                for j in (i - 1 if x else -1, i + 1 if x < w - 1 else -1, i - w, i + w):
                    if 0 <= j < w * h and not seen[j] and mask[j] == value:
                        seen[j] = 1
                        comp.append(j)
                        queue.append(j)
            # Khoảng trống chạm mép ảnh là trời, không phải lỗ.
            if len(comp) < MIN_BLOB and not (value == 0 and touches_edge):
                for i in comp:
                    mask[i] = 1 - value
                fixed[slot] += 1
    return fixed


def column_runs(mask, w, h):
    """Mỗi cột 4 px: hàng là đất khi ít nhất 2 trong 4 pixel là đất. Trả về {x0: [(y0, y1), ...]}."""
    runs = {}
    for x0 in range(0, w, COLUMN):
        cols = range(x0, min(w, x0 + COLUMN))
        need = (len(cols) + 1) // 2
        segs, start = [], None
        for y in range(h):
            solid = sum(mask[y * w + x] for x in cols) >= need
            if solid and start is None:
                start = y
            elif not solid and start is not None:
                segs.append((start, y))
                start = None
        if start is not None:
            segs.append((start, h))
        runs[x0] = segs
    return runs


def islands(fore, dead, w, h):
    """Nhóm các đoạn đất liên thông qua cột kề nhau. Nhóm không chạm đất bất hoại hay đáy ảnh là đảo trôi."""
    nodes = []
    for kind, runs in (("fore", fore), ("dead", dead)):
        for x0, segs in runs.items():
            for y0, y1 in segs:
                nodes.append((x0, y0, y1, kind))
    by_col = {}
    for i, (x0, y0, y1, _) in enumerate(nodes):
        by_col.setdefault(x0, []).append(i)
    parent = list(range(len(nodes)))

    def find(i):
        while parent[i] != i:
            parent[i] = parent[parent[i]]
            i = parent[i]
        return i

    for i, (x0, y0, y1, _) in enumerate(nodes):
        for x1 in (x0, x0 + COLUMN):
            for j in by_col.get(x1, []):
                if j <= i and x1 == x0:
                    continue
                a, b = nodes[j][1], nodes[j][2]
                if a <= y1 and y0 <= b:  # chạm hoặc chồng theo phương đứng
                    parent[find(i)] = find(j)
    groups = {}
    for i in range(len(nodes)):
        groups.setdefault(find(i), []).append(i)
    floating = []
    for members in groups.values():
        anchored = any(nodes[i][3] == "dead" or nodes[i][2] >= h for i in members)
        if not anchored:
            xs = [nodes[i][0] for i in members]
            ys = [nodes[i][1] for i in members]
            floating.append([min(xs), min(ys), max(xs) + COLUMN - min(xs), max(nodes[i][2] for i in members) - min(ys)])
    return sorted(floating)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("dat")
    ap.add_argument("--hard")
    ap.add_argument("--out", required=True)
    ap.add_argument("--preview")
    ap.add_argument("--block")
    ap.add_argument("--spawn", help="x hai điểm đứng, ví dụ 200,1240")
    args = ap.parse_args()

    w, h, fore_mask = load_mask(args.dat)
    fixed = clean(fore_mask, w, h)
    if args.hard:
        _, _, dead_mask = load_mask(args.hard, (w, h))
        f2 = clean(dead_mask, w, h)
        fixed = [fixed[0] + f2[0], fixed[1] + f2[1]]
        for i in range(w * h):  # chồng nhau thì phần bất hoại thắng
            if dead_mask[i]:
                fore_mask[i] = 0
    else:
        dead_mask = bytearray(w * h)
    fore = column_runs(fore_mask, w, h)
    dead = column_runs(dead_mask, w, h)
    walls = json.load(open(args.block))["walls"] if args.block else []

    def rects(runs):
        return [[x0, y0, min(COLUMN, w - x0), y1 - y0] for x0 in sorted(runs) for y0, y1 in runs[x0]]

    # Mặt trên cùng mỗi cột (đất nào cũng tính), INF khi cột trống tới đáy.
    tops = {}
    for x0 in range(0, w, COLUMN):
        ys = [s[0] for s in fore[x0] + dead[x0]]
        tops[x0] = min(ys) if ys else None
    steps, gaps = [], []
    run_start = None
    for x0 in range(0, w, COLUMN):
        if tops[x0] is None:
            run_start = x0 if run_start is None else run_start
            continue
        if run_start is not None:
            gaps.append([run_start, x0 - run_start])
            run_start = None
        prev = x0 - COLUMN
        if prev >= 0 and tops.get(prev) is not None:
            rise = abs(tops[x0] - tops[prev])
            in_wall = any(a <= x0 <= b for a, b in walls)
            if rise > MAX_CLIMB and not in_wall:
                steps.append([x0, min(tops[x0], tops[prev]), rise])
    if run_start is not None:
        gaps.append([run_start, w - run_start])
    narrow = [g for g in gaps if g[1] < MIN_GAP and 0 < g[0] and g[0] + g[1] < w]
    floating = islands(fore, dead, w, h)

    spawns = []
    if args.spawn:
        for x in (float(v) for v in args.spawn.split(",")):
            x0 = int(x // COLUMN * COLUMN)
            spawns.append([x, tops.get(x0)])

    report = {
        "rects_fore": sum(len(s) for s in fore.values()),
        "rects_dead": sum(len(s) for s in dead.values()),
        "cleaned_islands": fixed[0], "filled_holes": fixed[1],
        "gaps": gaps, "steps_over_7": steps, "narrow_gaps": narrow, "floating": floating,
        "spawns": spawns, "errors": len(steps) + len(narrow) + len(floating),
    }
    out = {"size": [w, h], "fore": rects(fore), "dead": rects(dead), "report": report}
    with open(args.out, "w") as f:
        json.dump(out, f, separators=(",", ":"))
    print(json.dumps(report, ensure_ascii=False))

    if args.preview:
        im = Image.new("RGB", (w, h), (232, 238, 250))
        d = ImageDraw.Draw(im)
        for x, y, cw, ch in out["dead"]:
            d.rectangle([x, y, x + cw - 1, y + ch - 1], fill=(120, 128, 150))
        for i, (x, y, cw, ch) in enumerate(out["fore"]):
            d.rectangle([x, y, x + cw - 1, y + ch - 1], fill=(222, 150, 70) if (x // COLUMN) % 2 else (205, 135, 60))
        for x, gw in gaps:
            d.rectangle([x, 0, x + gw - 1, h - 1], outline=(220, 40, 60))
        for x, y, rise in steps:
            d.ellipse([x - 6, y - 6, x + 6, y + 6], outline=(255, 0, 0), width=2)
        for x, y, fw, fh in floating:
            d.rectangle([x, y, x + fw, y + fh], outline=(255, 0, 255), width=2)
        im.save(args.preview)


if __name__ == "__main__":
    main()
