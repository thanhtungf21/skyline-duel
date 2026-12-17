"""Đo V2, V2.5 và V25c bằng cùng hàm HSV của C0b."""

import importlib.util
from pathlib import Path

OUT = Path(__file__).resolve().parent
C0B = OUT.with_name("c0b")
C0 = OUT.with_name("c0")

spec = importlib.util.spec_from_file_location("c0b_measure", C0B / "do-so.py")
c0b = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c0b)


def main():
    lines = [
        "SD-02 · C0c · Đo HSV trên pixel alpha ≥ 128",
        "Vàng: H 0,09–0,16, S > 0,5, V > 0,55. Tối: V < 0,25.",
        "Bão hòa trung vị bỏ pixel tối. Chỉ số vàng đếm theo màu, kể cả ánh lửa.",
        "Nền V2 là nền hiện tại. V25c dùng lại đúng ảnh nền V2.5.",
        "",
        f"{'Hạng mục':<13} {'Mức':<8} {'Pixel':>10} {'Vàng':>8} {'Tối':>8} {'S trung vị':>12}",
    ]
    for name, stem in (("Sân Đấu", "cong-trinh-sandau"), ("Xưởng Rèn", "cong-trinh-xuongren"),
                       ("HUD", "hud-dai"), ("Nền đảo", "nen-dao")):
        paths = [C0 / f"{stem}-V2.png", C0B / f"{stem}-V25.png", OUT / f"{stem}-V25c.png"]
        if stem == "nen-dao":
            paths = [C0B / "nen-dao-hien-tai.png", C0B / "nen-dao-V25.png", C0B / "nen-dao-V25.png"]
        for level, path in zip(("V2", "V2.5", "V25c"), paths):
            area, gold, dark, saturation = c0b.measure(path)
            lines.append(f"{name:<13} {level:<8} {area:>10,d} {gold:>8.2%} {dark:>8.2%} {saturation:>12.2%}")
    (OUT / "do-so.txt").write_text("\n".join(lines) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
