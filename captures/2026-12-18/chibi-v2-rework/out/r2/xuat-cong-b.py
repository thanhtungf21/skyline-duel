"""Export and check the approved R2 layers in the NV1 canvas."""
import json
from io import BytesIO
import runpy
import subprocess
import sys
from pathlib import Path

from PIL import Image, ImageChops

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[4]
A = runpy.run_path(str(HERE / "dung-concept.py"))
EXPORT = runpy.run_path(str(ROOT / "captures/2026-12-17/chibi-v2/out/nv1/cong-b/xuat-nv1.py"))
DOWN = EXPORT["DOWN"]
SIZE, STACK, SOLID, COUNT = (A[key] for key in ("SIZE", "STACK", "ALPHA", "count"))
MEASURE = A["MEASURE"]
GAME = ROOT / "art/equipment/nv1"
GAME_ORIGINS = json.loads((GAME / "layers.json").read_text())
PARTS = {
    "hair_short": ("toc-truoc",),
    "hair_bob": ("toc-sau", "toc-truoc"),
    "hat_aviator": ("non-sau", "non-truoc", "mat-na-cat-toc"),
    "glasses_round": ("kinh",),
}
HAIRS = ("nen", "hair_short", "hair_bob")


def dump(path, data):
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def move_box(box):
    x0, y0, x1, y1 = box
    return x0, y0 + DOWN, x1, y1 + DOWN


def load_layer(path, xy, mode="RGBA"):
    canvas = Image.new(mode, SIZE)
    canvas.paste(Image.open(path).convert(mode), tuple(xy))
    return canvas


def game(name):
    return load_layer(GAME / f"{name}.png", GAME_ORIGINS[name])


def exported_path(item, name):
    return HERE / item / "ingame" / f"{name}.png"


def publish(item, sex, part, origins):
    stem = f"{part}-{sex}"
    approved = HERE / item / "concept" / f"mau-{stem}.png"
    is_mask = part == "mat-na-cat-toc"
    mode = "L" if is_mask else "RGBA"
    source = Image.open(approved).convert(mode)
    assert source.size == SIZE
    assert source.crop((0, SIZE[1] - DOWN, *SIZE)).getbbox() is None
    bbox = source.getbbox() if is_mask else source.getchannel("A").getbbox()
    origin = move_box(bbox)
    origins[stem] = list(origin[:2])
    path = exported_path(item, stem)
    crop = source.crop(bbox)
    if is_mask:
        assert set(crop.getdata()) == {0, 255}
        crop = crop.convert("RGBA")
    crop.save(path)
    placed = load_layer(path, origins[stem], mode)
    recovered = Image.new(mode, SIZE)
    recovered.paste(placed.crop((0, DOWN, SIZE[0], SIZE[1])), (0, 0))
    assert recovered.tobytes() == source.tobytes(), stem
    stats = {"hop": [*origin[:2], crop.width, crop.height]}
    if not is_mask:
        # Same sampling rows as Gate A; keep the groups on the source y bands.
        buffer = BytesIO()
        recovered.save(buffer, format="PNG")
        buffer.seek(0)
        outer, inner = MEASURE["measure"](buffer)
        stats["net"] = {key: MEASURE["summary"](values) for key, values in outer.items()}
        stats["net"]["inner"] = MEASURE["summary"](inner)
    return placed, stats


def lens_check(sex, frame, lens, hairs):
    approved, metal = A["ART"]["rounds"](sex)
    assert A["ART"]["SIZE"] == lens.size
    assert EXPORT["MOVE"](approved["kinh"], DOWN).tobytes() == lens.tobytes()
    metal = SOLID(EXPORT["MOVE"](metal, DOWN))
    iris = SOLID(game(frame + "_iris"))
    covered = ImageChops.multiply(metal, iris)
    lash = Image.new("L", SIZE)
    lash.paste(A["upper_lash"](A["LAYER"](sex, "mat-trang")), (0, DOWN))
    visible = {}
    for name, (_, front) in hairs.items():
        hidden = ImageChops.lighter(metal, SOLID(front))
        visible[name] = round(100 * (1 - COUNT(ImageChops.multiply(hidden, iris)) / COUNT(iris)), 2)
    results = {
        "phan_tram_trong_con_thay": visible,
        "px_de_len_mi_tren": COUNT(ImageChops.multiply(metal, lash)),
        "px_de_len_day_trong": COUNT(covered.crop(move_box((0, 572, 1200, 620)))),
        "px_gong_trong_hai_hop_mat": sum(COUNT(metal.crop(move_box(box))) for box in A["EYES"][sex]),
    }
    assert min(visible.values()) >= 80, results
    assert results["px_de_len_mi_tren"] == results["px_de_len_day_trong"] == 0, results
    return results


