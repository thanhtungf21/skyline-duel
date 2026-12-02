#!/usr/bin/env python3
"""Mô phỏng cân bằng chỉ số SD-10 (Tấn công, Phòng thủ, Hộ giáp, Nhanh nhẹn, May mắn).

Mô hình trừu tượng, không chạy quỹ đạo đạn: mỗi loạt bắn trúng với xác suất `acc`,
trúng thì hệ số khoảng cách ngẫu nhiên trong [FALLOFF_MIN, 1]. Các viên của +1/+2 bay
cùng quỹ đạo nên trúng hoặc trượt cùng nhau. Thứ tự lượt theo Delay của SD-08.
Công thức và hằng số theo docs/plan/sd-10-stats.md.

Chạy: python3 -I tools/sim_stats_balance.py [--matches N] [--seed S]
"""
import argparse
import math
import random

BASE_HP = 1000
BASE_STAMINA = 240
FALLOFF_MIN = 0.6
MAX_TURNS = 60  # giới hạn an toàn; trận còn dang dở thì xử theo % HP

PRESETS = {
    "Mặc định": dict(damage=220, armor=0, attack=0, defence=0, agility=0, luck=0),
    "Cân bằng": dict(damage=220, armor=100, attack=150, defence=150, agility=150, luck=150),
    "Công": dict(damage=220, armor=50, attack=300, defence=50, agility=50, luck=250),
    "Nhanh": dict(damage=220, armor=100, attack=100, defence=100, agility=350, luck=50),
    "Thủ": dict(damage=220, armor=250, attack=50, defence=300, agility=50, luck=50),
}

# Đạo cụ theo SD-07: (thể lực, số viên, hệ số mỗi viên)
POLICIES = {
    "thường": (0, 1, 1.0),
    "+1": (70, 2, 0.9),
    "+2": (130, 3, 0.6),
}


class Consts:
    def __init__(self, **kw):
        self.attack_per_point = 0.001
        self.armor_k = 500.0
        self.defence_k = 600.0
        self.cap = 0.95
        self.crit_cap = 0.75
        self.crit_k = 800.0
        self.crit_base = 0.5
        self.crit_per_luck = 0.0003
        self.hp_per_defence = 10
        self.agility_per_stamina = 30
        self.shot_delay = 110.0
        self.agility_delay_share = 0.75
        self.agility_delay_k = 1200.0
        self.k = 1.0  # Delay mỗi điểm thể lực đã tiêu
        self.attack_delay_div = 0.0  # 0 = Tấn công không tăng Delay (G20)
        self.crit = True
        self.delay = True  # False = xen kẽ cố định như hiện tại
        self.second_offset = 0  # Delay bù cho người đi sau (SECOND_OFFSET)
        self.def_simple_k = 0.0  # > 0: Phòng thủ một lớp K/(K + DEF) như thiết kế đã duyệt, bỏ Hộ giáp
        self.rage = False  # mô phỏng Nộ: 4 HP mất = 1 điểm, +5 mỗi lần nhả, đầy 100 thì bật ×1,2
        self.second_rage = 0  # Nộ khởi đầu cho người đi sau (G22)
        self.max_turns = MAX_TURNS
        self.first_shot_scale = 1.0  # hệ số sát thương loạt đầu tiên của người mở trận
        self.second_hp = 0  # HP cộng thêm cho người đi sau
        for key, value in kw.items():
            setattr(self, key, value)


