"""Index the Godot captures and render the four-screen contact sheets."""
import json
import runpy
from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
BOARD = runpy.run_path(str(HERE.parent / "r1/dung-to.py"))
NAMES = {"hair_short": "Tóc Ngắn", "hair_bob": "Tóc Nâu cúp",
         "hat_aviator": "Mũ Phi công", "glasses_round": "Kính Tròn"}
SCREENS = {"bag": "Túi", "person": "Nhân vật", "phong": "Phòng", "shop": "Cửa hàng"}
COLS = [(sex, width) for width in (960, 640) for sex in ("nam", "nu")]
CHECKS = {
    "hair_short": (
        "Ảnh bốn màn hiện đủ lớp Tóc trước.",
        "0 px Tóc trước lọt cửa sổ mắt. Sọ y225–455 phủ kín ở hai giới.",
        "Gắn một lớp Tóc trước theo giới, trên Kính. Khi đội Mũ Phi công, áp mặt nạ trên đúng gốc của lớp tóc.",
    ),
    "hair_bob": (
        "Ảnh bốn màn chỉ hiện Tóc trước. Tờ dựng lớp có thêm khối gáy và đuôi cúp sau Áo.",
        "0 px Tóc trước lọt cửa sổ mắt. Hai lớp tóc chồng nhau 77.346 px nam và 68.070 px nữ. Sau khi ghép đầu và Áo, tóc sau giao 0 px hộp mắt ở nam và 147 px cạnh tai trong hộp mắt ở nữ. Tóc sau che 0 px lòng trắng hoặc tròng ở cả hai giới.",
        "Vẽ Tóc sau dưới Áo và Tóc trước trên Kính. Khi đội Mũ Phi công, áp cùng mặt nạ lên cả hai lớp. Khi tháo, dùng lại hai lớp tóc gốc.",
    ),
    "hat_aviator": (
        "Ảnh bốn màn chỉ hiện Nón trước, tóc giữ nguyên. Tờ dựng lớp và tờ đội/tháo có đủ Nón sau và mặt nạ.",
        "Vành tới y488 nam và y470 nữ, trên mốc mày y496 và y474. Nam có 0 px lọt hộp chữ nhật mắt. "
        "Ở nữ, 82 px viền trước và 147 px lòng mũ cạnh tai giao hộp chữ nhật. Hai lớp che 0 px lòng trắng hoặc tròng ở cả hai giới. "
        "Mặt nạ cho 0 px tóc lộ ở cả sáu phối. Mỗi ảnh ghép sau khi cắt trùng từng pixel với ảnh đội mũ không có tóc.",
        "Vẽ Nón sau trước Tóc sau, Nón trước sau Tóc trước. Áp mặt nạ theo gốc lên cả hai lớp tóc, kể cả female_hair_back "
        "ở gốc NV1 hiện hành. Trắng giữ, đen cắt, ngoài hộp mặt nạ cũng cắt. Tháo mũ thì dùng lại lớp nguyên. "
        "Hướng NV1 cần bỏ qua cờ hair_under_hat cũ của hat_aviator và tránh cắt hai lần. Mũ này để lộ Mặt, Mắt và Kính.",
    ),
    "glasses_round": (
        "Ảnh bốn màn hiện đủ lớp Kính. Tờ dựng lớp dùng tóc nền ở hai giới.",
        "Với tóc nền, Tóc Ngắn và Tóc Nâu cúp, tròng thấy 100% theo mặt nạ gọng ở cả hai giới, ngưỡng yêu cầu ≥80%. "
        "Gọng giao 0 px với mí trên và đáy tròng. Gọng nằm trong hộp chữ nhật mắt với 6.457 px nam và 11.367 px nữ theo phép đo gọng cổng A.",
        "Vẽ Kính trên mày và dưới Tóc trước. Giữ alpha tròng đã duyệt và kiểm độ đọc của hai vòng ở 640.",
    ),
}


