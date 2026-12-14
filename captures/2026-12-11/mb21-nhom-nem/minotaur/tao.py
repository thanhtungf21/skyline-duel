"""Tạo 3 bản script chụp MB-21 (V1/V2/V3) với Búa Minotaur thay Lu Gạch. Chỉ để xem dáng, không đo."""
import re, shutil
from pathlib import Path
HERE = Path(__file__).resolve().parent
OUT = HERE.parent / "out"
for v, src in [("v1", "b"), ("v2", "b2"), ("v3", "b3")]:
    s = (OUT / src / "sd11_mb21_nhom_nem.gd").read_text(encoding="utf-8")
    s = s.replace('"weapon_brick"', '"weapon_minotaur"').replace('const WEAPON := "brick"', 'const WEAPON := "minotaur"')
    proj = re.compile(r'\t\t\tvar sprite_id := "jar" if pow_shot else "brick"\n.*?\n\t\t\tWEAPON_ART\._brick_sprite\(.*?\n.*?\n', re.S)
    s, n = proj.subn('\t\t\tWEAPON_ART.minotaur_shot(self, _vec(snapshot.p), velocity, pow_shot, false,\n'
                     '\t\t\t\tfloat(snapshot.age) * 12.0, false)\n', s)
    assert n == 1, (v, "proj")
    held = '\t\tif held and mode in ["scene", "figure", "held"]:\n'
    assert s.count(held) == 1, (v, "held")
    s = s.replace(held, '\t\tvar late: bool = hand.get("over_head", false) and str(row.id).begins_with("nem_lay_da")\n'
                        '\t\tif held and not late and mode in ["scene", "figure", "held"]:\n')
    import re as _re
    m = [x for x in _re.finditer(r'^\t+STYLE\.draw_head\(self, .*\n', s, _re.M)]
    assert len(m) == 1, (v, "head")
    head = m[0].group(0)
    s = s.replace(head, head + '\t\tif held and late and mode in ["scene", "figure", "held"]:\n'
                  '\t\t\tHAND.draw_held(self, actor, HAND.held_art(WEAPON, hand, pow_shot), hand, row,\n'
                  '\t\t\t\tfloat(row.travel), Color.WHITE)\n')
    (HERE / f"{v}.gd").write_text(s, encoding="utf-8")
    dst = HERE / v
    dst.mkdir(exist_ok=True)
    shutil.copy(OUT / src / "nhom.json", dst / "nhom.json")
    shutil.copytree(OUT / src / "sprite", dst / "sprite", dirs_exist_ok=True)
    print(v, "ok")


# Chế độ rút gọn (MB21_SLIM=1): chỉ ghế 0, góc 45°, chỉ ảnh cận; bỏ cỡ 960/640, mặt nạ đo, manifest đo.
for v in ["v1", "v2", "v3"]:
    p = HERE / f"{v}.gd"
    s = p.read_text(encoding="utf-8")
    s = s.replace("var output: String\n", 'var output: String\nvar slim := OS.get_environment("MB21_SLIM") == "1"\n', 1)
    for a, b in [("\tfor seat in range(2):\n", "\tfor seat in ([0] if slim else [0, 1]):\n"),
                 ("\t\tfor angle in [20.0, 45.0, 70.0]:\n", "\t\tfor angle in ([45.0] if slim else [20.0, 45.0, 70.0]):\n"),
                 ("\tvar probes := []\n", "\tif slim:\n\t\treturn true\n\tvar probes := []\n")]:
        assert s.count(a) == 1, (v, a)
        s = s.replace(a, b)
    a = "\t\tfor size: Vector2i in SIZES:\n\t\t\t_configure(size, float(size.x) / full_view.size.x"
    assert s.count(a) == 1, (v, "sizes")
    s = s.replace(a, "\t\tfor size: Vector2i in ([] if slim else SIZES):\n\t\t\t_configure(size, float(size.x) / full_view.size.x")
    p.write_text(s, encoding="utf-8")
    print(v, "slim ok")