def hat_check(sex, frame, parts, hairs):
    rear, front, mask = (parts[name] for name in PARTS["hat_aviator"])
    without_hair = STACK(rear, game(frame + "_pilot"), game(frame + "_head"), front)
    leak = {}
    for name, (hair_back, hair_front) in hairs.items():
        capped = STACK(rear, A["cut"](hair_back, mask), game(frame + "_pilot"),
                       game(frame + "_head"), A["cut"](hair_front, mask), front)
        delta = ImageChops.difference(without_hair, capped)
        changed = ImageChops.lighter(ImageChops.lighter(*delta.split()[:2]),
                                      ImageChops.lighter(*delta.split()[2:]))
        leak[name] = sum(changed.histogram()[1:])
    brim = SOLID(front).getbbox()[3] - 1
    brow = DOWN + A["ANCHORS"][sex][5][1]
    visible_rear = ImageChops.subtract(SOLID(rear), SOLID(game(frame + "_head")))
    front_window = sum(COUNT(SOLID(front).crop(move_box(box))) for box in A["EYES"][sex])
    rear_window = sum(COUNT(visible_rear.crop(move_box(box))) for box in A["EYES"][sex])
    eye_pixels = ImageChops.lighter(SOLID(game(frame + "_whites")), SOLID(game(frame + "_iris")))
    occluded = COUNT(ImageChops.multiply(eye_pixels, ImageChops.lighter(visible_rear, SOLID(front))))
    assert brim <= brow and occluded == 0 and not any(leak.values()), (sex, brim, occluded, leak)
    return {"y_cuoi_vanh": brim, "y_gioi_han_may": brow, "px_vao_cua_so_mat": front_window + rear_window,
            "px_vanh_vao_cua_so_mat": front_window, "px_long_non_vao_cua_so_mat_sau_khi_ghep_dau": rear_window,
            "px_che_mat_thuc": occluded, "px_toc_lo_sau_khi_cat": leak}


def app_icon(item, layers):
    art = STACK(*(layers[part] for part in PARTS[item] if part != "mat-na-cat-toc"))
    glyph = art.crop(art.getchannel("A").getbbox())
    glyph.thumbnail((176, 176), Image.Resampling.LANCZOS)
    icon = Image.new("RGBA", (192, 192))
    icon.alpha_composite(glyph, ((192 - glyph.width) // 2, (192 - glyph.height) // 2))
    icon.save(HERE / item / "ingame/icon.png")


def main():
    origins = {item: {} for item in PARTS}
    reports = {item: {} for item in PARTS}
    fit = {"canvases": {"v2": {"size": SIZE}}, "kinds": {}}
    for item in PARTS:
        (HERE / item / "ingame").mkdir(parents=True, exist_ok=True)
    for sex, frame in A["SEX"].items():
        parts = {}
        for item, names in PARTS.items():
            slot = item.split("_")[0]
            box = move_box(A["BOXES"][slot][sex])
            x0, y0, x1, y1 = box
            fit["kinds"][f"{slot}_{sex}"] = {"canvas": "v2", "frames": [[x0, y0, x1 - x0, y1 - y0]]}
            layers, report = {}, {"hop_o_xyxy": box, "lop": {}}
            for name in names:
                layers[name], report["lop"][name] = publish(item, sex, name, origins[item])
            parts[item] = layers
            pixels = SOLID(STACK(*(layers[name] for name in names if name != "mat-na-cat-toc")))
            report["px_ngoai_hop"] = COUNT(pixels) - COUNT(pixels.crop(box))
            assert report["px_ngoai_hop"] == 0, (item, sex)
            if slot == "hair":
                front = SOLID(layers["toc-truoc"])
                eyes = sum(COUNT(front.crop(move_box(eye))) for eye in A["EYES"][sex])
                assert eyes == 0, (item, sex, eyes)
                report["px_vao_cua_so_mat"] = eyes
                if item == "hair_bob":
                    rear = SOLID(layers["toc-sau"])
                    report["px_hai_lop_toc_chong_nhau"] = COUNT(ImageChops.multiply(front, rear))
                    visible = ImageChops.subtract(rear, SOLID(STACK(game(frame + "_pilot"), game(frame + "_head"))))
                    report["px_toc_sau_vao_cua_so_mat_sau_khi_ghep_dau"] = sum(
                        COUNT(visible.crop(move_box(box))) for box in A["EYES"][sex]
                    )
                    eye_pixels = SOLID(STACK(game(frame + "_whites"), game(frame + "_iris")))
                    report["px_toc_sau_che_mat_thuc"] = COUNT(ImageChops.multiply(visible, eye_pixels))
                    assert report["px_toc_sau_che_mat_thuc"] == 0, (item, sex)
                else:
                    skull = SOLID(game(frame + "_head"))
                    bare = COUNT(ImageChops.subtract(skull, front).crop(move_box((390, 200, 810, 431))))
                    assert bare == 0, (sex, bare)
                    report["px_so_ho_y225_455"] = bare
            if sex == "nam":
                app_icon(item, layers)
            reports[item][sex] = report

        empty = Image.new("RGBA", SIZE)
        hairs = {"nen": (game("female_hair_back") if sex == "nu" else empty, game(frame + "_hair"))}
        for item in HAIRS[1:]:
            hairs[item] = (parts[item].get("toc-sau", empty), parts[item]["toc-truoc"])
        reports["hat_aviator"][sex].update(hat_check(sex, frame, parts["hat_aviator"], hairs))
        report = reports["glasses_round"][sex]
        report.update(lens_check(sex, frame, parts["glasses_round"]["kinh"], hairs))

    dump(HERE / "fit-r2.json", fit)
    for item, positions in origins.items():
        out = HERE / item / "ingame"
        dump(out / "layers.json", positions)
        dump(out / "so-do.json", reports[item])
        results = []
        for sex in A["SEX"]:
            paths = [f"{name}-{sex}.png" for name in PARTS[item] if name != "mat-na-cat-toc"]
            result = subprocess.run(
                [sys.executable, str(ROOT / "tools/fit_check.py"), *paths, "--fit", "../../fit-r2.json",
                 "--kind", f"{item.split('_')[0]}_{sex}", "--layers", "layers.json"],
                cwd=out, check=True, capture_output=True, text=True,
            )
            results.append(result.stdout)
        (out / "fit-check.txt").write_text("".join(results), encoding="utf-8")


if __name__ == "__main__":
    main()