def shots(out, width):
    height = width * 9 // 16
    tile_w, tile_h = width, height
    gap, rim, top = 18, 24, 96
    row_height = tile_h + 44
    sheet = BOARD["sheet"](rim * 2 + 2 * tile_w + gap, top + 4 * row_height,
                           f"{NAMES[out.parent.name]} · Bốn màn",
                           f"{width} × {height} mỗi ảnh · Áo Phi công · Nam (trái), nữ (phải)")
    for row, (page, label) in enumerate(SCREENS.items()):
        for col, sex in enumerate(("nam", "nu")):
            image = Image.open(out / f"{page}-{sex}-{width}.png").convert("RGBA")
            assert image.size == (tile_w, tile_h)
            x, y = rim + col * (tile_w + gap), top + row * row_height
            BOARD["label"](sheet, (x, y), f"{label} · {'Nam' if sex == 'nam' else 'Nữ'}", 17, bold=True)
            sheet.alpha_composite(image, (x, y + 28))
    sheet.save(out / f"bon-man-{width}.png")


def median(result):
    if not result.startswith("median"):
        return "—"
    return result.split()[1] + " px"


def note(item, out):
    current, check, integrate = CHECKS[item]
    lines = [f"# SD-11 · MB-22 · A4 · R2 · {NAMES[item]} · Cổng B", "",
             f"Cổng A đã duyệt ngày 2026-12-18. {current}", "",
             "## Ảnh duyệt", "",
             "- [Bốn màn 960 × 540](bon-man-960.png) · [Bốn màn 640 × 360](bon-man-640.png)",
             "- [Dựng đủ lớp 960](dung-lop.png) · [Dựng đủ lớp 640](dung-lop-640.png)",
             "- [Icon Túi và Cửa hàng 192 × 192](icon.png) lấy từ lớp nam đã duyệt.", ""]
    if item == "hat_aviator":
        lines += ["- [Đội và tháo 960](doi-thao.png) · [Đội và tháo 640](doi-thao-640.png)", ""]
    lines += ["| Màn | Nam 960 | Nữ 960 | Nam 640 | Nữ 640 |", "| --- | --- | --- | --- | --- |"]
    for page, title in SCREENS.items():
        links = [f"[PNG]({page}-{sex}-{width}.png)" for sex, width in COLS]
        lines += ["| " + " | ".join([title, *links]) + " |"]
    lines += ["", "## Lớp xuất và số đo", "",
              "Hộp bao (x, y, rộng, cao) lấy từ alpha khác 0 trên canvas NV1. Hộp mặt nạ lấy theo vùng trắng. "
              "Đo trung vị nét bằng measure_line_width.py trên lớp dựng lại từ PNG xuất, dịch ngược 25 px để quét đúng các hàng cổng A.", "",
              "| PNG | Hộp bao | Viền vùng đầu | Viền vùng dưới y720 nguồn | Nét trong |",
              "| --- | --- | ---: | ---: | ---: |"]
    report = json.loads((out / "so-do.json").read_text(encoding="utf-8"))
    for sex, frame in report.items():
        for part, stats in frame["lop"].items():
            file = f"{part}-{sex}.png"
            line = [f"[{file}]({file})", str(tuple(stats["hop"]))]
            line.extend(median(stats.get("net", {}).get(band, "")) for band in ("head", "body", "inner"))
            lines += ["| " + " | ".join(line) + " |"]
    if item == "glasses_round":
        lines += ["", "Bề dày gọng vuông góc đường cong là 18 px. Lát ngang đo ra trung vị trong bảng."]
    lines += ["", "## Kiểm sau xuất", "",
              f"0 px ngoài hộp ở cả hai giới theo alpha ≥128. {check}", "",
              "Bộ cấu hình fit NV1 của game có các kind của Áo. Lần này dùng kind cục bộ từ hộp sau dịch trong [fit-r2.json](../../fit-r2.json).", "",
              "```text", (out / "fit-check.txt").read_text().strip(), "```", "",
              "[Gốc lớp](layers.json) · [Số đo](so-do.json)", "",
              "## So với concept và tích hợp", "",
              "Khôi phục từ PNG và gốc xuất rồi dịch ngược cho kết quả khớp từng pixel cổng A. Hướng A hạ cụm đầu 25 px. "
              "Ảnh cổng B dùng Áo Phi công đang chạy trong Godot.", "",
              f"{current} {integrate}", ""]
    (out / "GHI-CHU-INGAME.md").write_text("\n".join(lines), encoding="utf-8")


if __name__ == "__main__":
    for id_ in NAMES:
        directory = HERE / id_ / "ingame"
        for w in (960, 640):
            shots(directory, w)
        note(id_, directory)