def max_hp(s, c):
    return BASE_HP + (s["defence"] // c.hp_per_defence if c.hp_per_defence else 0)


def stamina(s, c):
    return BASE_STAMINA + s["agility"] // c.agility_per_stamina


def mitigation(att, tgt, c):
    if c.def_simple_k:
        return 1 - c.def_simple_k / (c.def_simple_k + tgt["defence"])
    a = c.cap * tgt["armor"] / (c.armor_k + tgt["armor"])
    pt = max(0, tgt["defence"] - att["luck"])
    d = c.cap * pt / (c.defence_k + pt)
    return a + d - a * d


def hit_damage(att, tgt, c):
    """Sát thương trúng thẳng một viên, chưa chí mạng, chưa đạo cụ."""
    return att["damage"] * (1 + att["attack"] * c.attack_per_point) * (1 - mitigation(att, tgt, c))


def crit_chance(att, c):
    return c.crit_cap * att["luck"] / (c.crit_k + att["luck"]) if c.crit else 0.0


def crit_bonus(att, c):
    return c.crit_base + att["luck"] * c.crit_per_luck


def turn_delay(s, spent, c):
    base = c.shot_delay * (1 - c.agility_delay_share * s["agility"] / (s["agility"] + c.agility_delay_k))
    extra = s["attack"] / c.attack_delay_div if c.attack_delay_div else 0.0
    return round(base + c.k * spent + extra)


def best_policy(s, c, wanted):
    """Đạo cụ đắt nhất trong danh sách mà thể lực cho phép."""
    budget = stamina(s, c)
    for name in wanted:
        if POLICIES[name][0] <= budget:
            return POLICIES[name]
    return POLICIES["thường"]


def play(a, b, acc, c, rng, policies=(("thường",), ("thường",))):
    """Trả về 0 nếu A thắng, 1 nếu B thắng, -1 nếu hòa; kèm số lượt."""
    stats = (a, b)
    hp = [s_.get("max_hp", max_hp(s_, c)) for s_ in (a, b)]
    delay = [0, 0]
    if a["agility"] != b["agility"]:
        active = 0 if a["agility"] > b["agility"] else 1
    else:
        active = rng.randrange(2)
    first = active
    hp[1 - first] += c.second_hp
    full = list(hp)
    delay[1 - first] -= c.second_offset
    rage = [0, 0]
    rage[1 - first] = c.second_rage
    for turn in range(1, c.max_turns + 1):
        att, tgt = stats[active], stats[1 - active]
        cost, rounds, scale = best_policy(att, c, policies[active])
        rage_scale = 1.0
        if c.rage:
            if rage[active] >= 100:
                rage_scale = 1.2
                rage[active] = 0
            rage[active] = min(100, rage[active] + 5)
        if rng.random() < acc[active]:
            fall = rng.uniform(FALLOFF_MIN, 1.0)
            base = hit_damage(att, tgt, c) * fall * scale * rage_scale
            if turn == 1 and a["agility"] == b["agility"]:
                base *= c.first_shot_scale  # G22: chỉ khi Nhanh nhẹn bằng nhau
            total = 0
            for _ in range(rounds):
                dmg = base
                if rng.random() < crit_chance(att, c):
                    dmg += base * crit_bonus(att, c)
                total += round(dmg)
            lost = min(hp[1 - active], total)
            hp[1 - active] -= lost
            if c.rage:
                rage[1 - active] = min(100, rage[1 - active] + lost // 4)
            if hp[1 - active] == 0:
                return active, turn, first
        if c.delay:
            delay[active] += turn_delay(att, cost, c)
            other = 1 - active
            active = other if delay[other] <= delay[active] else active
            low = min(delay)
            delay = [d - low for d in delay]
        else:
            active = 1 - active
    ra, rb = hp[0] / full[0], hp[1] / full[1]
    return (0 if ra > rb else 1 if rb > ra else -1), c.max_turns, first


def win_rate(a, b, acc, c, n, seed, policies=(("thường",), ("thường",))):
    rng = random.Random(seed)
    wins = draws = turns = first_wins = 0
    for _ in range(n):
        w, t, first = play(a, b, acc, c, rng, policies)
        turns += t
        if w == 0:
            wins += 1
        elif w == -1:
            draws += 1
        if w == first:
            first_wins += 1
    return wins / n, draws / n, turns / n, first_wins / n


def scaled(s, factor):
    return {k: (v if k == "damage" else round(v * factor)) for k, v in s.items()}


def table(headers, rows):
    out = ["| " + " | ".join(headers) + " |", "|" + " --- |" * len(headers)]
    out += ["| " + " | ".join(str(x) for x in r) + " |" for r in rows]
    return "\n".join(out)


def pct(x):
    return f"{x * 100:.1f}%"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--matches", type=int, default=20000)
    ap.add_argument("--seed", type=int, default=20261202)
    ap.add_argument("--acc", type=float, default=0.6)
    args = ap.parse_args()
    n, seed, acc = args.matches, args.seed, args.acc
    names = list(PRESETS)
    base = Consts()
    tuned_kw = dict(armor_k=800.0, defence_k=900.0, attack_per_point=0.0012,
                    agility_delay_k=600.0, crit_k=400.0, crit_base=0.7)
    tuned = Consts(**tuned_kw)
    print_consts = ", ".join(f"{k} = {v:g}" for k, v in tuned_kw.items())

    print(f"# Mô phỏng chỉ số SD-10\n\n{n} trận mỗi ô, seed {seed}, tỷ lệ trúng {acc}, "
          f"hệ số khoảng cách {FALLOFF_MIN}–1, Delay SD-08 với k = 1 trừ khi ghi khác.\n")
    print(f"Hằng số chỉnh: {print_consts}.\n")

    for label, c in (("Hằng số thử", base), ("Hằng số chỉnh", tuned)):
        print(f"## 1. Trúng thẳng và số phát để hạ ({label})\n")
        rows = []
        for an in names:
            row = [an]
            for tn in names:
                d = hit_damage(PRESETS[an], PRESETS[tn], c)
                row.append(f"{round(d)} · {math.ceil(max_hp(PRESETS[tn], c) / d)}")
            rows.append(row)
        print("Ô = sát thương trúng thẳng · số phát trúng thẳng để hạ (không chí mạng). Hàng là người bắn.\n")
        print(table(["Bắn \\ Nhận"] + names, rows) + "\n")

        print(f"## 2. Tỷ lệ thắng của hàng trước cột, chỉ bắn thường ({label})\n")
        rows = []
        for an in names:
            row = [an]
            for bn in names:
                w, d, _, _ = win_rate(PRESETS[an], PRESETS[bn], (acc, acc), c, n, seed)
                row.append(pct(w + d / 2))
            rows.append(row)
        print(table(["Hàng \\ Cột"] + names, rows) + "\n")

    print("## 3. Lợi thế người đi trước (đấu gương, Mặc định, chỉ bắn thường)\n")
    rows = []
    d0 = PRESETS["Mặc định"]
    cases = (("Xen kẽ cố định (hiện tại)", dict(delay=False)), ("Delay, SECOND_OFFSET = 0", {}),
             ("Delay, SECOND_OFFSET = 55", dict(second_offset=55)),
             ("Delay, SECOND_OFFSET = 110", dict(second_offset=110)))
    for label, kw in cases:
        row = [label]
        for a in (0.4, 0.6, 0.8):
            _, _, _, f = win_rate(d0, d0, (a, a), Consts(**kw), n, seed)
            row.append(pct(f))
        rows.append(row)
    print(table(["Thứ tự lượt", "Trúng 0,4", "Trúng 0,6", "Trúng 0,8"], rows) + "\n")
    print("Ô = tỷ lệ thắng của người đi trước.\n")

    print("## 4. Giá của đạo cụ theo k (Mặc định đấu gương)\n")
    print("A dùng đạo cụ mỗi lượt nếu đủ thể lực, B chỉ bắn thường.\n")
    rows = []
    for item in ("+1", "+2"):
        row = [item]
        for k in (0.0, 0.5, 1.0, 1.5):
            w, d, _, _ = win_rate(d0, d0, (acc, acc), Consts(k=k), n, seed,
                                  policies=((item,), ("thường",)))
            row.append(pct(w + d / 2))
        rows.append(row)
    print(table(["Đạo cụ của A", "k = 0", "k = 0,5", "k = 1", "k = 1,5"], rows) + "\n")

    print("## 5. Chênh lực chiến: bên yếu cần chính xác hơn bao nhiêu\n")
    print("Bên mạnh có chỉ số Cân bằng × hệ số, tỷ lệ trúng 0,6. Ô = tỷ lệ thắng của bên Cân bằng gốc.\n")
    rows = []
    for label, c in (("Hằng số thử", base), ("Hằng số chỉnh", tuned)):
        for factor in (1.2, 1.5):
            strong = scaled(PRESETS["Cân bằng"], factor)
            row = [label, f"× {factor}"]
            for weak_acc in (0.6, 0.65, 0.7, 0.75):
                w, d, _, _ = win_rate(PRESETS["Cân bằng"], strong, (weak_acc, 0.6), c, n, seed)
                row.append(pct(w + d / 2))
            rows.append(row)
    print(table(["Hằng số", "Bên mạnh", "Yếu trúng 0,6", "0,65", "0,7", "0,75"], rows) + "\n")

    print("## 6. Giá trị 100 điểm mỗi chỉ số (từ Cân bằng, đấu Cân bằng)\n")
    rows = []
    for label, c in (("Hằng số thử", base), ("Hằng số chỉnh", tuned)):
        row = [label]
        for stat in ("attack", "defence", "armor", "agility", "luck"):
            s = dict(PRESETS["Cân bằng"])
            s[stat] += 100
            w, d, _, _ = win_rate(s, PRESETS["Cân bằng"], (acc, acc), c, n, seed)
            row.append(pct(w + d / 2))
        rows.append(row)
    print(table(["Hằng số", "+100 Tấn công", "+100 Phòng thủ", "+100 Hộ giáp", "+100 Nhanh nhẹn",
                 "+100 May mắn"], rows) + "\n")

    print("## 7. Tấn công tăng Delay (G20), hằng số chỉnh\n")
    rows = []
    for div in (0.0, 40.0, 20.0, 10.0):
        c = Consts(**tuned_kw, attack_delay_div=div)
        w, d, _, _ = win_rate(PRESETS["Công"], PRESETS["Thủ"], (acc, acc), c, n, seed)
        w2, d2, _, _ = win_rate(PRESETS["Công"], PRESETS["Nhanh"], (acc, acc), c, n, seed)
        rows.append(["không" if not div else f"Tấn công / {div:g}", pct(w + d / 2), pct(w2 + d2 / 2)])
    print(table(["Delay thêm", "Công thắng Thủ", "Công thắng Nhanh"], rows) + "\n")

    approved_section(n, seed, acc)


APPROVED_PRESETS = {
    "Chuẩn (0)": dict(damage=220, armor=0, attack=0, defence=0, agility=0, luck=0),
    "Cân bằng": dict(damage=220, armor=0, attack=150, defence=150, agility=150, luck=0),
    "Công": dict(damage=220, armor=0, attack=300, defence=75, agility=75, luck=0),
    "Thủ": dict(damage=220, armor=0, attack=75, defence=300, agility=75, luck=0),
    "Nhanh": dict(damage=220, armor=0, attack=75, defence=75, agility=300, luck=0),
}


def approved_consts(**kw):
    """Phạm vi thiết kế đã duyệt (sd-08): ATK/DEF/AGI/HP, Delay 110 + 0,5 × thể lực, không chí mạng,
    G22 loạt đầu của người mở trận × 0,5 khi Nhanh nhẹn bằng nhau."""
    base = dict(k=0.5, agility_delay_share=0.0, hp_per_defence=0, crit=False,
                def_simple_k=1000.0, attack_per_point=0.001, rage=True, max_turns=30,
                first_shot_scale=0.5)  # G22
    base.update(kw)
    return Consts(**base)


def approved_section(n, seed, acc):
    print("## 8. Phạm vi thiết kế đã duyệt\n")
    print("Delay `110 + 0,5 × thể lực`, Nhanh nhẹn không đổi Delay, không Hộ giáp, May mắn hay chí mạng, "
          "HP độc lập, có Nộ, tối đa 30 lượt rồi so % HP. Bộ mẫu tổng 450 điểm ATK/DEF/AGI.\n")
    names = list(APPROVED_PRESETS)
    variants = (("ATK 0,001 · DEF 1000/(1000+DEF)", approved_consts()),
                ("ATK 0,0012 · DEF 900/(900+DEF)", approved_consts(attack_per_point=0.0012, def_simple_k=900.0)),
                ("ATK 0,0015 · DEF 1000/(1000+DEF)", approved_consts(attack_per_point=0.0015)))
    for label, c in variants:
        print(f"### {label}\n")
        rows = []
        for an in names:
            row = [an]
            for bn in names:
                w, d, _, _ = win_rate(APPROVED_PRESETS[an], APPROVED_PRESETS[bn], (acc, acc), c, n, seed)
                row.append(pct(w + d / 2))
            rows.append(row)
        print(table(["Hàng \\ Cột"] + names, rows) + "\n")
        rows = []
        for an in names:
            d = hit_damage(APPROVED_PRESETS[an], APPROVED_PRESETS[an], c)
            rows.append([an, round(d), math.ceil(max_hp(APPROVED_PRESETS[an], c) / d)])
        print(table(["Đấu gương", "Trúng thẳng", "Số phát để hạ"], rows) + "\n")

    print("### Nộ khởi đầu cho người đi sau (phương án G22 cũ), đấu gương Chuẩn\n")
    print("Ô = tỷ lệ thắng của người đi trước.\n")
    rows = []
    d0 = APPROVED_PRESETS["Chuẩn (0)"]
    for bonus in (0, 25, 50, 75, 100):
        row = [str(bonus)]
        for a in (0.4, 0.6, 0.8):
            _, _, _, f = win_rate(d0, d0, (a, a), approved_consts(second_rage=bonus, first_shot_scale=1.0), n, seed)
            row.append(pct(f))
        rows.append(row)
    print(table(["Nộ khởi đầu", "Trúng 0,4", "Trúng 0,6", "Trúng 0,8"], rows) + "\n")

    print("### Cách bù khác cho người đi sau, đấu gương Chuẩn (× 0,5 là G22 đã chốt)\n")
    rows = []
    cases = (("Loạt đầu của người mở trận × 0,5", dict(first_shot_scale=0.5)),
             ("Loạt đầu của người mở trận × 0", dict(first_shot_scale=0.0)),
             ("Người đi sau +50 HP tối đa", dict(second_hp=50, first_shot_scale=1.0)),
             ("Người đi sau +100 HP tối đa", dict(second_hp=100, first_shot_scale=1.0)))
    for label, kw in cases:
        row = [label]
        for a in (0.4, 0.6, 0.8):
            _, _, _, f = win_rate(d0, d0, (a, a), approved_consts(**kw), n, seed)
            row.append(pct(f))
        rows.append(row)
    print(table(["Cách bù", "Trúng 0,4", "Trúng 0,6", "Trúng 0,8"], rows) + "\n")

    print("## 9. Bộ mẫu demo (sd-10-stats.md)\n")
    print("Ô = tỷ lệ thắng của bộ bên trái.\n")
    def demo_set(attack_hp, agile_hp, attack=150, agility=180):
        return {"balanced": dict(damage=220, armor=0, attack=0, defence=0, agility=0, luck=0, max_hp=1000),
                "attack": dict(damage=220, armor=0, attack=attack, defence=0, agility=0, luck=0,
                               max_hp=attack_hp),
                "agile": dict(damage=220, armor=0, attack=0, defence=0, agility=agility, luck=0,
                              max_hp=agile_hp)}
    for label, demo in (("Bộ cũ: Công ATK 150 · HP 1000, Nhanh AGI 180 · HP 1000", demo_set(1000, 1000)),
                        ("Bộ cân lại: Công ATK 150 · HP 870, Nhanh AGI 180 · HP 950", demo_set(870, 950))):
        print(f"### {label}\n")
        rows = []
        for an, bn in (("attack", "balanced"), ("agile", "balanced"), ("attack", "agile")):
            row = [f"{an} – {bn}"]
            for a in (0.4, 0.6, 0.8):
                w, d, _, _ = win_rate(demo[an], demo[bn], (a, a), approved_consts(), n, seed)
                row.append(pct(w + d / 2))
            w, d, _, _ = win_rate(demo[an], demo[bn], (acc, acc), approved_consts(), n, seed,
                                  policies=(("+2", "+1"), ("+2", "+1")))
            row.append(pct(w + d / 2))
            rows.append(row)
        print(table(["Cặp", "Trúng 0,4", "Trúng 0,6", "Trúng 0,8", "Cả hai dùng +2 (0,6)"], rows) + "\n")
    demo = demo_set(1000, 1000)
    rows = []
    for item in ("+1", "+2"):
        w, d, _, _ = win_rate(demo["balanced"], demo["balanced"], (acc, acc), approved_consts(), n, seed,
                              policies=((item,), ("thường",)))
        rows.append([item, pct(w + d / 2)])
    print(table(["A dùng mỗi lượt, B bắn thường (k = 0,5)", "A thắng"], rows) + "\n")


if __name__ == "__main__":
    main()
